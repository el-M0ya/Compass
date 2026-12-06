# Brújula: propuesta de proyecto

Brújula será un sistema experto en Prolog que recomienda carreras mediante reglas y demuestra **por qué sí y por qué no**. Las reglas deciden qué es recomendable; los números solo ordenan.

## Objetivo y alcance

**Objetivo:** construir en 10 días un sistema que infiera afinidades vocacionales a partir de un cuestionario y justifique cada conclusión con las reglas usadas.

| Aspecto | Idea inicial | Esta propuesta |
| --- | --- | --- |
| Razonamiento | Coincidencias y suma ponderada | Reglas en capas y vetos |
| Resultado | Porcentaje de compatibilidad | Afinidad alta o media; hasta 3 carreras |
| Explicación | Razones construidas junto al cálculo | Prueba obtenida con un metaintérprete |
| Preguntas del usuario | ¿Qué estudiar? | Además: ¿por qué? y ¿por qué no? |
| Carreras | 88 | X con perfiles diferenciados |

- **Carreras:** En Plan de Plazas.md.
- **Cuestionario:** N preguntas de escala 1–5 (con opción «no sé») y 1 pregunta de expectativas (hasta 2 opciones).
- **Interfaz:** Web, Astro
- **Fuera de alcance:**  base de datos, cuentas, lenguaje natural, IA y Haskell.

## Conocimiento e inferencia

El perfil es una lista como `[logica-5, abstraccion-4]` que se pasa como argumento. Cada carrera combina un **estilo** (dos rasgos) con un **área** de interés.

&#91;embedded content: flujo de inferencia en 6 pasos\]

**conocimiento.pl**

```prolog
:- op(700, xfx, combina).
:- op(650, xfx, con).

computacion  combina analitico      con tecnologia.
matematica   combina analitico      con teoria_matematica.
industrial   combina sistemico      con gestion.
medicina     combina asistencial    con salud.
psicologia   combina asistencial    con conducta.
derecho      combina argumentativo  con sociedad.
arquitectura combina creativo       con espacios.
diseno       combina creativo       con comunicacion_visual.

estilo_de(analitico,     [logica, abstraccion]).
estilo_de(sistemico,     [organizacion, resolucion_problemas]).
estilo_de(asistencial,   [empatia, trato_personas]).
estilo_de(argumentativo, [expresion, lectura_critica]).
estilo_de(creativo,      [creatividad, sentido_visual]).

veto(computacion, programar).
veto(medicina, entornos_clinicos).
veto(derecho, lectura_extensa).

ofrece(computacion, investigar).
ofrece(computacion, crear).
ofrece(matematica, investigar).
ofrece(industrial, mejorar_organizaciones).
ofrece(medicina, ayudar).
ofrece(medicina, investigar).
ofrece(psicologia, ayudar).
ofrece(derecho, ayudar).
ofrece(arquitectura, crear).
ofrece(diseno, crear).
```

**inferencia.pl**

```prolog
valor(P, R, V) :- member(R-V, P).
fuerte(P, R)   :- valor(P, R, V), V >= 4.
rechaza(P, R)  :- valor(P, R, V), V =< 2.

estilo(P, E, completo) :- estilo_de(E, [A, B]), fuerte(P, A), fuerte(P, B).
estilo(P, E, parcial)  :- estilo_de(E, [A, B]), solo_uno(P, A, B).

solo_uno(P, A, B) :- fuerte(P, A), \+ fuerte(P, B).
solo_uno(P, A, B) :- fuerte(P, B), \+ fuerte(P, A).

nivel(P, C, alta)  :- C combina E con A, fuerte(P, A), estilo(P, E, completo).
nivel(P, C, media) :- C combina E con A, fuerte(P, A), estilo(P, E, parcial).

descartada(P, C, R) :- veto(C, R), rechaza(P, R).

recomendable(P, C, N) :- nivel(P, C, N), \+ descartada(P, C, _).

necesita(C, R) :- C combina _ con R.
necesita(C, R) :- C combina E con _, estilo_de(E, Rs), member(R, Rs).
```

- **Alta:** interés en el área y los dos rasgos del estilo.
- **Media:** interés en el área y solo uno de los dos rasgos demostrado.
- **Veto:** rechazar algo esencial descarta la carrera, aunque lo demás sea alto.
- **Sin respuesta:** no cuenta como fortaleza ni como rechazo; se informa como dato faltante.

## Explicaciones y ranking

La explicación sale de la misma prueba que produce la recomendación: un metaintérprete recorre las reglas y guarda cada paso.

**explicacion.pl**

```prolog
explicable(recomendable(_, _, _)).
explicable(nivel(_, _, _)).
explicable(estilo(_, _, _)).
explicable(solo_uno(_, _, _)).
explicable(fuerte(_, _)).

probar(true, true) :- !.
probar((A, B), (PA, PB)) :- !, probar(A, PA), probar(B, PB).
probar(\+ G, no(G)) :- !, \+ G.
probar(M, regla(M, Prueba)) :-
    explicable(M), !, clause(M, Cuerpo), probar(Cuerpo, Prueba).
probar(M, dato(M)) :- call(M).

evidencias((A, B), E) :- !,
    evidencias(A, EA), evidencias(B, EB), append(EA, EB, E).
evidencias(regla(fuerte(P, R), _), [R-V]) :- !, valor(P, R, V).
evidencias(regla(_, Prueba), E) :- !, evidencias(Prueba, E).
evidencias(_, []).

motivo(P, C, vetada(R)) :- descartada(P, C, R).
motivo(P, C, falta(R, Estado)) :-
    necesita(C, R), \+ fuerte(P, R), estado(P, R, Estado).

estado(P, R, respondio(V))  :- valor(P, R, V).
estado(P, R, sin_respuesta) :- \+ valor(P, R, _).

por_que_no(P, C, Motivos) :-
    \+ recomendable(P, C, _),
    findall(M, motivo(P, C, M), Motivos).
```

Los cortes de `probar/2` son **rojos**: sin ellos, una conjunción o una regla también caería en la última cláusula.

| Consulta | Respuesta |
| --- | --- |
| `por_que_no([logica-5, abstraccion-2], computacion, M).` | `M = [falta(tecnologia, sin_respuesta), falta(abstraccion, respondio(2))]` |
| `recomendable([logica-5, tecnologia-5], C, N).` | `C = computacion, N = media` |

### Ranking

Se ordena por nivel, luego por el promedio de `(respuesta − 1) / 4` en los rasgos respondidos y, por último, por expectativas coincidentes.

**ranking.pl**

```prolog
peso(alta, 2).
peso(media, 1).

puntos(P, C, Pts) :-
    findall(X, (necesita(C, R), valor(P, R, V), X is (V - 1) / 4), Xs),
    sum_list(Xs, S), length(Xs, N), N > 0,
    Pts is float(S) / N.

coincidencias(Exp, C, N) :-
    findall(E, (member(E, Exp), ofrece(C, E)), Es), length(Es, N).

ranking(P, Exp, Orden) :-
    findall(k(W, Pts, N)-C,
            ( recomendable(P, C, Niv), peso(Niv, W),
              puntos(P, C, Pts), coincidencias(Exp, C, N) ),
            L),
    sort(1, @>=, L, Orden).
```

- La interfaz muestra como máximo 3 carreras, indica los empates (incluido uno en el tercer puesto) y no muestra porcentajes.
- Si la lista queda vacía, dice que no hay recomendación clara y ofrece consultar «¿por qué no?».

### Extensión opcional: ¿qué tendría que cambiar?

Busca qué rasgo, por sí solo, haría recomendable una carrera si valiera 4. Sirve para mostrar la sensibilidad del modelo, no para sugerir qué responder.

```prolog
clave(C, R) :- necesita(C, R).
clave(C, R) :- veto(C, R).

con_valor(P, R, V, [R-V|Resto]) :-
    findall(S-W, (member(S-W, P), S \== R), Resto).

cambiaria(P, C, R) :-
    \+ recomendable(P, C, _), clave(C, R), \+ fuerte(P, R),
    con_valor(P, R, 4, Q), recomendable(Q, C, _).
```

## Asignatura y arquitectura

El proyecto usa contenidos de las seis conferencias de Prolog.

| Conferencia | Dónde se demuestra |
| --- | --- |
| 1. Listas y recursividad | Perfil como lista; recorrido recursivo en `evidencias/2` |
| 2. Unificación | `R-V` en el perfil; cabezas de las reglas |
| 3. Resolución SLD | Árbol de `recomendable/3` para un perfil pequeño, en la defensa |
| 4. Corte y negación | Vetos con `\+`; cortes de `probar/2` |
| 5. Aritmética y operadores | `puntos/3`; operadores `combina` y `con` |
| 6. Metaprogramación y segundo orden | `clause/2`, `findall/3`, módulos |

| Archivo | Responsabilidad |
| --- | --- |
| `conocimiento.pl` | Operadores, carreras, estilos, vetos y expectativas |
| `inferencia.pl` | Reglas por capas y `necesita/2` |
| `ranking.pl` | Puntos y orden |
| `explicacion.pl` | Pruebas, por qué no y extensión |
| `interfaz.pl` | Preguntas, validación, menú y textos |
| `pruebas.plt` | Pruebas con `plunit` |

Conviene empezar sin módulos y añadirlos cuando todo funcione. Al hacerlo, `clause/2` y los operadores necesitan atención: hay que exportar los operadores y calificar las metas del metaintérprete.

## Pruebas

Los resultados esperados se fijan antes de ajustar las reglas.

| Caso | Resultado esperado |
| --- | --- |
| Perfil vacío | Ranking vacío |
| Área y estilo completos | Afinidad alta |
| Área y un rasgo del estilo | Afinidad media |
| Perfil de Medicina que rechaza entornos clínicos | Descartada, con el veto como motivo |
| Mismo perfil en otro orden | Mismo ranking, salvo el orden entre empates |
| Cualquier perfil válido | Ninguna carrera repetida |
| Respuesta 0, 6, texto o rasgo repetido | Rechazada por la validación |
| Un perfil de referencia por carrera | Esa carrera entre las 3 primeras |

```prolog
:- begin_tests(brujula).

test(perfil_vacio, true(R == [])) :-
    ranking([], [], R).

test(afinidad_media, all(C-N == [computacion-media])) :-
    recomendable([logica-5, tecnologia-5], C, N).

test(veto, fail) :-
    recomendable([empatia-5, trato_personas-5, salud-5,
                  entornos_clinicos-1], medicina, _).

:- end_tests(brujula).
```

## Plan de 10 pasos

| Paso | Trabajo | Se da por terminado cuando |
| --- | --- | --- |
| 1 | Vocabulario de rasgos y fuentes de cada carrera | Cada perfil tiene una justificación escrita |
| 2 | Hechos, reglas por capas y primeras pruebas | Las consultas funcionan para a carreras |
| 3 | Cuestionario mínimo y ranking | Hay una ejecución completa con a carreras |
| 4 | Las b carreras restantes | Las X tienen perfil de referencia |
| 5 | Metaintérprete y «¿por qué?» | Cada recomendación muestra sus evidencias |
| 6 | «¿Por qué no?» | Distingue veto, respuesta baja y dato ausente |
| 7 | Cuestionario completo, validación y textos | Ninguna entrada inválida rompe el programa |
| 8 | Pruebas y ajuste de reglas | Todas las pruebas pasan |
| 9 | Módulos, documentación y árbol SLD | El proyecto carga desde cero |
| 10 | Ensayo de la defensa y margen | Demostración completa sin cambios de código |

La extensión opcional solo se hace si el día 8 termina con tiempo.

## Limitaciones y pendientes

- Brújula orienta; no es una prueba psicométrica ni decide qué debe estudiar nadie.
- Las aptitudes son autopercibidas, y los umbrales (≥ 4 y ≤ 2) son decisiones de diseño.
- Una carrera sin respuesta en su rasgo de veto no se descarta; la interfaz debe advertirlo.
- Los perfiles de carrera de esta propuesta son provisionales: falta contrastarlos con planes de estudio.
- Por confirmar: formato de entrega y defensa que exige la asignatura.
