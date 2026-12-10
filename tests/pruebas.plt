% =============================================================================
% pruebas.plt — Pruebas de Brújula (plunit)  (tarea 2.1)
% =============================================================================
% Estas pruebas se escriben ANTES de la implementación (RNF-07). Mientras
% inferencia.pl y ranking.pl no existan, TODAS deben fallar o dar error por
% «Unknown procedure» (falta de implementación), nunca por error de sintaxis.
%
% REGLA (Agents.md §3): si una prueba falla, se corrigen las reglas o el perfil.
% NO se cambia un resultado esperado sin aprobación explícita del autor.
%
% Cubre (specs.md §5):  CA-01, CA-02, CA-03, CA-04, CA-06 y CA-09 (inicial:
% las 8 carreras núcleo que ya tienen perfil en conocimiento.pl).
% Los casos CA-05, CA-08 y CA-10 (explicaciones) llegan en la tarea 3.4, CA-07
% (validación) en la 4.1 y CA-11 (áreas) con la fase 1 (tarea 2.4).
%
% Cómo ejecutarlas (main.pl llega en la tarea 5.3; mientras tanto se cargan
% los módulos a mano, en este orden):
%   swipl -g "consult('prolog/carreras.pl'), consult('prolog/conocimiento.pl'),
%             consult('prolog/inferencia.pl'), consult('prolog/ranking.pl'),
%             consult('tests/pruebas.plt'), run_tests" -t halt
%
% Supuestos de interfaz (tomados de design.md; si cambian, avisar al autor):
%   recomendable(+Perfil, ?Carrera, ?Afinidad)      design.md §3
%   nivel(+Perfil, ?Carrera, ?Afinidad)             design.md §3
%   descartada(+Perfil, ?Carrera, ?RasgoVeto)       design.md §3
%   ranking(+Nivel, +Perfil, +Expectativas, -Orden) design.md §6
%   Orden es una lista de pares  k(Peso, Puntos, Coincidencias)-Carrera
%   (formato de la propuesta Brújula.md), de mejor a peor.
% =============================================================================

:- use_module(library(plunit)).
:- use_module(library(pairs)).
:- use_module(library(lists)).


% -----------------------------------------------------------------------------
% inferencia.pl : CA-02, CA-03, CA-04  (design.md §11, grupo «inferencia»)
% -----------------------------------------------------------------------------
:- begin_tests(inferencia).

% CA-02: área de interés fuerte + los dos rasgos del estilo fuertes -> alta.
test(ca02_area_y_estilo_completos, all(C-N == [computacion-alta])) :-
    recomendable([logica-5, abstraccion-5, tecnologia-5], C, N).

% CA-03: área fuerte + solo uno de los dos rasgos del estilo -> media.
test(ca03_area_y_un_rasgo_del_estilo, all(C-N == [computacion-media])) :-
    recomendable([logica-5, tecnologia-5], C, N).

% CA-04 (a): Medicina NO es recomendable si se rechaza entornos_clinicos.
test(ca04_medicina_no_es_recomendable, fail) :-
    recomendable([empatia-5, trato_personas-5, salud-5, entornos_clinicos-1],
                 medicina, _).

% CA-04 (b): el motivo es el veto (descartada/3 lo señala; el término
% vetada(entornos_clinicos) lo arma explicacion.pl y se prueba en 3.4).
test(ca04_el_veto_es_entornos_clinicos, all(R == [entornos_clinicos])) :-
    descartada([empatia-5, trato_personas-5, salud-5, entornos_clinicos-1],
               medicina, R).

% CA-04 (c): sin el veto sería afinidad alta; se descarta «aunque lo demás sea
% alto» (RF-14), no por falta de rasgos.
test(ca04_sin_el_veto_seria_alta, all(N == [alta])) :-
    nivel([empatia-5, trato_personas-5, salud-5, entornos_clinicos-1],
          medicina, N).

:- end_tests(inferencia).


% -----------------------------------------------------------------------------
% ranking.pl : CA-01, CA-06  (design.md §11, grupo «ranking»)
% -----------------------------------------------------------------------------
:- begin_tests(ranking).

% CA-01: perfil vacío -> ranking vacío.
test(ca01_perfil_vacio, true(R == [])) :-
    ranking(ipu, [], [], R).

% CA-06 (a): el mismo perfil en orden inverso da el mismo ranking. Se compara
% con msort/2 porque el orden entre empates puede variar (RNF-01). El perfil
% tiene dos carreras de afinidad alta, así que el resultado no es vacío.
test(ca06_orden_inverso, true(M1 == M2)) :-
    P = [logica-5, abstraccion-4, tecnologia-5, empatia-5,
         trato_personas-4, salud-5, entornos_clinicos-4, programar-3],
    reverse(P, Q),
    ranking(ipu, P, [], R1),
    ranking(ipu, Q, [], R2),
    R1 \== [],
    msort(R1, M1),
    msort(R2, M2).

% CA-06 (b): un orden barajado a mano.
test(ca06_orden_barajado, true(M1 == M2)) :-
    P = [logica-5, abstraccion-4, tecnologia-5, empatia-5,
         trato_personas-4, salud-5, entornos_clinicos-4, programar-3],
    Q = [salud-5, programar-3, logica-5, trato_personas-4,
         tecnologia-5, entornos_clinicos-4, abstraccion-4, empatia-5],
    ranking(ipu, P, [], R1),
    ranking(ipu, Q, [], R2),
    R1 \== [],
    msort(R1, M1),
    msort(R2, M2).

:- end_tests(ranking).


% -----------------------------------------------------------------------------
% CA-09 (inicial): perfil de referencia de cada carrera núcleo
% -----------------------------------------------------------------------------
% El perfil de referencia es el de un estudiante «ideal» de esa carrera: área
% de interés y los dos rasgos del estilo en 5, y el rasgo de veto (si lo hay)
% también en 5. La carrera debe quedar entre las 3 primeras del ranking.
% Se amplía en la tarea 5.1 cuando haya más perfiles núcleo.
:- begin_tests(referencia).

% Las 3 primeras carreras de un ranking de pares k(...)-Carrera.
tres_primeras(Orden, Cs) :-
    pairs_values(Orden, Todas),
    toma(3, Todas, Cs).

toma(0, _, []) :- !.                 % corte rojo: sin él toma(0,[a,b],R) da también [a]
toma(_, [], []) :- !.                % corte verde: lista agotada
toma(N, [X|Xs], [X|Ys]) :-
    N1 is N - 1,
    toma(N1, Xs, Ys).

entre_las_tres_primeras(Niv, Perfil, Carrera) :-
    ranking(Niv, Perfil, [], Orden),
    tres_primeras(Orden, Cs),
    memberchk(Carrera, Cs).

test(ca09_computacion) :-
    entre_las_tres_primeras(ipu,
        [logica-5, abstraccion-5, tecnologia-5, programar-5], computacion).

test(ca09_matematica) :-
    entre_las_tres_primeras(ipu,
        [logica-5, abstraccion-5, teoria_matematica-5], matematica).

test(ca09_industrial) :-
    entre_las_tres_primeras(ipu,
        [organizacion-5, resolucion_problemas-5, gestion-5], industrial).

test(ca09_medicina) :-
    entre_las_tres_primeras(ipu,
        [empatia-5, trato_personas-5, salud-5, entornos_clinicos-5], medicina).

test(ca09_psicologia) :-
    entre_las_tres_primeras(ipu,
        [empatia-5, trato_personas-5, conducta-5], psicologia).

test(ca09_derecho) :-
    entre_las_tres_primeras(ipu,
        [expresion-5, lectura_critica-5, sociedad-5, lectura_extensa-5], derecho).

test(ca09_arquitectura) :-
    entre_las_tres_primeras(ipu,
        [creatividad-5, sentido_visual-5, espacios-5], arquitectura).

test(ca09_diseno_comunicacion_visual) :-
    entre_las_tres_primeras(ipu,
        [creatividad-5, sentido_visual-5, comunicacion_visual-5],
        diseno_comunicacion_visual).

:- end_tests(referencia).


% -----------------------------------------------------------------------------
% explicacion.pl : CA-05, CA-08, CA-10  (design.md §11, grupo «explicacion»)
% -----------------------------------------------------------------------------
:- begin_tests(explicacion).

% CA-05: por qué no Computación -> falta(tecnologia,sin_respuesta) y
%        falta(abstraccion,respondio(2)).
test(ca05_por_que_no_computacion,
     true(M == [falta(tecnologia,sin_respuesta),
                falta(abstraccion,respondio(2))])) :-
    por_que_no([logica-5,abstraccion-2], computacion, M).

% CA-08: nivel ciclo_corto y consulta por Medicina -> motivo otro_nivel(ipu).
test(ca08_por_que_no_nivel_otro_nivel,
     true(M == [otro_nivel(ipu)])) :-
    por_que_no_nivel(ciclo_corto,
                     [empatia-5,trato_personas-5,salud-5],
                     medicina,
                     M).

% CA-10: rasgo de veto sin responder -> la carrera NO se descarta (RF-15).
test(ca10_veto_sin_responder_no_descarta, true) :-
    \+ descartada([empatia-5,trato_personas-5,salud-5], medicina, _).

% CA-04: el único motivo es el veto.
test(ca04_motivo_veto, true(M == [vetada(entornos_clinicos)])) :-
    por_que_no([empatia-5, trato_personas-5, salud-5, entornos_clinicos-1],
               medicina, M).

% Guarda del corte ROJO de por_que_no_nivel/4: una sola respuesta.
test(ca08_una_sola_respuesta, true(L == [[otro_nivel(ipu)]])) :-
    findall(M, por_que_no_nivel(ciclo_corto, [logica-5], medicina, M), L).

% RF-21 / tarea 3.1: las evidencias salen de la prueba de probar/2.
test(ca03_evidencias, true(E == [logica-5, tecnologia-5])) :-
    P = [logica-5, tecnologia-5],
    probar(recomendable(P, computacion, media), Prueba),
    evidencias(Prueba, E0),
    msort(E0, E).

% RF-24: afines del otro nivel (ver EXP-3).
test(afin_ciclo_a_ipu, all(A == [enfermeria_lic])) :-
    afin_otro_nivel(enfermeria_ts, A).
test(afin_ipu_a_ciclo, all(A == [anestesia_ts, neurofisiologia_ts])) :-
    afin_otro_nivel(medicina, A).
test(afin_educacion_no_es_otro_nivel, fail) :-
    afin_otro_nivel(matematica, _).     % educ_matematica también es IPU

:- end_tests(explicacion).


% =============================================================================
% Fase A — Nuevas pruebas (deben fallar al principio donde el código no cumple)
% =============================================================================

% -----------------------------------------------------------------------------
% avisos : CA-10 y RF-15  (guía §3.2)
% -----------------------------------------------------------------------------
:- begin_tests(avisos).

% CA-10: rasgo de veto SIN responder -> no se descarta y hay aviso.
test(veto_sin_responder_avisa, true(A == [veto_sin_responder(programar)])) :-
    P = [logica-5, abstraccion-5, tecnologia-5],
    recomendable(P, computacion, alta),
    avisos_carrera(P, computacion, A).

% Error detectado en la revisión: responder 3 NO es «sin responder».
test(veto_respondido_con_3_no_avisa, true(A == [])) :-
    P = [logica-5, abstraccion-5, tecnologia-5, programar-3],
    recomendable(P, computacion, alta),
    avisos_carrera(P, computacion, A).

test(veto_rechazado_descarta, fail) :-
    recomendable([logica-5, abstraccion-5, tecnologia-5, programar-1],
                 computacion, _).

:- end_tests(avisos).

% -----------------------------------------------------------------------------
% validacion : CA-07, RF-10, RF-11  (guía §3.3)
% -----------------------------------------------------------------------------
:- begin_tests(validacion).

test(cero,         true(R == error(fuera_de_rango, logica)))    :- valida_perfil([logica-0], R).
test(seis,         true(R == error(fuera_de_rango, logica)))    :- valida_perfil([logica-6], R).
test(texto,        true(R == error(no_numerico, logica)))       :- valida_perfil([logica-abc], R).
test(desconocido,  true(R == error(rasgo_desconocido, foo)))    :- valida_perfil([foo-3], R).
test(repetido,     true(R == error(rasgo_repetido, logica)))    :- valida_perfil([logica-3, logica-4], R).
test(valido,       true(R == perfil([logica-5, tecnologia-4]))) :- valida_perfil([logica-5, tecnologia-4], R).

test(tres_expectativas, true(R == error(demasiadas_expectativas, []))) :-
    valida_expectativas([investigar, crear, ayudar], R).
test(expectativa_desconocida, true(R == error(expectativa_desconocida, volar))) :-
    valida_expectativas([volar], R).
test(expectativas_validas, true(R == expectativas([crear, ayudar]))) :-
    valida_expectativas([crear, ayudar], R).

% Guarda de los cortes ROJOS de valida_par/3: una sola respuesta.
test(valida_par_determinista, true(L == [error(fuera_de_rango, logica)])) :-
    findall(E, valida_par(logica, 9, E), L).

% Conversión segura de texto (VAL-3, RNF-09): sin crear átomos de texto libre.
test(rasgo_desde_texto_ok, true(R == logica)) :- rasgo_desde_texto("logica", R).
test(rasgo_desde_texto_no, fail) :- rasgo_desde_texto("no_existe_xyz", _).
test(nivel_desde_texto_ok, true(N == ciclo_corto)) :- nivel_desde_texto("ciclo_corto", N).
test(nivel_desde_texto_no, fail) :- nivel_desde_texto("doctorado", _).

:- end_tests(validacion).

% -----------------------------------------------------------------------------
% areas : CA-11, RF-05, RF-06  (guía §3.4)
% -----------------------------------------------------------------------------
:- begin_tests(areas).

% CA-11
test(ca11_ingenieria_no_disponible_en_ciclo_corto, fail) :-
    area_con_carreras(ciclo_corto, ingenieria).
test(salud_disponible_en_ciclo_corto) :-
    area_con_carreras(ciclo_corto, salud_deporte).

% area_con_carreras/2 debe ser semidet (ARE-1): una sola solución.
test(area_con_carreras_semidet, true(N == 1)) :-
    findall(x, area_con_carreras(ipu, salud_deporte), L), length(L, N).

% mejores_areas/3 devuelve como máximo 2 áreas, solo disponibles en el nivel,
% y una sola entrada por área (sin duplicados).
test(mejores_max_dos, true(N =< 2)) :-
    mejores_areas([salud-5, tecnologia-5, sociedad-4], ipu, Dos),
    length(Dos, N).
test(mejores_solo_disponibles, true(Todas == [])) :-
    mejores_areas([tecnologia-5, salud-5], ciclo_corto, Dos),
    findall(A, (member(_-A, Dos), \+ area_con_carreras(ciclo_corto, A)), Todas).
test(mejores_sin_duplicados, true(L == S)) :-
    mejores_areas([salud-5, tecnologia-5], ipu, Dos),
    findall(A, member(_-A, Dos), L), sort(L, S).

:- end_tests(areas).

% -----------------------------------------------------------------------------
% ranking_extra : RF-18, RF-19, RNF-02  (guía §3.5)
% -----------------------------------------------------------------------------
:- begin_tests(ranking_extra).

% RNF-02: ninguna carrera repetida.
test(sin_duplicados) :-
    ranking(ipu, [logica-5, abstraccion-5, tecnologia-5, teoria_matematica-5,
                  empatia-5, trato_personas-5, salud-5], [], Orden),
    findall(C, member(_-C, Orden), L),
    sort(L, S),                       % sort/2 elimina repetidos
    length(L, N), length(S, N).       % misma longitud = no había repetidos

% RF-18: como máximo 3 resultados.
test(top3_maximo_tres, true(N =< 3)) :-
    ranking(ipu, [logica-5, abstraccion-5, tecnologia-5, teoria_matematica-5,
                  empatia-5, trato_personas-5, salud-5], [], Orden),
    top3(Orden, Top), length(Top, N).

% Empate real: matematica y educ_matematica tienen la misma clave.
test(top3_marca_empate) :-
    ranking(ipu, [logica-5, abstraccion-5, teoria_matematica-5], [], Orden),
    top3(Orden, Top),
    memberchk(resultado(matematica, alta, true), Top),
    memberchk(resultado(educ_matematica, alta, true), Top).

% Sin empate: una sola carrera -> empate = false.
test(top3_sin_empate, true(Top == [resultado(computacion, alta, false)])) :-
    ranking(ipu, [logica-5, abstraccion-5, tecnologia-5], [], Orden),
    top3(Orden, Top).

% RF-19: familia.
test(familia_salud, true(F == cuidados_clinicos)) :- familia_de(medicina, F).
test(familia_deriva, true(F == matematica))       :- familia_de(educ_matematica, F).
test(familia_propia, true(F == computacion))      :- familia_de(computacion, F).

:- end_tests(ranking_extra).

% -----------------------------------------------------------------------------
% cortes : pruebas de los cortes de primeros/3  (guía §3.6)
% -----------------------------------------------------------------------------
:- begin_tests(cortes).
% primeros(0, ...) tiene un corte ROJO: sin él daría también [a,b].
test(primeros_cero, true(L == [[]])) :- findall(R, primeros(0, [a,b], R), L).
test(primeros_normal, true(R == [a,b])) :- primeros(2, [a,b,c], R).
test(primeros_corto, true(R == [a])) :- primeros(5, [a], R).
:- end_tests(cortes).

% -----------------------------------------------------------------------------
% servidor : pruebas de la API (capa pura, sin HTTP)  (guía §6.6)
% -----------------------------------------------------------------------------
:- begin_tests(servidor).

% Entradas inválidas -> error_entrada(Codigo, _), nunca excepción genérica.
test(rasgo_desconocido, throws(error_entrada(rasgo_desconocido, _))) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
                           perfil:[_{rasgo:"no_existe", valor:3}]}, _).
test(fuera_de_rango, throws(error_entrada(fuera_de_rango, _))) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
                           perfil:[_{rasgo:"logica", valor:0}]}, _).
test(texto_como_valor, throws(error_entrada(no_numerico, _))) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
                           perfil:[_{rasgo:"logica", valor:"abc"}]}, _).
test(rasgo_repetido, throws(error_entrada(rasgo_repetido, _))) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
                           perfil:[_{rasgo:"logica", valor:3},
                                   _{rasgo:"logica", valor:4}]}, _).
test(tres_expectativas, throws(error_entrada(demasiadas_expectativas, _))) :-
    responder_recomendar(_{nivel:"ipu", areas:[], perfil:[],
                           expectativas:["crear","ayudar","investigar"]}, _).
test(nivel_desconocido, throws(error_entrada(nivel_desconocido, _))) :-
    responder_areas(_{nivel:"doctorado", perfil:[]}, _).

% CA-01: perfil vacío.
test(ca01_vacio) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[], perfil:[]}, Out),
    Out.vacio == true, Out.ranking == [].

% CA-02 con evidencias reales (sin porcentajes).
test(ca02_recomienda_computacion) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
         perfil:[_{rasgo:"logica",valor:5}, _{rasgo:"abstraccion",valor:5},
                 _{rasgo:"tecnologia",valor:5}]}, Out),
    Out.vacio == false,
    [C|_] = Out.ranking,
    C.carrera == "computacion", C.afinidad == "alta", C.empate == false,
    \+ get_dict(porcentaje, C, _),
    C.evidencias \== [].

% CA-10: aviso de veto sin responder.
test(ca10_aviso) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
         perfil:[_{rasgo:"logica",valor:5}, _{rasgo:"abstraccion",valor:5},
                 _{rasgo:"tecnologia",valor:5}]}, Out),
    [C|_] = Out.ranking,
    C.avisos = [_{tipo:"veto_sin_responder", rasgo:"programar"}].

% CA-11 vía API.
test(ca11_ingenieria_no_disponible) :-
    responder_areas(_{nivel:"ciclo_corto", perfil:[]}, Out),
    member(A, Out.areas), A.id == "ingenieria", !,
    A.estado == "no_disponible".

% Máximo 3 y mejores = solo ids.
test(max_tres) :-
    responder_recomendar(_{nivel:"ipu", areas:[], expectativas:[],
         perfil:[_{rasgo:"logica",valor:5}, _{rasgo:"abstraccion",valor:5},
                 _{rasgo:"tecnologia",valor:5}, _{rasgo:"teoria_matematica",valor:5},
                 _{rasgo:"empatia",valor:5}, _{rasgo:"trato_personas",valor:5},
                 _{rasgo:"salud",valor:5}]}, Out),
    length(Out.ranking, N), N =< 3.
test(mejores_solo_ids) :-
    responder_areas(_{nivel:"ipu", perfil:[_{rasgo:"salud",valor:5}]}, Out),
    forall(member(X, Out.mejores), string(X)).

% CA-08 vía API.
test(ca08_otro_nivel) :-
    responder_por_que_no(_{nivel:"ciclo_corto", perfil:[], carrera:"medicina"}, Out),
    Out.motivos = [_{tipo:"otro_nivel", valor:"ipu"}].

% Carrera inexistente -> 400.
test(carrera_desconocida, throws(error_entrada(carrera_desconocida, _))) :-
    responder_por_que_no(_{nivel:"ipu", perfil:[], carrera:"no_existe"}, _).

% Carrera recomendable -> motivos vacíos (no falla).
test(recomendable_sin_motivos) :-
    responder_por_que_no(
        _{nivel:"ipu", carrera:"computacion",
          perfil:[_{rasgo:"logica",valor:5}, _{rasgo:"abstraccion",valor:5},
                  _{rasgo:"tecnologia",valor:5}]}, Out),
    Out.motivos == [].

% Afines: matematica no tiene afín del otro nivel; medicina sí (ciclo corto).
test(afines_matematica_vacio) :-
    responder_afines(_{carrera:"matematica"}, Out), Out.afines == [].
test(afines_medicina) :-
    responder_afines(_{carrera:"medicina"}, Out),
    Out.afines \== [],                               % evita que forall pase por vacío
    forall(member(A, Out.afines), A.nivel == "ciclo_corto").

:- end_tests(servidor).
