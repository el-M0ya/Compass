# Brújula — Justificación de los perfiles núcleo

> Tarea 1.3 · Cumple RNF-03 (trazabilidad): cada perfil núcleo tiene una justificación escrita.
> Código que se justifica aquí: `prolog/conocimiento.pl`.

## 1. Estado

**Todos los perfiles de este documento son PROVISIONALES.** Ninguno se ha contrastado todavía con el plan de estudios de su carrera (`problem.md` §8). Un perfil provisional puede cambiar; si cambia, se actualiza aquí y en `conocimiento.pl` a la vez.

**Cobertura actual: 8 perfiles núcleo.** Son los únicos que tienen fuente en los documentos del proyecto. Los demás perfiles núcleo están **pendientes** a la espera de una decisión del autor: no se redactan sin fuente (`Agents.md` §3). Cuando se aprueben, se añade una ficha por cada uno con la plantilla de la sección 6.

## 2. Cómo leer un perfil

Un perfil dice que una carrera **combina** un *estilo* con un *área de interés*:

```prolog
computacion combina analitico con tecnologia.
```

Con los umbrales de diseño (fuerte: valor ≥ 4; rechazo: valor ≤ 2):

| Afinidad | Condición |
| --- | --- |
| Alta | El área de interés es fuerte **y** los dos rasgos del estilo son fuertes |
| Media | El área de interés es fuerte **y** solo uno de los dos rasgos del estilo es fuerte |
| Descartada | El usuario rechaza (≤ 2) un rasgo de veto de la carrera |

Un rasgo sin responder no es fortaleza ni rechazo, y no descarta la carrera aunque sea de veto (RF-15).

### Estilos usados

| Estilo | Rasgos de aptitud |
| --- | --- |
| `analitico` | `logica`, `abstraccion` |
| `sistemico` | `organizacion`, `resolucion_problemas` |
| `asistencial` | `empatia`, `trato_personas` |
| `argumentativo` | `expresion`, `lectura_critica` |
| `creativo` | `creatividad`, `sentido_visual` |

## 3. Resumen

| Carrera (átomo) | Estilo | Área de interés | Veto | Ofrece | Fuente | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| `computacion` | `analitico` | `tecnologia` | `programar` | investigar, crear | `Brújula.md` | provisional |
| `matematica` | `analitico` | `teoria_matematica` | — | investigar | `Brújula.md` | provisional |
| `industrial` | `sistemico` | `gestion` | — | mejorar_organizaciones | `Brújula.md` | provisional |
| `medicina` | `asistencial` | `salud` | `entornos_clinicos` | ayudar, investigar | `Brújula.md` | provisional |
| `psicologia` | `asistencial` | `conducta` | — | ayudar | `Brújula.md` | provisional |
| `derecho` | `argumentativo` | `sociedad` | `lectura_extensa` | ayudar | `Brújula.md` | provisional |
| `arquitectura` | `creativo` | `espacios` | — | crear | `Brújula.md` | provisional |
| `diseno_comunicacion_visual` | `creativo` | `comunicacion_visual` | — | crear | `Brújula.md` | provisional |

## 4. Fichas

Cada ficha indica la **fuente** del perfil, su **lectura** (qué exige el perfil, que sale directamente de los datos de `conocimiento.pl`, sin añadir nada) y lo que queda **por contrastar**. Todas las fichas tienen el mismo estado: **provisional**.

### 4.1 `computacion` — Ciencias de la Computación

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia» (ejemplo de `conocimiento.pl`). Catálogo: `Division_por_Areas.md` (área Informática y Datos; secundaria Exactas y de la Tierra).
- **Lectura:** afinidad alta con `tecnologia`, `logica` y `abstraccion` fuertes; media con `tecnologia` y solo uno de los dos. Se descarta si el usuario rechaza `programar`.
- **Ofrece:** `investigar`, `crear`.
- **Por contrastar:** con el plan de estudios de Ciencias de la Computación (UH). Comparte estilo con `matematica` y solo se distingue por el área de interés.
- **Hereda este perfil:** ninguna carrera por ahora.
- **Estado:** provisional.

### 4.2 `matematica` — Matemática

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia».
- **Lectura:** afinidad alta con `teoria_matematica`, `logica` y `abstraccion` fuertes; media con el área y solo uno de los dos rasgos. No tiene vetos.
- **Ofrece:** `investigar`.
- **Por contrastar:** con el plan de estudios de Matemática (UH).
- **Hereda este perfil:** `educ_matematica`.
- **Estado:** provisional.

### 4.3 `industrial` — Ingeniería Industrial

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia». Catálogo: `Division_por_Areas.md` (área Ingeniería; secundaria Economía y Gestión).
- **Lectura:** afinidad alta con `gestion`, `organizacion` y `resolucion_problemas` fuertes; media con el área y solo uno de los dos rasgos. No tiene vetos.
- **Ofrece:** `mejorar_organizaciones`.
- **Por contrastar:** con el plan de estudios de Ingeniería Industrial (CUJAE). `Division_por_Areas.md` la menciona como posible origen de `logistica_ts` (decisión abierta P7).
- **Hereda este perfil:** ninguna carrera por ahora.
- **Estado:** provisional.

### 4.4 `medicina` — Medicina

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia». Caso de aceptación CA-04 (veto por `entornos_clinicos`).
- **Lectura:** afinidad alta con `salud`, `empatia` y `trato_personas` fuertes; media con `salud` y solo uno de los dos. Se descarta si el usuario rechaza `entornos_clinicos`.
- **Ofrece:** `ayudar`, `investigar`.
- **Por contrastar:** con el plan de estudios de Medicina (UCMH).
- **Hereda este perfil:** `anestesia_ts`, `neurofisiologia_ts`.
- **Estado:** provisional.

### 4.5 `psicologia` — Psicología

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia». Catálogo: `Division_por_Areas.md` (área Sociales y Humanidades; secundaria Salud y Deporte).
- **Lectura:** afinidad alta con `conducta`, `empatia` y `trato_personas` fuertes; media con el área y solo uno de los dos rasgos. No tiene vetos.
- **Ofrece:** `ayudar`.
- **Por contrastar:** con el plan de estudios de Psicología (UH). Comparte estilo con `medicina`.
- **Hereda este perfil:** `trabajo_social_salud_ts`, `educ_pedagogia_psicologia`.
- **Estado:** provisional.

### 4.6 `derecho` — Derecho

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia».
- **Lectura:** afinidad alta con `sociedad`, `expresion` y `lectura_critica` fuertes; media con el área y solo uno de los dos rasgos. Se descarta si el usuario rechaza `lectura_extensa`.
- **Ofrece:** `ayudar`.
- **Por contrastar:** con el plan de estudios de Derecho (UH).
- **Hereda este perfil:** ninguna carrera por ahora.
- **Estado:** provisional.

### 4.7 `arquitectura` — Arquitectura

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia». Catálogo: `Division_por_Areas.md` (área Arquitectura y Diseño; secundaria Ingeniería).
- **Lectura:** afinidad alta con `espacios`, `creatividad` y `sentido_visual` fuertes; media con el área y solo uno de los dos rasgos. No tiene vetos.
- **Ofrece:** `crear`.
- **Por contrastar:** con el plan de estudios de Arquitectura (CUJAE).
- **Hereda este perfil:** ninguna carrera por ahora.
- **Estado:** provisional.

### 4.8 `diseno_comunicacion_visual` — Diseño de Comunicación Visual

- **Fuente:** `Brújula.md`, sección «Conocimiento e inferencia», donde aparece con el nombre `diseno`. Catálogo: `Division_por_Areas.md` (área Arquitectura y Diseño; secundaria Sociales y Humanidades).
- **Lectura:** afinidad alta con `comunicacion_visual`, `creatividad` y `sentido_visual` fuertes; media con el área y solo uno de los dos rasgos. No tiene vetos.
- **Ofrece:** `crear`.
- **Nota de nombre:** la propuesta usa `diseno` con el área `comunicacion_visual`. En el catálogo ese átomo sería ambiguo con `diseno_industrial`, así que se enlazó con `diseno_comunicacion_visual` por coincidir con el área de interés. **Decisión por confirmar con el autor.**
- **Por contrastar:** con el plan de estudios de Diseño de Comunicación Visual (UH).
- **Hereda este perfil:** ninguna carrera por ahora.
- **Estado:** provisional.

## 5. Pendientes

| Pendiente | Detalle |
| --- | --- |
| Perfiles núcleo sin redactar | Hay unas 70 carreras de IPU sin perfil propio. Faltan la lista de carreras núcleo y la fuente de sus perfiles; decide el autor |
| Educación sin disciplina de origen (P3) | `educ_laboral`, `educ_primaria`, `educ_preescolar`, `educ_especial` no heredan ni tienen perfil |
| Periodismo y Comunicación Social (P5) | Sin rasgo que las separe; se acepta el empate dentro de la familia |
| Contraste con planes de estudio | Ninguno de los 8 perfiles está contrastado |
| Nombre de `diseno_comunicacion_visual` | Confirmar el enlace con el `diseno` de la propuesta |

## 6. Plantilla para nuevos perfiles

```markdown
### X.Y `atomo` — Nombre oficial

- **Fuente:** documento y sección de donde sale el perfil.
- **Lectura:** qué exige el perfil (área, estilo, veto), sin añadir datos nuevos.
- **Ofrece:** expectativas.
- **Por contrastar:** con qué plan de estudios hay que revisarlo.
- **Hereda este perfil:** carreras que lo toman por `deriva_de`.
- **Estado:** provisional.
```

## 7. Limitaciones

- Las aptitudes son **autopercibidas**.
- Los umbrales (≥ 4 fortaleza, ≤ 2 rechazo) son decisiones de diseño, no resultados empíricos.
- Brújula orienta; no es una prueba psicométrica ni decide qué debe estudiar nadie.
