% =============================================================================
% servidor.pl — API HTTP/JSON de Brújula  (tarea 4.3)
% =============================================================================
% Expone el motor Prolog mediante una API HTTP/JSON para la interfaz Astro.
% Puerto 8080. CORS habilitado para el origen de Astro en desarrollo.
%
% Rutas:
%   POST /api/cuestionario  {nivel, area}    -> {rasgos: [{id,tipo,pregunta}]}
%   POST /api/areas         {nivel, perfil}  -> {areas:[...], mejores:[...]}
%   POST /api/recomendar    {nivel, areas, perfil, expectativas}
%                         -> {ranking:[...], vacio:bool}
%   POST /api/por-que-no    {nivel, perfil, carrera} -> {motivos:[...]}
%   POST /api/afines        {carrera}        -> {afines:[{carrera,nivel}]}
%
% Errores de validación: HTTP 400 con {error: codigo, rasgo}. Ninguna ruta
% devuelve HTTP 500 por una entrada del usuario (RNF-09).
%
% Depende de: todos los módulos del motor (cargados por main.pl o a mano).
% =============================================================================

:- encoding(utf8).
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_error)).
:- use_module(library(json)).
:- use_module(library(lists)).

% Cargar el motor completo si este archivo se ejecuta solo.
:- initialization(cargar_motor).

cargar_motor :-
    (   current_predicate(recomendable_en/4) -> true
    ;   consult('prolog/carreras.pl'),
        consult('prolog/conocimiento.pl'),
        consult('prolog/inferencia.pl'),
        consult('prolog/areas.pl'),
        consult('prolog/ranking.pl'),
        consult('prolog/explicacion.pl'),
        consult('prolog/validacion.pl')
    ).

% -----------------------------------------------------------------------------
% 1. INICIO DEL SERVIDOR
% -----------------------------------------------------------------------------

%! iniciar(+Puerto) is det.
%  Arranca el servidor HTTP en Puerto y registra las rutas de la API.
iniciar(Puerto) :-
    cargar_motor,
    http_dispatch(cuestionario, '/api/cuestionario', []),
    http_dispatch(areas,        '/api/areas',        []),
    http_dispatch(recomendar,   '/api/recomendar',   []),
    http_dispatch(por_que_no,   '/api/por-que-no',   []),
    http_dispatch(afines,       '/api/afines',       []),
    http_server(http_dispatch, [port(Puerto)]).

% -----------------------------------------------------------------------------
% 2. CORS (desarrollo con Astro)
% -----------------------------------------------------------------------------

:- http_handler(root(.), opciones_cors, []).

opciones_cors(_Request) :-
    reply_http_header(:,
        [ content_type('text/plain')
        | cabeceras_cors
        ]),
    format('Content-length: 0\r\n\r\n').

cabeceras_cors -->
    [ 'Access-Control-Allow-Origin' = '*'
    , 'Access-Control-Allow-Methods' = 'GET, POST, OPTIONS'
    , 'Access-Control-Allow-Headers' = 'Content-Type'
    ].

% -----------------------------------------------------------------------------
% 3. HELPERS JSON
% -----------------------------------------------------------------------------

%! leer_json(-Objeto) is det.
%  Lee el cuerpo de la petición como objeto JSON dict.
leer_json(Objeto) :-
    http_read_json_dict(Objeto).

%! responder_json(+Objeto) is det.
%  Escribe un objeto JSON dict como respuesta con cabeceras CORS.
responder_json(Objeto) :-
    reply_json_dict(Objeto).

enviar_cabeceras_cors :-
    format('Access-Control-Allow-Origin: *\r\n'),
    format('Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n'),
    format('Access-Control-Allow-Headers: Content-Type\r\n\r\n').

%! error_400(+Codigo, +Rasgo) is det.
%  Devuelve HTTP 400 con {error: codigo, rasgo}. Nunca 500 por entrada de usuario.
error_400(Codigo, Rasgo) :-
    throw(http_error(bad_request, json([error=Codigo, rasgo=Rasgo]))).

% -----------------------------------------------------------------------------
% 4. CONVERSIÓN JSON <-> PROLOG (RNF-09)
% -----------------------------------------------------------------------------

%! json_perfil(+JsonLista, -Perfil) is det.
%  Convierte lista de objetos [{rasgo:"..", valor:N}, ...] a pares [R-N, ...].
%  Valida cada rasgo contra rasgo/3 antes de crear el átomo (RNF-09).
json_perfil([], []).
json_perfil([{rasgo:=Texto, valor:=V}|Resto], [R-V|Perfil]) :-
    atom_string(R, Texto),
    (   rasgo(R, _, _) -> true
    ;   error_400(rasgo_desconocido, Texto)
    ),
    (   integer(V), between(1, 5, V) -> true
    ;   error_400(fuera_de_rango, Texto)
    ),
    json_perfil(Resto, Perfil).

%! json_expectativas(+JsonLista, -Exps) is det.
%  Convierte lista de strings ["investigar", ...] a [investigar, ...].
%  Valida cada una contra expectativa_valida/1 (RNF-09).
json_expectativas([], []).
json_expectativas([Texto|Resto], [R|Exps]) :-
    atom_string(R, Texto),
    (   expectativa_valida(R) -> true
    ;   error_400(expectativa_desconocida, Texto)
    ),
    json_expectativas(Resto, Exps).

%! perfil_a_json(+Perfil, -JsonLista) is det.
%  Convierte pares [R-V, ...] a lista de objetos [{rasgo:"..", valor:N}, ...].
perfil_a_json([], []).
perfil_a_json([R-V|Resto], [{rasgo:=Txt, valor:=V}|Json]) :-
    atom_string(Txt, R),
    perfil_a_json(Resto, Json).

%! expectativas_a_json(+Exps, -JsonLista) is det.
expectativas_a_json([], []).
expectativas_a_json([R|Resto], [Txt|Json]) :-
    atom_string(Txt, R),
    expectativas_a_json(Resto, Json).

% short: RNF-09 — los átomos de rasgo solo se crean tras comprobar rasgo/3.

% -----------------------------------------------------------------------------
% 5. RUTA: POST /api/cuestionario
% -----------------------------------------------------------------------------

%! cuestionario_handler(+Request) is det.
%  Entrada: {nivel, area}.  Salida: {rasgos: [{id,tipo,pregunta}], faltantes: [...]}
%  Devuelve los rasgos que faltan por responder para la segunda fase del área.
cuestionario_handler(Request) :-
    leer_json(Request, Obj),
    dict_get(Obj, area, Area),
    json_perfil_list(Obj, Perfil),
    rasgos_necesarios(Area, Perfil, Faltantes),
    rasgos_a_json(Faltantes, RasgosJson),
    responder_json(json([rasgos=RasgosJson, faltantes=Faltantes])).

% El perfil puede venir como clave "perfil" o como pares directos; aceptamos ambas.
json_perfil_list(Obj, Perfil) :-
    (   dict_get(Obj, perfil, PerfilJson)
    ->  json_perfil(PerfilJson, Perfil)
    ;   Perfil = []
    ).

rasgos_a_json([], []).
rasgos_a_json([R|Resto], [{id:=Txt, tipo:=Tipo, pregunta:=Preg}|Json]) :-
    atom_string(Txt, R),
    rasgo(R, Tipo, Preg),
    rasgos_a_json(Resto, Json).

% -----------------------------------------------------------------------------
% 6. RUTA: POST /api/areas
% -----------------------------------------------------------------------------

%! areas_handler(+Request) is det.
%  Entrada: {nivel, perfil}.  Salida: {areas:[{id,estado}], mejores:[id,id]}.
areas_handler(Request) :-
    leer_json(Request, Obj),
    dict_get(Obj, nivel, Nivel),
    json_perfil_list(Obj, Perfil),
    mejores_areas(Perfil, Nivel, Mejores),
    areas_estado(Nivel, AreasEstado),
    responder_json(json([areas=AreasEstado, mejores=Mejores])).

% Lista de todas las áreas con su estado (disponible / no disponible) para el nivel.
areas_estado(Nivel, Estados) :-
    findall(A, area_de_carrera(_, A), Todas),
    list_to_set(Todas, TodasUnicas),
    findall(json([id=A, estado=Estado]),
            (   member(A, TodasUnicas),
                (   area_con_carreras(Nivel, A) -> Estado = disponible
                ;   Estado = no_disponible
                ) ),
            Estados).

area_de_carrera(C, A) :- carrera(C), area(C, A).

% -----------------------------------------------------------------------------
% 7. RUTA: POST /api/recomendar
% -----------------------------------------------------------------------------

%! recomendar_handler(+Request) is det.
%  Entrada: {nivel, areas, perfil, expectativas}.
%  Salida: {ranking:[{carrera, afinidad, empate, familia, evidencias, avisos}], vacio:bool}.
recomendar_handler(Request) :-
    leer_json(Request, Obj),
    dict_get(Obj, nivel, Nivel),
    json_perfil_list(Obj, Perfil),
    json_expectativas_list(Obj, Exps),
    ranking(Nivel, Perfil, Exps, Orden),
    (   Orden = [] -> Vacio = true, RankingJson = []
    ;   Vacio = false,
        ranking_a_json(Orden, Perfil, Nivel, RankingJson)
    ),
    responder_json(json([ranking=RankingJson, vacio=Vacio])).

json_expectativas_list(Obj, Exps) :-
    (   dict_get(Obj, expectativas, ExpsJson)
    ->  json_expectativas(ExpsJson, Exps)
    ;   Exps = []
    ).

ranking_a_json([], _, _, []).
ranking_a_json([k(_,_,_)-C|Resto], P, Nivel, [{carrera:=CTxt, afinidad:=NTxt, empate:=Emp, familia:=Fam, evidencias:=Evid, avisos:=Avis}|Json]) :-
    atom_string(CTxt, C),
    nivel(P, C, NivelAfin),
    afinidad_a_texto(NivelAfin, NTxt),
    (   member(k(_,_,_)-C2, Resto), C2 \== C -> Emp = true
    ;   Emp = false
    ),
    familia_carrera(C, Fam),
    por_que_no_nivel(Nivel, P, C, Motivos),
    motivos_a_json(Motivos, Evid),
    avisos_carrera(P, C, Avis),
    ranking_a_json(Resto, P, Nivel, Json).

afinidad_a_texto(alta, "alta").
afinidad_a_texto(media, "media").

familia_carrera(C, Familia) :-
    (   subfamilia(C, S) -> atom_string(Txt, S), Familia = Txt
    ;   deriva_de(C, Base) -> atom_string(Txt, Base), Familia = Txt
    ;   Familia = ""
    ).

motivos_a_json([], []).
motivos_a_json([vetada(R)|Resto], [{tipo:=vetada, rasgo:=RTxt}|Json]) :-
    atom_string(RTxt, R),
    motivos_a_json(Resto, Json).
motivos_a_json([falta(R, Estado)|Resto], [{tipo:=falta, rasgo:=RTxt, estado:=ETxt}|Json]) :-
    atom_string(RTxt, R),
    estado_a_texto(Estado, ETxt),
    motivos_a_json(Resto, Json).
motivos_a_json([otro_nivel(Niv)|Resto], [{tipo:=otro_nivel, nivel:=NTxt}|Json]) :-
    atom_string(NTxt, Niv),
    motivos_a_json(Resto, Json).

estado_a_texto(respondio(V), respondio(V)).
estado_a_texto(sin_respuesta, "sin_respuesta").

avisos_carrera(P, C, Avisos) :-
    findall(json([tipo=veto_sin_responder, rasgo=RTxt]),
            (   veto_de(C, R),
                \+ fuerte(P, R),
                \+ descartada(P, C, R),
                atom_string(RTxt, R) ),
            Avisos).

% -----------------------------------------------------------------------------
% 8. RUTA: POST /api/por-que-no
% -----------------------------------------------------------------------------

%! por_que_no_handler(+Request) is det.
%  Entrada: {nivel, perfil, carrera}.  Salida: {motivos:[...]}.
por_que_no_handler(Request) :-
    leer_json(Request, Obj),
    dict_get(Obj, nivel, Nivel),
    json_perfil_list(Obj, Perfil),
    dict_get(Obj, carrera, CarreraTexto),
    atom_string(Carrera, CarreraTexto),
    (   nivel_estudio(Carrera, Otro), Otro \== Nivel
    ->  atom_string(OTxt, Otro),
        responder_json(json([motivos=[json([tipo=otro_nivel, nivel=OTxt])]]))
    ;   \+ recomendable_en(Nivel, Perfil, Carrera, _),
        findall(M, motivo(Perfil, Carrera, M), Motivos),
        motivos_a_json_prolog(Motivos, MotivosJson),
        responder_json(json([motivos=MotivosJson]))
    ).

motivos_a_json_prolog([], []).
motivos_a_json_prolog([vetada(R)|Resto], [{tipo:=vetada, rasgo:=RTxt}|Json]) :-
    atom_string(RTxt, R), motivos_a_json_prolog(Resto, Json).
motivos_a_json_prolog([falta(R, Estado)|Resto], [{tipo:=falta, rasgo:=RTxt, estado:=ETxt}|Json]) :-
    atom_string(RTxt, R), estado_a_texto(Estado, ETxt), motivos_a_json_prolog(Resto, Json).

% -----------------------------------------------------------------------------
% 9. RUTA: POST /api/afines
% -----------------------------------------------------------------------------

%! afines_handler(+Request) is det.
%  Entrada: {carrera}.  Salida: {afines:[{carrera,nivel}]}.
afines_handler(Request) :-
    leer_json(Request, Obj),
    dict_get(Obj, carrera, CarreraTexto),
    atom_string(CarreraAtom, CarreraTexto),
    findall(json([carrera:=ATxt, nivel:=NTxt]),
            (   afin_otro_nivel(CarreraAtom, Afin),
                nivel_estudio(Afin, Niv),
                atom_string(ATxt, Afin),
                atom_string(NTxt, Niv) ),
            Afines),
    responder_json(json([afines=Afines])).

% short: el handler de afines filtra por nivel_estudio para no mezclar niveles.

