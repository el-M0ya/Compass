% =============================================================================
% explicacion.pl — Metaintérprete y pruebas de inferencia  (tarea 3.1)
% =============================================================================
% Metaintérprete que recorre las reglas de inferencia y registra cada paso, de
% modo que la explicación sale de la misma prueba que produce la recomendación
% (RF-21). Nunca se construyen explicaciones a mano.
%
% Depende de: prolog/conocimiento.pl  (perfil/3, estilo_de/2, veto_de/2,
%                                   ofrece_de/2, operadores combina/con)
%             prolog/inferencia.pl    (valor/3, fuerte/2, rechaza/2,
%                                   nivel/3, descartada/3, recomendable/3,
%                                   recomendable_en/4)
%             prolog/ranking.pl       (necesita/2, usado por motivo/3)
% =============================================================================

:- encoding(utf8).
:- use_module(library(lists)).

% -----------------------------------------------------------------------------
% 3.1 — Metaintérprete: explicable/1, probar/2, evidencias/2
% -----------------------------------------------------------------------------

%! explicable(?Meta) is nondet.
%  Metas cuyo paso puede ser rastreado por el metaintérprete probar/2.
explicable(recomendable(_, _, _)).
explicable(recomendable_en(_, _, _, _)).
explicable(nivel(_, _, _)).
explicable(estilo(_, _, _)).
explicable(solo_uno(_, _, _)).
explicable(fuerte(_, _)).
explicable(perfil(_, _, _)).

%! probar(+Meta, -Prueba) is nondet.
%  Ejecuta Meta registrando cada paso en Prueba (árbol de prueba).
%  Los cortes son ROJOS (Agents.md §5): sin ellos, una conjunción o una regla
%  también caería en la última cláusula de probar/2 (dato/2).
probar(true, true) :- !.
probar((A, B), (PA, PB)) :- !, probar(A, PA), probar(B, PB).
probar(\+ G, no(G)) :- !, \+ G.
probar(M, regla(M, Prueba)) :-
    explicable(M), !,
    clause(M, Cuerpo),
    probar(Cuerpo, Prueba).
probar(M, dato(M)) :- call(M).

%! evidencias(+Prueba, -Evidencias) is det.
%  Extrae los pares Rasgo-Valor (R-V) de una prueba generada por probar/2,
%  sin repetidos (EXP-4).
evidencias(Prueba, E) :-
    evidencias_brutos(Prueba, E0),
    list_to_set(E0, E).

%  Auxiliar recursivo de evidencias/2. Los cortes son VERDES: solo ordenan las
%  cláusulas de la recursividad sobre (A,B) y sobre regla/2, sin cambiar el
%  conjunto de pares Rasgo-Valor extraído.
evidencias_brutos((A, B), E) :- !,
    evidencias_brutos(A, EA),
    evidencias_brutos(B, EB),
    append(EA, EB, E).
evidencias_brutos(regla(fuerte(P, R), _), [R-V]) :- !,
    valor(P, R, V).
evidencias_brutos(regla(_, Prueba), E) :- !,
    evidencias_brutos(Prueba, E).
evidencias_brutos(_, []).

% -----------------------------------------------------------------------------
% 3.2 — Motivos de "¿por qué no?": motivo/3, estado/3, por_que_no/3
% -----------------------------------------------------------------------------

%! motivo(+Perfil, +Carrera, -Motivo) is nondet.
%  Motivo por el que una carrera no es recomendable: veto, respuesta baja o
%  dato ausente.  (RF-22)
motivo(P, C, vetada(R)) :- descartada(P, C, R).
motivo(P, C, falta(R, Estado)) :-
    necesita(C, R),
    \+ fuerte(P, R),
    estado(P, R, Estado).

%! estado(+Perfil, +Rasgo, -Estado) is nondet.
%  Cómo respondió el usuario al rasgo: respondio(V) o sin_respuesta.
estado(P, R, respondio(V))  :- valor(P, R, V).
estado(P, R, sin_respuesta) :- \+ valor(P, R, _).

%! por_que_no(+Perfil, +Carrera, -Motivos) is semidet.
%  Lista los motivos por los que C no es recomendable para P.  (RF-22, CA-05)
%  Falla si la carrera es recomendable. Usa recomendable/3 (sin filtro de
%  nivel): para el caso base de Brújula.md.
por_que_no(P, C, Motivos) :-
    \+ recomendable(P, C, _),
    findall(M, motivo(P, C, M), Motivos).

% -----------------------------------------------------------------------------
% 3.3 — Otro nivel: otro_nivel/1, afin_otro_nivel/2
% -----------------------------------------------------------------------------

%! otro_nivel(+NivelEstudio, +Carrera, -Motivo) is det.
%  Motivo otro_nivel/1 cuando la carrera pertenece al nivel de estudio distinto
%  al elegido.  (RF-23, CA-08)
otro_nivel(Niv, C, otro_nivel(Otro)) :-
    nivel_estudio(C, Otro),
    Otro \== Niv.

%! por_que_no_nivel(+NivelEstudio, +Perfil, +Carrera, -Motivos) is semidet.
%  Como por_que_no/3 pero recibiendo el nivel de estudio. Si la carrera es del
%  otro nivel, el único motivo es otro_nivel/1 (RF-23).
%  Corte ROJO: sin él, la segunda cláusula también tiene éxito para una carrera
%  del otro nivel y da una segunda respuesta con otros motivos.
por_que_no_nivel(Niv, _, C, [Motivo]) :-
    otro_nivel(Niv, C, Motivo),
    !.                          % ROJO: evita la 2.ª cláusula para otro nivel
por_que_no_nivel(Niv, P, C, Motivos) :-
    \+ recomendable_en(Niv, P, C, _),
    findall(M, motivo(P, C, M), Motivos).

%! afin_otro_nivel(+Carrera, -Afin) is nondet.
%  Carreras afines del otro nivel, calculadas con deriva_de/2 (RF-24).
%  Solo carreras del nivel distinto al de C.
afin_otro_nivel(C, Afin) :-
    relacionada(C, Afin),
    nivel_estudio(C, N1),
    nivel_estudio(Afin, N2),
    N1 \== N2.                   % solo del OTRO nivel (RF-24)

relacionada(C, Afin) :- deriva_de(Afin, C).
relacionada(C, Afin) :- deriva_de(C, Afin).

% -----------------------------------------------------------------------------
% Avisos (RF-15, CA-10)
% -----------------------------------------------------------------------------

%! avisos_carrera(+Perfil, +Carrera, -Avisos) is det.
%  Avisos de la carrera C para el perfil P. Un rasgo de veto sin responder
%  (\+ valor(P, R, _)) no descarta la carrera (RF-15) pero avisa.
%  Corte: ninguno (findall + list_to_set, determinista).
avisos_carrera(P, C, Avisos) :-
    findall(veto_sin_responder(R),
            (   veto_de(C, R),
                \+ valor(P, R, _) ),          % SRV-11: "sin responder", no "no fuerte"
            Avisos0),
    list_to_set(Avisos0, Avisos).
