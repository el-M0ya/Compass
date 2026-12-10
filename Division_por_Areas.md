# Brújula: división de carreras por áreas

Las fronteras entre áreas son decisiones de diseño y se pueden ajustar.

## Estructura

- **Un solo catálogo y un solo conjunto de áreas.** El nivel (IPU o Ciclo Corto) es un atributo de cada carrera, no un catálogo aparte.
- **Flujo del usuario:** elige el nivel, luego hace el cuestionario de áreas (o elige el área directamente) y por último el cuestionario de la propia área. El nivel solo filtra qué carreras compiten.
- Las carreras de Ciclo Corto (Técnico Superior, T.S.) heredan su perfil de una carrera afín mediante `deriva_de`.

## Cambios respecto al plan de plazas

- Se añaden **Periodismo** y **Relaciones Internacionales**, que no figuran en `Plan_de_Plazas.md`. Su CES está por confirmar.
- IPU pasa de 88 a **90 carreras**; con las 25 de Ciclo Corto, el catálogo suma **115**.

## Resumen por área

| Área | IPU | Ciclo Corto | Total | Cuestionario propio |
|---|---:|---:|---:|---|
| Ingeniería | 14 | 0 | 14 | Sí |# Brújula: propuesta de proyecto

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

| Informática y Datos | 6 | 1 | 7 | Sí (corto) |
| Ciencias Exactas y de la Tierra | 9 | 0 | 9 | Sí |
| Ciencias de la Vida y Agropecuarias | 8 | 0 | 8 | Sí |
| Salud y Deporte | 12 | 19 | 31 | Sí, por subfamilia |
| Ciencias Sociales y Humanidades | 12 | 1 | 13 | Sí |
| Economía y Gestión | 3 | 4 | 7 | No, se listan |
| Arquitectura y Diseño | 3 | 0 | 3 | No, se listan |
| Educación | 23 | 0 | 23 | Una pregunta de subgrupo |
| **Total** | **90** | **25** | **115** | |

Áreas sin carreras de Ciclo Corto: Ingeniería, Exactas y de la Tierra, Ciencias de la Vida, Arquitectura y Diseño, y Educación. En ese nivel se muestran como no disponibles.

**Pertenencia múltiple:** la columna «También en» indica el área secundaria. Hay 30 carreras con doble pertenencia: 29 de IPU y 1 de Ciclo Corto. Las demás carreras de Ciclo Corto todavía no tienen área secundaria; podrían heredarla de su carrera afín.

**Columna «Deriva de»:** solo para Ciclo Corto. Es la carrera de IPU de la que hereda el perfil (provisional).

---

## 1. Ingeniería (14)

| Carrera | Nivel | CES | También en |
|---|---|---|---|
| Minería | IPU | UMoa | Exactas y de la Tierra |
| Metalurgia | IPU | CUJAE | |
| Eléctrica | IPU | CUJAE | |
| Mecánica | IPU | CUJAE | |
| Ingeniería Química | IPU | CUJAE | Exactas y de la Tierra |
| Automática | IPU | CUJAE | Informática y Datos |
| Telecomunicaciones y Electrónica | IPU | CUJAE | Informática y Datos |
| Industrial | IPU | CUJAE | Economía y Gestión |
| Hidráulica | IPU | CUJAE | |
| Civil | IPU | CUJAE | Arquitectura y Diseño |
| Ingeniería Agrícola | IPU | UNAH | Ciencias de la Vida |
| Ingeniería en Transporte | IPU | UCRR | |
| Ingeniería en Inst. Nucleares y Energéticas | IPU | UH | Exactas y de la Tierra |
| Ingeniería Biomédica | IPU | CUJAE | Salud y Deporte |

Recibe además como secundaria: Geología, Geofísica, Arquitectura, Diseño Industrial y T.S. en Mantenimiento para el Turismo.

## 2. Informática y Datos (7)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Informática | IPU | CUJAE | | |
| Ciencias de la Computación | IPU | UH | Exactas y de la Tierra | |
| Ciencia de Datos | IPU | UH | Exactas y de la Tierra | |
| Ingeniería en Ciencias Informáticas | IPU | UCI | | |
| Bioinformática | IPU | UCI | Ciencias de la Vida | |
| Ingeniería en Ciberseguridad | IPU | UCI | | |
| T.S. en Redes y Seguridad Informática | Ciclo Corto | UCI | | Ing. en Ciberseguridad |

## 3. Ciencias Exactas y de la Tierra (9)

| Carrera | Nivel | CES | También en |
|---|---|---|---|
| Matemática | IPU | UH | |
| Física | IPU | UH | |
| Química | IPU | UH | |
| Geografía | IPU | UH | Sociales y Humanidades |
| Física Nuclear | IPU | UH | |
| Radioquímica Nuclear | IPU | UH | |
| Meteorología | IPU | UH | |
| Geología | IPU | UPRHS | Ingeniería |
| Geofísica | IPU | CUJAE | Ingeniería |

## 4. Ciencias de la Vida y Agropecuarias (8)

| Carrera | Nivel | CES | También en |
|---|---|---|---|
| Biología | IPU | UH | |
| Bioquímica | IPU | UH | |
| Microbiología | IPU | UH | |
| Ciencias Alimentarias | IPU | UH | Salud y Deporte |
| Ciencias Farmacéuticas | IPU | UH | Salud y Deporte |
| Agronomía | IPU | UNAH | |
| Forestal | IPU | UPRHS | |
| Veterinaria | IPU | UNAH | Salud y Deporte |

## 5. Salud y Deporte (31)

12 carreras de IPU y 19 de Ciclo Corto (18 de la UCMH y Entrenador Deportivo). Como el nivel filtra primero, el usuario ve como máximo 19 carreras a la vez. Para diferenciarlas y agrupar empates, el área se divide en **6 subfamilias**. Las subfamilias no son áreas: sirven para los rasgos de la segunda fase y para mostrar familias cuando hay empate.

| Subfamilia | IPU | Ciclo Corto | Total |
|---|---:|---:|---:|
| A. Cuidados clínicos | 3 | 4 | 7 |
| B. Laboratorio y diagnóstico | 1 | 3 | 4 |
| C. Rehabilitación y apoyo funcional | 3 | 4 | 7 |
| D. Salud pública, nutrición y farmacia | 3 | 5 | 8 |
| E. Tecnología médica | 1 | 2 | 3 |
| F. Deporte | 1 | 1 | 2 |
| **Total** | **12** | **19** | **31** |

### A. Cuidados clínicos (7)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Medicina | IPU | UCMH | | |
| Estomatología | IPU | UCMH | | |
| Lic. en Enfermería | IPU | UCMH | | |
| T.S. en Enfermería | Ciclo Corto | UCMH | | Lic. en Enfermería |
| T.S. en Anestesia | Ciclo Corto | UCMH | | Medicina |
| T.S. en Neurofisiología Clínica | Ciclo Corto | UCMH | | Medicina |
| T.S. en Servicios Estomatológicos | Ciclo Corto | UCMH | | Estomatología |

### B. Laboratorio y diagnóstico (4)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Lic. Bioanálisis Clínico | IPU | UCMH | | |
| T.S. en Análisis Clínico y Medicina Transfusional | Ciclo Corto | UCMH | | Lic. Bioanálisis Clínico |
| T.S. en Citohistopatología | Ciclo Corto | UCMH | | Lic. Bioanálisis Clínico |
| T.S. en Fisiología e Inmunoalergia | Ciclo Corto | UCMH | | Lic. Bioanálisis Clínico |

### C. Rehabilitación y apoyo funcional (7)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Lic. Rehabilitación en Salud | IPU | UCMH | | |
| Lic. Logofonoaudiología | IPU | UCMH | | |
| Lic. en Optometría y Óptica | IPU | UCMH | | |
| T.S. en Terapia Física y Ocupacional | Ciclo Corto | UCMH | | Lic. Rehabilitación en Salud |
| T.S. en Servicios Ortopédicos | Ciclo Corto | UCMH | | Lic. Rehabilitación en Salud |
| T.S. en Logofonoaudiología | Ciclo Corto | UCMH | | Lic. Logofonoaudiología |
| T.S. en Óptica y Optometría | Ciclo Corto | UCMH | | Lic. en Optometría y Óptica |

### D. Salud pública, nutrición y farmacia (8)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Lic. Sistemas de Información en Salud | IPU | UCMH | Informática y Datos | |
| Lic. en Nutrición | IPU | UCMH | Ciencias de la Vida | |
| Lic. Higiene y Epidemiología | IPU | UCMH | | |
| T.S. en Estadística en Salud | Ciclo Corto | UCMH | | Lic. Sistemas de Información en Salud |
| T.S. en Nutrición y Dietética | Ciclo Corto | UCMH | | Lic. en Nutrición |
| T.S. en Higiene y Epidemiología | Ciclo Corto | UCMH | | Lic. Higiene y Epidemiología |
| T.S. en Servicios Farmacéuticos | Ciclo Corto | UCMH | | Ciencias Farmacéuticas |
| T.S. en Trabajo Social en Salud | Ciclo Corto | UCMH | | Psicología |

### E. Tecnología médica (3)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Lic. Imagenología y Radiofísica Médica | IPU | UCMH | Exactas y de la Tierra | |
| T.S. en Radiofisióbica Médica | Ciclo Corto | UCMH | | Lic. Imagenología y Radiofísica Médica |
| T.S. en Electromedicina | Ciclo Corto | UCMH | | Ingeniería Biomédica |

> El nombre «Radiofisióbica» está tal como aparece en `Plan_de_Plazas.md`; conviene confirmar si debería ser «Radiofísica».

### F. Deporte (2)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Cultura Física | IPU | UCFD | Educación | |
| T.S. de Entrenador Deportivo | Ciclo Corto | UCFD | | Cultura Física |

Recibe además como secundarias: Ingeniería Biomédica, Ciencias Alimentarias, Ciencias Farmacéuticas, Veterinaria y Psicología.

## 6. Ciencias Sociales y Humanidades (13)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Historia | IPU | UH | | |
| Derecho | IPU | UH | | |
| Historia del Arte | IPU | UH | | |
| Ciencias de la Información | IPU | UH | Informática y Datos | |
| Psicología | IPU | UH | Salud y Deporte | |
| Letras | IPU | UH | | |
| Filosofía | IPU | UH | | |
| Lenguas Extranjeras | IPU | UH | | |
| Sociología | IPU | UH | | |
| Comunicación Social | IPU | UH | | |
| **Periodismo** (nueva) | IPU | por confirmar | | |
| **Relaciones Internacionales** (nueva) | IPU | por confirmar | Economía y Gestión | |
| T.S. Traducción e Interp. de Lenguaje de Señas | Ciclo Corto | UH | | Lenguas Extranjeras |

> Periodismo y Comunicación Social se parecen mucho. Hará falta un rasgo que las separe (por ejemplo, información y reportaje frente a estrategia y comunicación organizacional), o aceptar un empate dentro de la misma familia.

Recibe además como secundarias: Geografía, Turismo y Diseño de Comunicación Visual.

## 7. Economía y Gestión (7)

| Carrera | Nivel | CES | También en | Deriva de |
|---|---|---|---|---|
| Economía | IPU | UH | | |
| Contabilidad | IPU | UH | | |
| Turismo | IPU | UH | Sociales y Humanidades | |
| T.S. en Asistencia Turística | Ciclo Corto | UH | | Turismo |
| T.S. en Auditoría | Ciclo Corto | UH | | Contabilidad |
| T.S. en Logística | Ciclo Corto | CUJAE | | Ing. en Transporte / Industrial |
| T.S. en Mantenimiento para el Turismo | Ciclo Corto | CUJAE | Ingeniería | Turismo / Mecánica |

Recibe además como secundarias: Ingeniería Industrial y Relaciones Internacionales.

## 8. Arquitectura y Diseño (3)

| Carrera | Nivel | CES | También en |
|---|---|---|---|
| Arquitectura | IPU | CUJAE | Ingeniería |
| Diseño Industrial | IPU | UH | Ingeniería |
| Diseño de Comunicación Visual | IPU | UH | Sociales y Humanidades |

Recibe además como secundaria: Ingeniería Civil.

## 9. Educación (23)

Todas son de nivel IPU y se estudian en la UCPEJV. Se organizan en 4 subgrupos; el cuestionario del área es una sola pregunta de subgrupo. La columna «Deriva de» indica la disciplina de la que puede heredar el perfil.

### 9.1 Ciencias y tecnología (6)

| Carrera | Nivel | Deriva de |
|---|---|---|
| Lic. Educación Matemática | IPU | Matemática |
| Lic. Educación en Física | IPU | Física |
| Lic. Educación Química | IPU | Química |
| Lic. Educación Biología | IPU | Biología |
| Lic. Educación Geografía | IPU | Geografía |
| Lic. Educación Informática | IPU | Informática |

### 9.2 Humanidades y artes (5)

| Carrera | Nivel | Deriva de |
|---|---|---|
| Lic. Educación Español-Literatura | IPU | Letras |
| Lic. Educación Marxismo Len-Historia | IPU | Historia |
| Lic. Educación Lenguas Extranjeras | IPU | Lenguas Extranjeras |
| Lic. Educación Artística | IPU | Historia del Arte |
| Lic. Educación Economía | IPU | Economía |

### 9.3 Técnico-profesional (7)

| Carrera | Nivel | Deriva de |
|---|---|---|
| Lic. Educación Laboral | IPU | por definir |
| Lic. Educación Agropecuaria | IPU | Agronomía |
| Lic. Educación Mecanización | IPU | Ingeniería Agrícola |
| Lic. Educación Mecánica | IPU | Mecánica |
| Lic. Educación Construcción | IPU | Civil |
| Lic. Educación Eléctrica | IPU | Eléctrica |
| Lic. Educación Química Industrial | IPU | Ingeniería Química |

### 9.4 Infancia y necesidades educativas (5)

| Carrera | Nivel | Deriva de |
|---|---|---|
| Lic. Educación Primaria | IPU | por definir |
| Lic. Educación Preescolar | IPU | por definir |
| Lic. Educación Especial | IPU | por definir |
| Lic. Educación Logopedia | IPU | Logofonoaudiología |
| Lic. Educación Pedagogía-Psicología | IPU | Psicología |

---

## Notas de diseño

**Modelado en Prolog**

```prolog
nivel(enfermeria_lic, ipu).
nivel(enfermeria_ts,  ciclo_corto).
deriva_de(enfermeria_ts, enfermeria_lic).
pertenece(enfermeria_ts, salud).
```

Los dos niveles comparten rasgos por área, y el nivel solo filtra qué carreras compiten. Las carreras con el mismo nombre en ambos niveles necesitan átomos distintos.

**Flujo por nivel**

- **IPU:** cuestionario de áreas (o elección directa), luego el cuestionario del área. La fase 1 devuelve las 2 mejores áreas por la pertenencia múltiple.
- **Ciclo Corto:** solo 4 áreas tienen carreras y Salud reúne 19 de las 25. La primera fase se salta o se reduce a una o dos preguntas, y las áreas vacías se muestran como no disponibles.
- **Salud y Deporte** usa las subfamilias A-F para los rasgos de la segunda fase y para agrupar empates, de modo que el usuario no ve un orden falso entre carreras casi idénticas.

**Explicaciones y navegación entre niveles**

- **Nuevo motivo en «¿por qué no?»:** `otro_nivel(ipu)` u `otro_nivel(ciclo_corto)`. Si el usuario eligió Ciclo Corto y pregunta por Medicina, la respuesta es que esa carrera es de IPU, no que le falten rasgos.
- **El filtro no es un muro.** Al final se ofrece «ver también las carreras afines del otro nivel», que sale de `deriva_de`. Quien descarta la licenciatura puede querer ver el técnico equivalente, y al revés.
- **Perfiles heredados:** los de Ciclo Corto y los de Educación salen de `deriva_de`, así que se definen pocos perfiles núcleo a mano. Es un buen ejemplo de metaprogramación para la defensa.

**Pendientes**

- Confirmar el CES de Periodismo y Relaciones Internacionales.
- Confirmar el nombre «Radiofisióbica».
- Definir perfil propio para Educación Laboral, Primaria, Preescolar y Especial (sin disciplina de origen).
- Decidir si las carreras de Ciclo Corto heredan también el área secundaria de su carrera afín.
