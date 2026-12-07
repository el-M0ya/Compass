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

toma(0, _, []) :- !.                 % corte verde: solo evita una cláusula más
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

:- end_tests(explicacion).
