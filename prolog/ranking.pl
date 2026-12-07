% =============================================================================
% ranking.pl — Puntos, empates y máximo 3  (tarea 2.5)
% =============================================================================
% Ordena las carreras recomendables de un nivel según RF-17:
%   (1) nivel de afinidad (alta antes que media);
%   (2) promedio de (respuesta − 1) / 4 en los rasgos respondidos que la
%       carrera necesita;
%   (3) expectativas coincidentes.
%
% Depende de: prolog/inferencia.pl    (recomendable_en/4, valor/3)
%             prolog/conocimiento.pl  (necesita/2, ofrece_de/2, estilo_de/2)
% =============================================================================

:- encoding(utf8).
:- use_module(library(lists)).

%! peso(+Afinidad, -Peso) is det.
%  Cuánto vale cada nivel de affinidad para ordenar (alta por delante de media).
peso(alta,  2).
peso(media, 1).

%! necesita(+Carrera, -Rasgo) is nondet.
%  Rasgos que una carrera necesita: su área de interés y los dos rasgos de su
%  estilo. Usa perfil/3 (efectivo, con herencia) en lugar de combina/2, para que
%  las 115 carreras entren por el mismo camino (design.md §2.2).
necesita(C, R) :- perfil(C, _, R).                    % área de interés
necesita(C, R) :- perfil(C, E, _),                    % rasgos del estilo
    estilo_de(E, Rs),
    member(R, Rs).

%! puntos(+Perfil, +Carrera, -Pts) is semidet.
%  Promedio de (V − 1) / 4 sobre los rasgos que la carrera necesita y que el
%  usuario respondió (valor/3 de inferencia.pl). Rasgos sin respuesta no suman.
%  Falla si la carrera no tiene rasgos del perfil respondidos (no ordenable).
puntos(P, C, Pts) :-
    findall(X, (necesita(C, R), valor(P, R, V), X is (V - 1) / 4), Xs),
    Xs \== [],
    sum_list(Xs, S),
    length(Xs, N),
    Pts is float(S) / N.

%! coincidencias(+Expectativas, +Carrera, -N) is det.
%  Cuántas expectativas del usuario ofrece la carrera (ofrece_de/2). Desempatan.
coincidencias(Exp, C, N) :-
    findall(E, (member(E, Exp), ofrece_de(C, E)), Es),
    length(Es, N).

%! ranking(+NivelEstudio, +Perfil, +Expectativas, -Orden) is det.
%  Orden de carreras recomendables en NivelEstudio (ipu | ciclo_corto), de mejor
%  a peor. Cada elemento es k(Peso, Puntos, Coincidencias)-Carrera.  (RF-17,
%  RF-16: usa recomendable_en/4, que filtra por nivel de estudio.)
ranking(Niv, P, Exp, Orden) :-
    findall(k(W, Pts, Nc)-C,
            ( recomendable_en(Niv, P, C, NivAfin),
              peso(NivAfin, W),
              puntos(P, C, Pts),
              coincidencias(Exp, C, Nc) ),
            L),
    sort(1, @>=, L, Orden).

% short: carreras sin puntos (ningún rasgo de necesita respondido) se excluyen
% del ranking; como ser recomendable exige el área fuerte, no ocurre en la
% práctica. si cambia, revisar puntos/3.
