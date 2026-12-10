% =============================================================================
% inferencia.pl — Reglas por capas y filtro por nivel de estudio  (tarea 2.2 y 2.3)
% =============================================================================
% Motor de inferencia de Brújula. Aplica las reglas definidas en la propuesta
% Brújula.md (§Conocimiento e inferencia) sobre el perfil efectivo de cada
% carrera (perfil/3) y sus vetos efectivos (veto_de/2), de conocimiento.pl.
%
% Depende de: prolog/conocimiento.pl (proporciona perfil/3, veto_de/2,
%             estilo_de/2 y los operadores combina/con).
%
% Convenciones (Agents.md §5):
%   - Perfil de usuario: lista de pares Rasgo-Valor, p. ej. [logica-5, ...].
%   - fuerte  : valor >= 4.    rechaza : valor <= 2.  (sin tocar estos umbrales)
%   - nivel/3 es la afinidad (alta/media); nivel_estudio/2 es el nivel de estudio.
%   - Consultamos perfil/3 y veto_de/2, nunca combina/veto/ofrece directos.
% =============================================================================

:- encoding(utf8).

% -----------------------------------------------------------------------------
% 1. VALOR, FORTALEZA Y RECHAZO SOBRE EL PERFIL DE USUARIO
% -----------------------------------------------------------------------------

%! valor(+Perfil, +Rasgo, -Valor) is det.
%  Devuelve el valor que el usuario dio al rasgo en su perfil (par Rasgo-Valor).
%  Falla si el rasgo no esta en el perfil (sin respuesta).
valor(P, R, V) :- member(R-V, P).

%! fuerte(+Perfil, +Rasgo) is semidet.
%  El rasgo es una fortaleza: su valor es >= 4.
%  Un rasgo sin responder no es fuerte (valor/3 falla).
fuerte(P, R) :- valor(P, R, V), V >= 4.

%! rechaza(+Perfil, +Rasgo) is semidet.
%  El usuario rechaza el rasgo: su valor es <= 2.
%  Un rasgo sin respuesta no es rechazo (valor/3 falla).
rechaza(P, R) :- valor(P, R, V), V =< 2.

% -----------------------------------------------------------------------------
% 2. ESTILO DEL USUARIO FRENTE AL ESTILO DE LA CARRERA
% -----------------------------------------------------------------------------

%! estilo(+Perfil, +Estilo, -Grado) is nondet.
%  Grado es completo si los dos rasgos del estilo son fuertes, parcial si solo
%  uno lo es. Usa estilo_de/2 de conocimiento.pl (dos rasgos exactos).
estilo(P, E, completo) :- estilo_de(E, [A, B]), fuerte(P, A), fuerte(P, B).
estilo(P, E, parcial)  :- estilo_de(E, [A, B]), solo_uno(P, A, B).

%! solo_uno(+Perfil, +RasgoA, +RasgoB) is nondet.
%  Exactamente uno de los dos rasgos es fuerte (el otro no lo es).
%  La negacion \+ va con A y B ya instanciadas por estilo_de/2 (sin riesgo).
solo_uno(P, A, B) :- fuerte(P, A), \+ fuerte(P, B).
solo_uno(P, A, B) :- fuerte(P, B), \+ fuerte(P, A).

% -----------------------------------------------------------------------------
% 3. NIVEL DE AFINIDAD (ALTA / MEDIA)
% -----------------------------------------------------------------------------

%! nivel(+Perfil, +Carrera, -Afinidad) is nondet.
%  Afinidad alta: el area de interes de la carrera es fuerte y su estilo es
%  completo (los dos rasgos del estilo fuertes).  (RF-12)
%  Afinidad media: el area de interes es fuerte y solo un rasgo del estilo lo
%  es.  (RF-13)
%  Usa perfil/3 (efectivo, incluida herencia por deriva_de) en lugar de
%  combina/2 directamente, para que las 115 carreras entren por el mismo camino.
nivel(P, C, alta)  :- perfil(C, E, A), fuerte(P, A), estilo(P, E, completo).
nivel(P, C, media) :- perfil(C, E, A), fuerte(P, A), estilo(P, E, parcial).

% -----------------------------------------------------------------------------
% 4. VETO Y RECOMENDABILIDAD
% -----------------------------------------------------------------------------

%! descartada(+Perfil, +Carrera, -RasgoVeto) is nondet.
%  La carrera se descarta si el usuario rechaza (<= 2) un rasgo de veto de la
%  carrera, aunque lo demas sea alto.  (RF-14)
%  Un rasgo de veto sin responder NO descarta (RF-15): rechaza/1 falla si no hay
%  valor, y perfil/3 no incluye rasgos sin responder.
descartada(P, C, R) :- veto_de(C, R), rechaza(P, R).

%! recomendable(+Perfil, ?Carrera, ?Afinidad) is nondet.
%  La carrera es recomendable con afinidad alta o media si tiene nivel y no esta
%  descartada por ningun veto.  (RF-12 a RF-14)
%  La negacion \+ va con C y N ya instanciadas por nivel/3 (seguro).
recomendable(P, C, N) :- nivel(P, C, N), \+ descartada(P, C, _).

% -----------------------------------------------------------------------------
% 5. FILTRO POR NIVEL DE ESTUDIO (RF-16)
% -----------------------------------------------------------------------------

%! recomendable_en(+NivelEstudio, +Perfil, ?Carrera, ?Afinidad) is nondet.
%  Como recomendable/3, pero solo para carreras cuyo nivel_estudio/2 coincida
%  con NivelEstudio (ipu | ciclo_corto).  Asi, con ciclo_corto, ninguna carrera
%  de IPU compite, y viceversa.  (RF-04, RF-16)
recomendable_en(Niv, P, C, N) :-
    nivel_estudio(C, Niv),
    recomendable(P, C, N).

% recomendar_en (ahora recomendable_en/4) usa nivel_estudio/2 de carreras.pl;
% si ese hecho falta para una carrera, esta simplemente no compite (sin error).
