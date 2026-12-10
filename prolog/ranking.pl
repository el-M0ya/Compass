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
%             prolog/conocimiento.pl  (ofrece_de/2, estilo_de/2, perfil/3)
%  necesita/2 se define en este mismo archivo (no en conocimiento.pl).
% =============================================================================

:- encoding(utf8).
:- use_module(library(lists)).

%! peso(+Afinidad, -Peso) is det.
%  Cuánto vale cada nivel de afinidad para ordenar (alta por delante de media).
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

% Carreras sin puntos (ningún rasgo de necesita respondido) se excluyen del
% ranking; como ser recomendable exige el área fuerte, no ocurre en la
% práctica. Si cambia, revisar puntos/3.

% -----------------------------------------------------------------------------
% RNK-1: top3/2  (RF-18) y RNK-2: familia_de/2, agrupar_familias/2  (RF-19)
% -----------------------------------------------------------------------------

%! top3(+Orden, -Top) is det.
%  Hasta los 3 primeros de Orden (k(W,Pts,N)-Carrera) como
%  resultado(Carrera, Afinidad, Empate). Afinidad por peso(W): alta/media.
%  Empate (RF-18): la clave k(W,_,_) se repite en más de una entrada de Orden,
%  incluidas las que quedan fuera del top.
%  DECISIÓN DEL AUTOR (D7): solo marcar el empate, máximo 3 tarjetas (no extras).
top3(Orden, Top) :-
    tres_primeros(Orden, Tres),
    findall(resultado(C, Afin, Emp),
            (   member(K-C, Tres),
                K = k(W, _, _),
                peso(Afin, W),
                (   clave_repetida(K, Orden) -> Emp = true ; Emp = false ) ),
            Top).

% Toma hasta los 3 primeros elementos; si hay menos, devuelve todos. Det.
tres_primeros(Orden, Tres) :-
    (   length(Tres, 3), append(Tres, _, Orden) -> true
    ;   Tres = Orden ).

% clave_repetida/2: la clave K aparece en más de una entrada de Orden.
clave_repetida(K, Orden) :-
    findall(x, member(K-_, Orden), L),
    L = [_, _|_].

%! familia_de(+Carrera, -Familia) is det.
%  La subfamilia (Salud y Deporte) si existe; si no, la raíz de la cadena
%  deriva_de; si no, la propia carrera.
familia_de(C, F) :- subfamilia(C, F), !.    % ROJO: sin él, anestesia_ts daría
                                            % también la familia de medicina y
                                            % ella misma
familia_de(C, F) :- deriva_de(C, B), !,     % ROJO: sin él, daría también C
                    familia_de(B, F).       % como familia propia
familia_de(C, C).

%! agrupar_familias(+Top, -Grupos) is det.
%  Para las carreras empatadas de Top, agrupa por familia_de/2:
%  Familia-[Carreras]. Carreras no empatadas no aparecen.
agrupar_familias(Top, Grupos) :-
    findall(C, member(resultado(C, _, true), Top), Empatadas),
    findall(F-Cs,
            (   member(C, Empatadas),
                familia_de(C, F),
                findall(C2, (member(C2, Empatadas), familia_de(C2, F)), Cs)
            ),
            Raw),
    list_to_set(Raw, Grupos).
