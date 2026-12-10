% =============================================================================
% servidor.pl — API HTTP/JSON de Brújula  (tarea 4.3, reescrito guía §6)
% =============================================================================
% Rutas:
%   POST /api/areas      {nivel, perfil}      -> {areas:[{id,estado}], mejores:[id,id]}
%   POST /api/recomendar {nivel,areas,perfil,expectativas}
%                      -> {ranking:[{carrera,afinidad,empate,familia,evidencias,avisos}], vacio}
%   POST /api/por-que-no {nivel,perfil,carrera} -> {motivos:[{tipo,rasgo,valor}]}
%   POST /api/afines     {carrera}            -> {afines:[{carrera,nivel}]}
% Errores: HTTP 400 {error:codigo,rasgo}. Nunca 500 por entrada de usuario.
%
% Capas:
%   1. Pura  : responder_areas/2, responder_recomendar/2,
%              responder_por_que_no/2, responder_afines/2  (dicts, testeable)
%   2. HTTP  : atender/2, procesar/2, responder_error/1
%   3. Registro: http_handler/3 e iniciar/1
% =============================================================================

:- encoding(utf8).
:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).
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

%! iniciar(+Puerto) is det.
%  Arranca el servidor HTTP en Puerto y registra las rutas de la API.
iniciar(Puerto) :-
    cargar_motor,
    http_handler('/api/areas',      atender(responder_areas),      [methods([post, options])]),
    http_handler('/api/recomendar', atender(responder_recomendar), [methods([post, options])]),
    http_handler('/api/por-que-no', atender(responder_por_que_no), [methods([post, options])]),
    http_handler('/api/afines',     atender(responder_afines),     [methods([post, options])]),
    http_server(http_dispatch, [port(Puerto)]),
    % Mantener el hilo principal vivo para que el servidor no termine.
    thread_create((repeat, sleep(60), fail), WaitThread, []),
    thread_join(WaitThread, _).
% -----------------------------------------------------------------------------
% Capa pura — helpers de conversión JSON <-> Prolog (RNF-09)
% -----------------------------------------------------------------------------

%! perfil_json_a_pares(+JsonLista, -Perfil) is det.
%  [{rasgo:"..",valor:N},...] -> [R-N,...]. Cada par se valida individualmente.
perfil_json_a_pares(JsonLista, Perfil) :-
    perfil_json_a_pares(JsonLista, [], Perfil).

perfil_json_a_pares([], Ac, Ac).
perfil_json_a_pares([Elem|Resto], Ac, Perfil) :-
    get_dict(rasgo, Elem, Texto),
    get_dict(valor, Elem, V),
    (   rasgo_desde_texto(Texto, R)
    ->  true
    ;   throw(error_entrada(rasgo_desconocido, Texto))
    ),
    (   memberchk(R-_, Ac)
    ->  throw(error_entrada(rasgo_repetido, Texto))
    ;   true
    ),
    (   integer(V), between(1, 5, V) -> true
    ;   integer(V) -> throw(error_entrada(fuera_de_rango, Texto))
    ;   throw(error_entrada(no_numerico, Texto))
    ),
    perfil_json_a_pares(Resto, [R-V|Ac], Perfil).

%! expectativas_json_a_lista(+JsonLista, -Exps) is det.
%  ["investigar",...] -> [investigar,...] (máx 2, valida_expectativas/2).
expectativas_json_a_lista([], []).
expectativas_json_a_lista([Texto|Resto], [E|Exps]) :-
    (   valida_expectativas([E], expectativas([E])) -> true
    ;   throw(error_entrada(expectativa_desconocida, Texto))
    ),
    expectativas_json_a_lista(Resto, Exps).

%! pares_a_json_perfil(+Perfil, -JsonLista) is det.
pares_a_json_perfil([], []).
pares_a_json_perfil([R-V|Resto], [{rasgo:=Txt, valor:=V}|Json]) :-
    atom_a_string(R, Txt),
    pares_a_json_perfil(Resto, Json).

%! expectativas_a_json_exps(+Exps, -JsonLista) is det.
expectativas_a_json_exps([], []).
expectativas_a_json_exps([R|Resto], [Txt|Json]) :-
    atom_a_string(R, Txt),
    expectativas_a_json_exps(Resto, Json).

%! afinidad_a_texto(+Afinidad, -Texto) is det.
afinidad_a_texto(alta, "alta").
afinidad_a_texto(media, "media").

%! atom_a_string(+Atom, -String) is det.
%  Convierte un átomo ya existente en su string (sin crear átomos de texto
%  libre: el átomo debe existir).  Usa atom_chars/2 + string_chars/2 porque
%  atom_string(Átomo, Variable) no une la variable en SWI-Prolog 11.
atom_a_string(A, S) :- atom_chars(A, Cs), string_chars(S, Cs).

%! familia_a_texto(+Carrera, -Texto) is det.
familia_a_texto(C, Txt) :-
    familia_de(C, F),
    atom_string(Txt, F).

%! motivos_a_json(+Motivos, -Json) is det.
motivos_a_json([], []).
motivos_a_json([vetada(R)|Rs], [_{tipo:"vetada", rasgo:RTxt}|J]) :-
    atom_a_string(R, RTxt), motivos_a_json(Rs, J).
motivos_a_json([falta(R, Estado)|Rs], [_{tipo:"falta", rasgo:RTxt, valor:Vtxt}|J]) :-
    atom_a_string(R, RTxt),
    (   Estado = respondio(V) -> atom_a_string(V, Vtxt)
    ;   Estado = sin_respuesta -> Vtxt = null
    ),
    motivos_a_json(Rs, J).
motivos_a_json([otro_nivel(N)|Rs], [_{tipo:"otro_nivel", valor:NTxt}|J]) :-
    atom_a_string(N, NTxt), motivos_a_json(Rs, J).

%! avisos_a_json(+Avisos, -Json) is det.
%  Convierte avisos_carrera/3 (terminos veto_sin_responder/1) en dicts.
avisos_a_json([], []).
avisos_a_json([veto_sin_responder(R)|Rs], [_{tipo:"veto_sin_responder", rasgo:RTxt}|J]) :-
    atom_a_string(R, RTxt),
    avisos_a_json(Rs, J).

% -----------------------------------------------------------------------------
% 6.4 responder_areas  ({nivel,perfil} -> {areas:[{id,estado}], mejores:[id,id]})
% -----------------------------------------------------------------------------

%! responder_areas(+In, -Out) is det.
responder_areas(In, Out) :-
    (   get_dict(nivel, In, NivelTexto)
    ->  (   nivel_desde_texto(NivelTexto, Nivel) -> true
        ;   throw(error_entrada(nivel_desconocido, NivelTexto))
        )
    ;   throw(error_entrada(nivel_desconocido, null))
    ),
    (   get_dict(perfil, In, JsonPerfil)
    ->  perfil_json_a_pares(JsonPerfil, Perfil)
    ;   Perfil = []
    ),
    mejores_areas(Perfil, Nivel, Dos),
    pares_ids(Dos, Ids),
    areas_estado(Nivel, Areas),
    Out = _{areas:Areas, mejores:Ids}.

% pares_ids(+[Pt-Area,...], -[IdTexto,...]) det.
pares_ids([], []).
pares_ids([_-A|R], [Txt|Ids]) :-
    atom_a_string(A, Txt),
    pares_ids(R, Ids).

% areas_estado(+Nivel, -[{id,estado},...]) det.
areas_estado(Nivel, Estados) :-
    findall(A, (carrera(C), area(C, A)), Todas),
    list_to_set(Todas, Unicas),
    findall(_{id:ATxt, estado:Estado},
            (   member(A, Unicas),
                atom_a_string(A, ATxt),
                (   area_con_carreras(Nivel, A) -> Estado = "disponible"
                ;   Estado = "no_disponible"
                ) ),
            Estados).
% -----------------------------------------------------------------------------
% 6.4 responder_recomendar  ({nivel,areas,perfil,expectativas} -> {ranking,vacio})
% -----------------------------------------------------------------------------

%! responder_recomendar(+In, -Out) is det.
%  Lanza error_entrada(Codigo, Rasgo) ante entrada inválida.
responder_recomendar(In, Out) :-
    (   get_dict(nivel, In, NivelTexto)
    ->  (   nivel_desde_texto(NivelTexto, Nivel) -> true
        ;   throw(error_entrada(nivel_desconocido, NivelTexto))
        )
    ;   throw(error_entrada(nivel_desconocido, null))
    ),
    (   get_dict(perfil, In, JsonPerfil)
    ->  perfil_json_a_pares(JsonPerfil, Perfil)
    ;   Perfil = []
    ),
    (   get_dict(expectativas, In, JsonExps)
    ->  expectativas_json_a_lista(JsonExps, Exps)
    ;   Exps = []
    ),
    (   length(Exps, N), N > 2 -> throw(error_entrada(demasiadas_expectativas, null))
    ;   true
    ),
    (   get_dict(areas, In, JsonAreas)
    ->  areas_json_a_lista(JsonAreas, Areas)
    ;   Areas = []
    ),
    ranking(Nivel, Perfil, Exps, Orden),
    (   Orden = [] -> Vacio = true, Ranking = []
    ;   Vacio = false,
        filtrar_por_areas(Areas, Orden, OrdenF),
        top3(OrdenF, Top),
        resultados_json(Top, Perfil, Nivel, Ranking)
    ),
    Out = _{ranking:Ranking, vacio:Vacio}.

% areas_json_a_lista(+Json, -[AreaAtom]) det.
areas_json_a_lista([], []).
areas_json_a_lista([Texto|R], [A|Rs]) :-
    member(A, [ingenieria, informatica_datos, exactas_tierra, vida_agropecuarias,
               salud_deporte, sociales_humanidades, economia_gestion,
               arquitectura_diseno, educacion]),
    atom_a_string(A, Txt),
    Txt = Texto,
    areas_json_a_lista(R, Rs).

% filtrar_por_areas(+Areas, +Orden, -Filtrado) det.
filtrar_por_areas([], Orden, Orden).
filtrar_por_areas(Areas, Orden, Filtrado) :-
    findall(Elem,
            (   member(Elem, Orden),
                Elem = _-C,
                carrera_en_areas(Areas, C) ),
            Filtrado).

% resultados_json(+Top, +Perfil, +Nivel, -Json) det.
resultados_json([], _, _, []).
resultados_json([resultado(C, Afin, Emp)|R], P, Nivel,
                [_{carrera:CTxt, afinidad:ATxt, empate:ETxt, familia:FTxt,
                  evidencias:Evid, avisos:Avis}|J]) :-
    atom_a_string(C, CTxt),
    afinidad_a_texto(Afin, ATxt),
    (   Emp = true -> ETxt = true ; ETxt = false ),
    familia_de(C, F),
    atom_a_string(F, FTxt),
    probar(recomendable_en(Nivel, P, C, _N), Prueba),
    evidencias(Prueba, Evid),
    avisos_carrera(P, C, Avis0),
    avisos_a_json(Avis0, Avis),
    resultados_json(R, P, Nivel, J).

% -----------------------------------------------------------------------------
% 6.4 responder_por_que_no  ({nivel,perfil,carrera} -> {motivos})
% -----------------------------------------------------------------------------

%! responder_por_que_no(+In, -Out) is det.
responder_por_que_no(In, Out) :-
    (   get_dict(nivel, In, NivelTexto)
    ->  (   nivel_desde_texto(NivelTexto, Nivel) -> true
        ;   throw(error_entrada(nivel_desconocido, NivelTexto))
        )
    ;   throw(error_entrada(nivel_desconocido, null))
    ),
    (   get_dict(perfil, In, JsonPerfil)
    ->  perfil_json_a_pares(JsonPerfil, Perfil)
    ;   Perfil = []
    ),
    (   get_dict(carrera, In, CarreraTexto)
    ->  (   carrera_desde_texto(CarreraTexto, C) -> true
        ;   throw(error_entrada(carrera_desconocida, CarreraTexto))
        )
    ;   throw(error_entrada(carrera_desconocida, null))
    ),
    (   por_que_no_nivel(Nivel, Perfil, C, Motivos)
    ->  motivos_a_json(Motivos, Mj)
    ;   Mj = []
    ),
    Out = _{motivos:Mj}.

% -----------------------------------------------------------------------------
% 6.4 responder_afines  ({carrera} -> {afines:[{carrera,nivel}]})
% -----------------------------------------------------------------------------

%! responder_afines(+In, -Out) is det.
responder_afines(In, Out) :-
    (   get_dict(carrera, In, CarreraTexto)
    ->  (   carrera_desde_texto(CarreraTexto, C) -> true
        ;   throw(error_entrada(carrera_desconocida, CarreraTexto))
        )
    ;   throw(error_entrada(carrera_desconocida, null))
    ),
    findall(_{carrera:ATxt, nivel:NTxt},
            (   afin_otro_nivel(C, Afin),
                nivel_estudio(Afin, Niv),
                atom_a_string(Afin, ATxt),
                atom_a_string(Niv, NTxt) ),
            Afines),
    Out = _{afines:Afines}.
% -----------------------------------------------------------------------------
% Capa HTTP fina
% -----------------------------------------------------------------------------

%! atender(+Pred, +Request) is det.
%  CORS, lectura del cuerpo JSON, llamada a la capa pura y respuesta.
%  El segundo catch de responder_error/1 es intencional: cualquier error que no
%  sea error_entrada se trata como peticion_invalida (400), nunca 500.
atender(Pred, Request) :-
    catch(atender_seguro(Pred, Request), Error, responder_error(Error)).

atender_seguro(Pred, Request) :-
    cors_enable(Request, [methods([post])]),
    (   memberchk(method(options), Request)
    ->  true
    ;   procesar(Pred, Request)
    ).

procesar(Pred, Request) :-
    http_read_json_dict(Request, In),
    (   call(Pred, In, Out)
    ->  reply_json_dict(Out)
    ;   throw(error_entrada(peticion_invalida, null))
    ).

%  Corte VERDE: una vez que coincide error_entrada/2 no hace falta probar el
%  catch-all responder_error/1 (cualquier otro error -> 400 peticion_invalida).
responder_error(error_entrada(Codigo, Rasgo)) :- !,
    reply_json_dict(_{error:Codigo, rasgo:Rasgo}, [status(400)]).
responder_error(_) :-
    reply_json_dict(_{error:peticion_invalida, rasgo:null}, [status(400)]).

% -----------------------------------------------------------------------------
% Registro de rutas y arranque (SRV-15: rutas resueltas junto al archivo)
% -----------------------------------------------------------------------------

:- http_handler('/api/areas',      atender(responder_areas),      [methods([post, options])]).
:- http_handler('/api/recomendar', atender(responder_recomendar), [methods([post, options])]).
:- http_handler('/api/por-que-no', atender(responder_por_que_no), [methods([post, options])]).
:- http_handler('/api/afines',     atender(responder_afines),     [methods([post, options])]).

% DECISIÓN DEL AUTOR (D11): verificar que swipl -g "iniciar(8080)" prolog/servidor.pl
% mantiene vivo el proceso. Si termina, usar initialization(main, main) o bucle de espera.
