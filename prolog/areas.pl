% =============================================================================
% areas.pl — Fase 1: selección de áreas candidatas  (tarea 2.4)
% =============================================================================
% Fase 1 del flujo (RF-05, RF-06): dado un perfil de usuario y un nivel de
% estudio, calcula las 2 mejores áreas por puntuación y sabe cuáles áreas no
% tienen carreras de ese nivel (se marcan no disponibles).
%
% Depende de: prolog/carreras.pl        (carrera/1, nivel_estudio/2, area/2)
%             prolog/inferencia.pl      (valor/3, para leer el perfil del usuario)
%
% Reglas (design.md §4):
%   - Cada área tiene rasgos de interés (interes_area/2).
%   - La puntuación de un área es el promedio de (valor − 1) / 4 sobre los
%     rasgos de interés que el usuario respondió.
%   - Una área está disponible en un nivel si al menos una carrera de ese
%     nivel la tiene como área (area/2). (RF-06, CA-11)
%   - Los puntos solo ordenan áreas: las reglas deciden, los números ordenan.
% =============================================================================

:- encoding(utf8).
:- use_module(library(lists)).

% -----------------------------------------------------------------------------
% 1. RASGOS DE INTERÉS POR ÁREA
% -----------------------------------------------------------------------------

%! interes_area(?Area, ?Rasgos) is nondet.
%  Rasgos de interés de cada área, tomados del vocabulario de rasgo/3
%  (conocimiento.pl). No se inventan rasgos: solo los que ya existen en el
%  catálogo. Áreas sin rasgo de interés definido en la propuesta quedan sin
%  cláusula (vida_agropecuarias, educacion); su puntuación no se calcula.
interes_area(ingenieria,            [tecnologia]).
interes_area(informatica_datos,     [tecnologia]).
interes_area(exactas_tierra,        [teoria_matematica]).
interes_area(salud_deporte,         [salud]).
interes_area(sociales_humanidades,  [sociedad, conducta]).
interes_area(economia_gestion,      [gestion]).
interes_area(arquitectura_diseno,   [espacios, comunicacion_visual]).

% PENDIENTE (autor): vida_agropecuarias y educacion nunca salen entre las 2
% mejores áreas (no tienen rasgos de interés), e ingenieria e informatica_datos
% empatan siempre (comparten tecnologia). Es una decisión del autor.

% -----------------------------------------------------------------------------
% 2. ÁREA DISPONIBLE EN UN NIVEL
% -----------------------------------------------------------------------------

%! area_con_carreras(+Nivel, +Area) is semidet.
%  El área tiene al menos una carrera en Nivel (ipu | ciclo_corto), según
%  area/2 de carreras.pl. Se usa para marcar áreas como no disponibles.
%  CA-11: ingeniería no disponible en ciclo_corto (no hay carreras CC de esa
%  área), porque no hay carrera(C) con nivel_estudio(C,ciclo_corto) y
%  area(C,ingenieria).
%  once/1 evita una solución por cada carrera del área (ARE-1): es semidet.
area_con_carreras(Niv, A) :-
    once(( carrera(C), nivel_estudio(C, Niv), area(C, A) )).

% -----------------------------------------------------------------------------
% 3. PUNTUACIÓN DE UN ÁREA PARA UN PERFIL
% -----------------------------------------------------------------------------

%! area_candidata(+Perfil, +Area, -Puntos) is semidet.
%  Puntuación del área para el perfil: promedio de (V − 1) / 4 sobre los
%  rasgos de interés del área que el usuario respondió (valor/3). Rasgos sin
%  respuesta no suman. Falla si el área no tiene rasgos o ninguno respondió.
area_candidata(P, A, Pts) :-
    interes_area(A, Rs),
    findall(X, (member(R, Rs), valor(P, R, V), X is (V - 1) / 4), Xs),
    Xs \== [],
    sum_list(Xs, S),
    length(Xs, N),
    Pts is float(S) / N.

% -----------------------------------------------------------------------------
% 4. LAS 2 MEJORES ÁREAS DEL NIVEL
% -----------------------------------------------------------------------------

%! mejores_areas(+Perfil, +Nivel, -Dos) is det.
%  Las mejores áreas disponibles en Nivel, ordenadas de mayor a menor
%  puntuación. Devuelve 0, 1 o 2 áreas. (RF-05)
mejores_areas(P, Niv, Dos) :-
    findall(Pt-A, (area_candidata(P, A, Pt), area_con_carreras(Niv, A)), L),
    sort(2, @=<, L, ByArea),    % arg 2 (área) ascendente, estable
    sort(1, @>=, ByArea, Orden),% arg 1 (puntos) descendente; empates por área asc
    primeros(2, Orden, Dos).

%! primeros(+N, +Lista, -Primeros) is det.
%  Toma los N primeros elementos de Lista (N = 2 en mejores_areas/3).
%  Corte de la primera cláusula: ROJO (sin él, primeros(0,[a,b],R) da también [a,b]).
%  Corte de la segunda cláusula: VERDE (solo evita cláusulas extra, no cambia el resultado).
primeros(0, _, []) :- !.
primeros(_, [], []) :- !.
primeros(N, [X|Xs], [X|Ys]) :-
    N1 is N - 1,
    primeros(N1, Xs, Ys).

% -----------------------------------------------------------------------------
% 5. RASGOS NECESARIOS PARA LA SEGUNDA FASE
% -----------------------------------------------------------------------------

%! rasgos_necesarios(+Area, +Nivel, +Perfil, -RasgosFaltantes) is det.
%  Devuelve los rasgos que faltan por responder para determinar la afinidad de
%  las carreras del área de ese nivel: rasgos de interés del área (interes_area/2)
%  más los rasgos de estilo y veto de cada carrera candidata del nivel (área
%  principal o secundaria), excluyendo los que el usuario ya respondió (valor/3).
%  DECISIÓN DEL AUTOR: esta función y la ruta /api/cuestionario no están en
%  design.md (propuesta D3). Se mantienen, pero falta documentarlas.
rasgos_necesarios(Area, Nivel, Perfil, Faltantes) :-
    findall(R, (
        (   interes_area(Area, Rs), member(R, Rs)
        ;   carrera(C),
            nivel_estudio(C, Nivel),
            (   area(C, Area)
            ;   area_secundaria(C, Area)
            ),
            (   perfil(C, E, _), estilo_de(E, Rs2), member(R, Rs2)
            ;   veto_de(C, R)
            )
        ),
        \+ valor(Perfil, R, _)
    ), Todos),
    list_to_set(Todos, Faltantes).

%! carrera_en_areas(+Areas, +Carrera) is semidet.
%  La carrera entra en la fase 2 si su área principal o secundaria está en Areas
%  (RF-05). DECISIÓN DEL AUTOR: confirmar que este filtro corresponde a
%  /api/recomendar.
carrera_en_areas(Areas, C) :-
    member(A, Areas),
    (   area(C, A)
    ;   area_secundaria(C, A) ).
