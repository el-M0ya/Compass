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
%  Cortes ROJOS: sin ellos la cláusula final `valida_par(_, _, ok)` también
%  tendría éxito y devolvería ok para entradas inválidas (rasgo desconocido,
%  valor no numérico o fuera de rango).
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
%  Corte ROJO: evita la segunda cláusula recursiva una vez hallado el repetido.
repetido_rasgo([R-_|Resto], R) :- member(R-_, Resto), !.
repetido_rasgo([_|Resto], R)   :- repetido_rasgo(Resto, R).

%! valida_expectativas(+Expectativas, -Resultado) is det.
%  Resultado = expectativas(Expectativas) | error(Codigo, _).
%  Codigos: demasiadas_expectativas, expectativa_desconocida.  (RF-11)
valida_expectativas(Exp, Resultado) :-
    length(Exp, N),
    (   N > 2 -> Resultado = error(demasiadas_expectativas, [])
    ;   list_to_set(Exp, Unicos),          % VAL-4: deduplicación silenciosa
        valida_expectativas_lista(Unicos, Intermedio),
        (   Intermedio = error(_, _) -> Resultado = Intermedio
        ;   Resultado = expectativas(Intermedio)
        )
    ).

%  Corte ROJO: sin él, si el resto de la lista falla, Prolog probaría la
%  cláusula de error `valida_expectativas_lista([E|_], error(...))` aunque E
%  fuera una expectativa válida.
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

% -----------------------------------------------------------------------------
% VAL-3: Conversión segura de texto (RNF-09)
%  Convierte texto en átomos existentes sin crear átomos de texto libre:
%  compara el texto contra los átomos ya registrados en rasgo/3 y demás
%  vocabularios cerrados (RNF-09). Los códigos nivel_desconocido y
%  carrera_desconocida son DECISIÓN DEL AUTOR (propuesta D4).

%! rasgo_desde_texto(+Texto, -Rasgo) is semidet.
%  Texto es una cadena; Rasgo es un átomo ya existente en rasgo/3.
%  Corte VERDE: los id de rasgo/3 son únicos, no hay más soluciones.
rasgo_desde_texto(Texto, R) :-
    string(Texto),
    rasgo(R, _, _),               % R es un átomo ya existente
    atom_string(R, Texto),        % solo compara, no crea
    !.

%! nivel_desde_texto(+Texto, -Nivel) is semidet.
%  Nivel es ipu o ciclo_corto.
%  Corte VERDE: los id de nivel son únicos.
nivel_desde_texto(Texto, N) :-
    string(Texto),
    member(N, [ipu, ciclo_corto]),
    atom_string(N, Texto),
    !.

%! expectativa_desde_texto(+Texto, -Expectativa) is semidet.
%  Expectativa es un átomo válido de expectativa_valida/1.
%  Corte VERDE: los id de expectativa son únicos.
expectativa_desde_texto(Texto, E) :-
    string(Texto),
    expectativa_valida(E),
    atom_string(E, Texto),
    !.

%! carrera_desde_texto(+Texto, -Carrera) is semidet.
%  Carrera es un átomo existente de carrera/1.
%  Corte VERDE: los id de carrera son únicos.
carrera_desde_texto(Texto, C) :-
    string(Texto),
    carrera(C),
    atom_string(C, Texto),
    !.

%! valida_perfil_texto(+PairsTexto, -Resultado) is det.
%  PairsTexto es [Texto-Valor, ...] con Texto cadena y Valor número.
%  Resultado = perfil(Perfil) | error(Codigo, RasgoTexto).
%  Codigos: rasgo_desconocido, no_numerico, fuera_de_rango, rasgo_repetido.
valida_perfil_texto(PairsTexto, Resultado) :-
    valida_pares_texto(PairsTexto, Perfil, Error),
    (   Error = ok, sin_repetidos(Perfil) -> Resultado = perfil(Perfil)
    ;   Error = ok, repetido_rasgo(Perfil, R) -> Resultado = error(rasgo_repetido, R)
    ;   Resultado = Error
    ).

%! valida_pares_texto(+PairsTexto, -Perfil, -Error) is det.
valida_pares_texto([], [], ok).
valida_pares_texto([Texto-Valor|Rest], [R-Valor|Perfil], Error) :-
    valida_par_texto(Texto, Valor, R, Error1),
    (   Error1 = ok -> valida_pares_texto(Rest, Perfil, Error)
    ;   Error = Error1
    ).

%! valida_par_texto(+Texto, +Valor, -Rasgo, -Error) is det.
valida_par_texto(Texto, Valor, R, Error) :-
    (   rasgo_desde_texto(Texto, R)
    ->  (   integer(Valor), between(1, 5, Valor) -> Error = ok
        ;   integer(Valor) -> Error = error(fuera_de_rango, Texto)
        ;   Error = error(no_numerico, Texto)
        )
    ;   Error = error(rasgo_desconocido, Texto)
    ).
