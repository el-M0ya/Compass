% =============================================================================
% validacion.pl — Validación de entradas  (tarea 4.1)
% =============================================================================
% Valida los pares Rasgo-Valor del perfil y las expectativas que vienen del
% JSON de la API. Toda entrada inválida devuelve un código de error (nunca una
% excepción ni una caída), que la interfaz traduce a mensaje en español.
%
% Depende de: prolog/conocimiento.pl  (rasgo/3)
% =============================================================================

:- encoding(utf8).

%! valida_perfil(+Pares, -Resultado) is det.
%  Pares es la lista [Rasgo-Valor, ...] que viene del JSON.
%  Resultado = perfil(Perfil) | error(Codigo, Rasgo).
%  Codigos: rasgo_desconocido, no_numerico, fuera_de_rango, rasgo_repetido.  (RF-10)
valida_perfil(Pares, Resultado) :-
    valida_pares(Pares, Perfil, Error),
    (   Error = ok, sin_repetidos(Perfil) -> Resultado = perfil(Perfil)
    ;   Error = ok, repetido_rasgo(Perfil, R) -> Resultado = error(rasgo_repetido, R)
    ;   Resultado = Error
    ).

%! valida_pares(+Pares, -Perfil, -Error) is det.
%  Valida cada par; Error = ok o error(Codigo, Rasgo) del primero fallido.
valida_pares([], [], ok).
valida_pares([R-V|Rest], [R-V|Perfil], Error) :-
    valida_par(R, V, Error1),
    (   Error1 = ok -> valida_pares(Rest, Perfil, Error)
    ;   Error = Error1
    ).

%! valida_par(+Rasgo, +Valor, -Error) is det.
%  Error = ok si el rasgo es conocido y el valor es entero en 1..5.
%  Cortes VERDES: una vez identificado el tipo de error no se prueban alternativas.
valida_par(R, _, error(rasgo_desconocido, R)) :- \+ rasgo(R, _, _), !.
valida_par(R, V, error(no_numerico, R))     :- \+ integer(V), !.
valida_par(R, V, error(fuera_de_rango, R)) :- integer(V), \+ between(1, 5, V), !.
valida_par(_, _, ok).

%! sin_repetidos(+Perfil) is semidet.
%  Cierto si no hay dos pares con el mismo rasgo.
sin_repetidos([]).
sin_repetidos([R-_|Resto]) :- \+ member(R-_, Resto), sin_repetidos(Resto).

%! repetido_rasgo(+Perfil, -Rasgo) is semidet.
%  Devuelve un rasgo que aparece mas de una vez.
repetido_rasgo([R-_|Resto], R) :- member(R-_, Resto), !.
repetido_rasgo([_|Resto], R)   :- repetido_rasgo(Resto, R).

%! valida_expectativas(+Expectativas, -Resultado) is det.
%  Resultado = expectativas(Expectativas) | error(Codigo, _).
%  Codigos: demasiadas_expectativas, expectativa_desconocida.  (RF-11)
valida_expectativas(Exp, Resultado) :-
    length(Exp, N),
    (   N > 2 -> Resultado = error(demasiadas_expectativas, [])
    ;   valida_expectativas_lista(Exp, Intermedio),
        (   Intermedio = error(_, _) -> Resultado = Intermedio
        ;   Resultado = expectativas(Intermedio)
        )
    ).

valida_expectativas_lista([], []).
valida_expectativas_lista([E|Rest], Resultado) :-
    expectativa_valida(E), !,
    valida_expectativas_lista(Rest, RestResultado),
    (   RestResultado = error(_, _) -> Resultado = RestResultado
    ;   Resultado = [E|RestResultado]
    ).
valida_expectativas_lista([E|_], error(expectativa_desconocida, E)).

%! expectativa_valida(+Expectativa) is semidet.
%  Expectativas posibles (RF-03, RF-11).
expectativa_valida(investigar).
expectativa_valida(crear).
expectativa_valida(ayudar).
expectativa_valida(mejorar_organizaciones).

% short: valida_perfil se detiene en el primer error; no informa de todos a la vez.
