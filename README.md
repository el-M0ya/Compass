# 1. Nombre y concepto del proyecto
# BRÚJULA

## Sistema declarativo de orientación vocacional

SISTEMA EXPERTO BASADO EN PROLOG

Descubre carreras compatibles con tus intereses, aptitudes y aspiraciones.

Una herramienta de orientación basada en conocimiento y razonamiento lógico.

No creo que utilizar Brújula le reste formalidad. Al contrario, puedes separar ambos conceptos:

- Nombre del producto: Brújula.
- Nombre académico: Sistema declarativo de orientación vocacional.

La dificultad no estará tanto en escribir código Prolog, sino en diseñar correctamente el conocimiento y las reglas que permitirán llegar a recomendaciones coherentes.

| Componente                | Complejidad |
| ------------------------- | ----------- |
| Base de conocimientos     | Media       |
| Cuestionario interactivo  | Baja-media  |
| Modelado de hechos        | Baja        |
| Reglas de inferencia      | Media-alta  |
| Sistema de puntuación     | Media       |
| Explicación de resultados | Media-alta  |
| Interfaz de usuario       | Baja-media  |

Los tres aspectos que más atención necesitan son:

1. Modelar las carreras: determinar qué intereses, aptitudes y expectativas están asociados a cada carrera.
2. Diseñar las reglas: conseguir que el sistema pueda evaluar compatibilidades y establecer un orden de recomendaciones.
3. Explicar las decisiones: poder mostrar qué respuestas del usuario y qué reglas han contribuido a cada recomendación.

El corazón del proyecto debe ser un sistema experto basado en reglas lógicas.


## Versión mínima viable de Brújula

# 10

Carreras universitarias

# 15–20

Preguntas del cuestionario

# 3

Dimensiones de evaluación

# 3

Recomendaciones principales

Dimensiones de evaluación

- Intereses: qué actividades y campos del conocimiento disfruta la persona.
- Aptitudes: qué habilidades considera que posee.
- Expectativas: qué busca en su futuro profesional.

Por ejemplo, podrías trabajar con estas 10 carreras:

1. Ciencia de la Computación.
2. Ingeniería Informática.
3. Matemática.
4. Física.
5. Ingeniería Industrial.
6. Medicina.
7. Psicología.
8. Derecho.
9. Arquitectura.
10. Diseño Gráfico.

La selección debe representar diferentes perfiles para que el sistema tenga suficientes alternativas.

Una decisión de diseño importante: no haría que cada respuesta determine directamente una carrera. Las respuestas deben describir características del usuario, y las reglas deben relacionarlas con las características de las carreras.

Así estarás implementando razonamiento declarativo de verdad.

# 4. Diseño del motor de inferencia

Esta es la parte más importante de tu proyecto.

Te propongo trabajar con tres elementos:

A. Base de conocimientos

Contiene los hechos que describen las carreras.

Por ejemplo, conceptualmente:

```
carrera(computacion, 'Ciencia de la Computacion').

interes_requerido(computacion, razonamiento_logico).
interes_requerido(computacion, tecnologia).

aptitud_requerida(computacion, abstraccion).
aptitud_requerida(computacion, resolucion_problemas).

expectativa_profesional(computacion, investigacion).
```

B. Perfil del usuario

Las respuestas se representan mediante hechos o términos estructurados. Recomiendo pasar un perfil como argumento a los predicados de inferencia, en lugar de depender de hechos globales que deban modificarse para cada usuario.

Por ejemplo:

```
respuesta(interes, razonamiento_logico, 5).
respuesta(interes, tecnologia, 4).
respuesta(aptitud, abstraccion, 5).
respuesta(expectativa, investigacion, 4).
```

Los números podrían representar una escala de 1 a 5.

C. Reglas de inferencia

Aquí es donde Prolog adquiere protagonismo.

Por ejemplo, una regla conceptual podría establecer:

```
compatible(Carrera, Usuario) :-
    tiene_interes(Usuario, Carrera),
    tiene_aptitud(Usuario, Carrera).
```

Esta regla establece una relación lógica entre el perfil de una persona y las características de una carrera.

La implementación real será más elaborada, porque necesitarás evaluar grados de compatibilidad, no solamente respuestas verdaderas o falsas.

## ¿Cómo calcular la compatibilidad?

Te recomiendo implementar un sistema de puntuación ponderada:

| Dimensión    | Peso propuesto |
| ------------ | -------------- |
| Intereses    | 40 %           |
| Aptitudes    | 35 %           |
| Expectativas | 25 %           |
| Total        | 100 %          |

Estos porcentajes son una decisión inicial de diseño, no valores científicamente validados. Podrás ajustarlos.

Así cada carrera obtiene una puntuación de compatibilidad entre 0 y 100.

Después, el sistema:

1. Evalúa todas las carreras.
2. Calcula su compatibilidad.
3. Ordena los resultados.
4. Selecciona las tres alternativas principales.
5. Genera una explicación de cada recomendación.

## ¿Cómo explicará sus decisiones?

Esta funcionalidad puede ser el elemento diferenciador de Brújula.

Imagina que el sistema recomienda:

Ciencia de la Computación

92 % compatible

¿Por qué te recomendamos esta carrera?

- Presentas un interés elevado por la resolución de problemas.
- Tus respuestas indican afinidad con el razonamiento lógico.
- Tus aptitudes declaradas son compatibles con la abstracción matemática.
- Tu expectativa de trabajar en investigación coincide con una de las orientaciones profesionales de esta carrera.

  La recomendación se construyó a partir de las coincidencias detectadas entre tu perfil y la base de conocimientos.

Para lograrlo, no basta con calcular una puntuación. Debes diseñar predicados que identifiquen explícitamente las coincidencias y generen las razones correspondientes.

Una buena interfaz lógica sería:

```
compatibilidad(+Carrera, +Perfil, -Puntuacion, -Razones).
```

Este predicado recibe una carrera y un perfil, y devuelve la puntuación y las razones que la justifican.

De esa forma, las explicaciones no serán textos inventados después de obtener el resultado: estarán vinculadas a las reglas y evidencias que produjeron la recomendación.

# 5. Plan de desarrollo de 10 días

Te propongo trabajar por etapas. Cada día debe terminar con un entregable funcional o documental. Esto es importante para evitar llegar al último día con todo el proyecto sin integrar.

# Día 1 — Análisis y planificación

Diseño

Objetivo: definir exactamente qué hará el sistema.

Tareas:

- Definir el objetivo general y los objetivos específicos.
- Delimitar las funcionalidades.
- Seleccionar las 10 carreras.
- Determinar qué información necesita conocer el sistema sobre el usuario.
- Definir las entradas y salidas esperadas.

Entregable: documento de requisitos y alcance del proyecto.

# Día 2 — Modelado del conocimiento

Diseño lógico

Objetivo: determinar cómo se representará el conocimiento en Prolog.

Tareas:

- Identificar los intereses, aptitudes y expectativas que utilizará el sistema.
- Crear un vocabulario común de características.
- Relacionar cada carrera con sus características.
- Definir cómo se interpretarán las respuestas del usuario.
- Diseñar los hechos que compondrán la base de conocimientos.

Entregable: modelo de conocimiento y diccionario de características.

# Día 3 — Diseño del cuestionario

Diseño funcional

Objetivo: construir el mecanismo de recopilación de información.

Tareas:

- Diseñar entre 15 y 20 preguntas.
- Distribuirlas entre las tres dimensiones.
- Definir respuestas mediante escalas de 1 a 5 y algunas opciones categóricas.
- Asociar cada respuesta con una o varias características.
- Establecer validaciones para respuestas inválidas.

Entregable: cuestionario completo y correspondencia entre preguntas y características.

# Día 4 — Implementación de la base de conocimientos

Programación Prolog

Objetivo: representar las carreras y sus características mediante hechos.

Tareas:

- Implementar los hechos de las carreras.
- Implementar las relaciones entre carreras, intereses, aptitudes y expectativas.
- Definir pesos y niveles de importancia.
- Consultar la base de conocimientos directamente desde SWI-Prolog.
- Verificar que no existan inconsistencias.

Entregable: primera versión funcional de la base de conocimientos.

# Día 5 — Reglas de inferencia

Programación Prolog

Uno de los días más importantes

Objetivo: implementar el razonamiento del sistema.

Tareas:

- Implementar predicados para comprobar coincidencias.
- Crear reglas para evaluar la compatibilidad.
- Calcular puntuaciones ponderadas.
- Establecer condiciones para clasificar las recomendaciones.
- Probar las reglas con perfiles elaborados manualmente.

Entregable: motor de inferencia capaz de evaluar perfiles.

# Día 6 — Ranking y explicabilidad

Programación Prolog

Objetivo: hacer que el sistema pueda justificar sus resultados.

Tareas:

- Ordenar las carreras según su compatibilidad.
- Obtener las tres recomendaciones principales.
- Generar las razones de cada recomendación.
- Identificar coincidencias y posibles incompatibilidades.
- Resolver empates y perfiles con resultados muy similares.

Entregable: sistema de recomendaciones con justificaciones.

# Día 7 — Cuestionario interactivo e integración

Integración

Objetivo: conectar el motor de inferencia con el usuario.

Tareas:

- Implementar la interacción por consola.
- Mostrar las preguntas.
- Recoger y validar respuestas.
- Construir el perfil del usuario.
- Enviar ese perfil al motor de inferencia.
- Mostrar las recomendaciones y sus explicaciones.

Entregable: primera versión ejecutable de principio a fin.

# Día 8 — Pruebas y depuración

Validación

Objetivo: comprobar la fiabilidad lógica y funcional del sistema.

Tareas:

- Probar perfiles con intereses muy diferentes.
- Probar perfiles equilibrados.
- Probar respuestas incompletas e inválidas.
- Verificar que las puntuaciones sean coherentes.
- Comprobar que las explicaciones correspondan a las reglas aplicadas.
- Corregir errores.

Entregable: conjunto de pruebas y versión corregida.

# Día 9 — Documentación y presentación

Documentación

Objetivo: preparar la explicación académica del proyecto.

Tareas:

- Documentar la arquitectura.
- Explicar los hechos, reglas y predicados.
- Describir el mecanismo de inferencia.
- Explicar cómo se calcula la compatibilidad.
- Documentar las pruebas y limitaciones.
- Preparar ejemplos de ejecución y demostración.

Entregable: documentación técnica y presentación preliminar.

# Día 10 — Integración y entrega final

Entrega

Objetivo: tener una versión estable y defendible.

Tareas:

- Revisar todos los archivos.
- Ejecutar el sistema desde cero.
- Comprobar las dependencias y consultas.
- Realizar una demostración completa.
- Corregir errores finales.
- Preparar la defensa y distribuir las responsabilidades, si trabajan en equipo.

Entregable: Brújula terminado, probado y documentado.

# 6. Estructura de archivos del proyecto

Mi recomendación es que organices el código por responsabilidades. No mezcles la interacción con el usuario, los hechos y las reglas de inferencia en un mismo archivo.

Una estructura razonable sería:

```
Brujula/
│
├── src/
│   │
│   ├── main.pl
│   │
│   ├── questionnaire/
│   │   ├── questions.pl
│   │   └── validation.pl
│   │
│   ├── knowledge/
│   │   ├── careers.pl
│   │   └── traits.pl
│   │
│   ├── inference/
│   │   ├── matching.pl
│   │   ├── scoring.pl
│   │   └── ranking.pl
│   │
│   └── explanation/
│       └── explanations.pl
│
├── tests/
│   ├── test_questionnaire.pl
│   ├── test_inference.pl
│   └── test_explanations.pl
│
├── docs/
│   ├── requirements.md
│   ├── knowledge_model.md
│   ├── architecture.md
│   └── test_cases.md
│
├── README.md
└── run.pl
```

## ¿Qué responsabilidad tiene cada archivo?

| Archivo           | Responsabilidad                             |
| ----------------- | ------------------------------------------- |
| `main.pl`         | Coordina la ejecución del sistema.          |
| `questions.pl`    | Contiene las preguntas y opciones.          |
| `validation.pl`   | Comprueba las respuestas.                   |
| `careers.pl`      | Define las carreras y sus características.  |
| `traits.pl`       | Define intereses, aptitudes y expectativas. |
| `matching.pl`     | Determina las coincidencias.                |
| `scoring.pl`      | Calcula la compatibilidad.                  |
| `ranking.pl`      | Ordena las carreras.                        |
| `explanations.pl` | Genera las justificaciones.                 |
| `tests/`          | Contiene pruebas automatizadas.             |

No es obligatorio mantener tantos archivos. Si todavía no tienes mucha experiencia con módulos de Prolog, puedes agrupar algunos durante el desarrollo y separarlos cuando tengas clara su responsabilidad.

Tecnología recomendada: utilizaría SWI-Prolog como entorno de desarrollo. Para una primera versión, una interfaz por consola es suficiente. No desarrollaría una aplicación web ni añadiría una base de datos externa salvo que la asignatura lo exija expresamente. El protagonismo debe estar en Prolog.

# 7. ¿Qué conceptos de programación declarativa debes demostrar?

Esta parte es especialmente importante para la evaluación académica. Tu profesor debe poder identificar dónde está la programación declarativa en el proyecto.

| Concepto          | Aplicación en Brújula                                                        |
| ----------------- | ---------------------------------------------------------------------------- |
| Hechos            | Características de las carreras y conocimientos almacenados.                 |
| Reglas            | Relaciones lógicas para determinar compatibilidad.                           |
| Consultas         | Búsqueda de carreras que satisfacen determinados criterios.                  |
| Unificación       | Asociación de perfiles con las condiciones de las reglas.                    |
| Backtracking      | Exploración de distintas carreras y alternativas.                            |
| Recursividad      | Cálculos y procesamiento de conjuntos de características cuando corresponda. |
| Predicados        | Operaciones de evaluación, puntuación y explicación.                         |
| Inferencia lógica | Obtención de recomendaciones a partir de hechos y reglas.                    |

No necesitas forzar la utilización de todos estos conceptos. Deben aparecer naturalmente donde tengan sentido.

# 8. Qué dejaría fuera para cumplir los 10 días

Hay algunas funcionalidades interesantes que pueden hacer que el proyecto se descontrole:

- Crear cuentas y autenticación de usuarios.
- Guardar historiales y perfiles en una base de datos.
- Integrar modelos de inteligencia artificial.
- Construir una aplicación web completa.
- Analizar respuestas escritas en lenguaje natural.
- Incorporar cientos de carreras universitarias.

Las dejaría fuera de la primera versión.

También documentaría una limitación importante: Brújula es una herramienta de orientación académica basada en un modelo de conocimiento diseñado por sus desarrolladores, no una prueba psicométrica validada ni un mecanismo capaz de determinar definitivamente qué carrera debe estudiar una persona.

# 9. Mi recomendación final

Hay una decisión que tomaría desde el principio: que el proyecto esté organizado alrededor del motor de inferencia, y no alrededor del cuestionario.

El cuestionario es simplemente la entrada de datos. La verdadera aportación del proyecto es poder transformar esos datos en conocimiento, aplicar reglas y generar conclusiones justificadas.

La arquitectura debería seguir este flujo:

1\. Cuestionario interactivo

Recopilación de intereses, aptitudes y expectativas

2\. Construcción del perfil

Representación lógica de las respuestas

Núcleo del proyecto

3\. Motor de inferencia Prolog

Base de conocimientos + hechos + reglas lógicas

Evaluación de compatibilidad

Puntuación y relaciones inferidas

Explicación de decisiones

Reglas aplicadas y evidencias encontradas

4\. Recomendaciones

Ranking de carreras y justificación de cada resultado

Mi valoración es que Brújula tiene un alcance adecuado para 10 días y puede convertirse en un proyecto bastante sólido si haces bien el modelado del conocimiento y las reglas.

El siguiente paso que te recomiendo es diseñar formalmente la base de conocimientos y el cuestionario antes de empezar a programar. Esas dos decisiones determinarán prácticamente todo el comportamiento posterior del sistema.

También puedo llevar contigo el seguimiento de los 10 días, revisando cada jornada qué quedó terminado y qué debes ajustar para no retrasarte.

🧭Seguimiento diario de Brújula durante 10 díasToca para configurar