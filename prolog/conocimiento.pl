% =============================================================================
% conocimiento.pl — Base de conocimiento de Brújula  (tarea 1.2)
% =============================================================================
% Aquí vive TODO lo que el sistema "sabe" sobre cómo es cada carrera:
%   1. Operadores propios (`combina`, `con`).
%   2. Perfiles núcleo: cada carrera = un ESTILO + un ÁREA de interés.
%   3. Estilos: pares de rasgos de aptitud.
%   4. Vetos: rasgos cuyo rechazo descarta una carrera.
%   5. Expectativas que ofrece cada carrera.
%   6. Vocabulario de rasgos: rasgo(Id, Tipo, Pregunta).
%
% La herencia por deriva_de (perfil/3, veto_de/2, ofrece_de/2) está en la
% sección 7, al final. inferencia, ranking y explicación consultan SIEMPRE
% esos tres predicados y no `combina`, `veto` y `ofrece` directos.
%
% Dependencia: carreras.pl (los átomos de carrera son los de ese catálogo).
%
% IMPORTANTE — estado de los perfiles:
%   Todos los perfiles son PROVISIONALES (falta contrastarlos con los planes de
%   estudio, problem.md §8). Cada uno se justifica en docs/perfiles.md (tarea 1.3).
%   Solo se incluyen los perfiles que tienen FUENTE en los documentos del
%   proyecto (la propuesta Brújula.md). Los demás perfiles núcleo están
%   PENDIENTES: no se inventan (Agents.md §3).
% =============================================================================

:- encoding(utf8).

% -----------------------------------------------------------------------------
% 1. OPERADORES
% -----------------------------------------------------------------------------
% `combina` (700, xfx) une una carrera con "estilo con área".
% `con`     (650, xfx) une un estilo con un área.
% Como 650 < 700, la frase
%       computacion combina analitico con tecnologia.
% se lee como  combina(computacion, con(analitico, tecnologia)).
% Quien lea estas reglas en otro archivo debe haber cargado antes estos `op/3`
% (en la tarea 5.2 se exportarán desde el módulo, design.md §10).
:- op(700, xfx, combina).
:- op(650, xfx, con).


% -----------------------------------------------------------------------------
% 2. PERFILES NÚCLEO:  Carrera combina Estilo con AreaDeInteres
% -----------------------------------------------------------------------------
%! combina(?Carrera, ?EstiloCon) is nondet.
%  Perfil propio de una carrera: su estilo (aptitudes) y su área de interés.
%  Fuente: Brújula.md, sección «Conocimiento e inferencia». PROVISIONAL.

computacion                 combina analitico      con tecnologia.
matematica                  combina analitico      con teoria_matematica.
industrial                  combina sistemico      con gestion.
medicina                    combina asistencial    con salud.
psicologia                  combina asistencial    con conducta.
derecho                     combina argumentativo  con sociedad.
arquitectura                combina creativo       con espacios.
% Brújula.md lo llama `diseno` (área comunicacion_visual); en el catálogo el
% átomo es diseno_comunicacion_visual porque `diseno` sería ambiguo con
% diseno_industrial.
diseno_comunicacion_visual  combina creativo       con comunicacion_visual.


% -----------------------------------------------------------------------------
% 3. ESTILOS
% -----------------------------------------------------------------------------
%! estilo_de(?Estilo, ?Rasgos) is nondet.
%  Un estilo se define por EXACTAMENTE dos rasgos de aptitud (lista de 2).
%  inferencia.pl lo consulta con el patrón [A, B].

estilo_de(analitico,     [logica, abstraccion]).
estilo_de(sistemico,     [organizacion, resolucion_problemas]).
estilo_de(asistencial,   [empatia, trato_personas]).
estilo_de(argumentativo, [expresion, lectura_critica]).
estilo_de(creativo,      [creatividad, sentido_visual]).


% -----------------------------------------------------------------------------
% 4. VETOS
% -----------------------------------------------------------------------------
%! veto(?Carrera, ?Rasgo) is nondet.
%  Si el usuario RECHAZA (valor =< 2) este rasgo, la carrera se descarta.
%  Si el rasgo no se respondió, NO se descarta (RF-15).
%  Los rasgos de veto son de tipo `rechazo`: se preguntan de modo que un valor
%  bajo signifique rechazo (p. ej. «¿Te gustaría programar?»: 1 = nada).

veto(computacion, programar).
veto(medicina,    entornos_clinicos).
veto(derecho,     lectura_extensa).


% -----------------------------------------------------------------------------
% 5. EXPECTATIVAS QUE OFRECE CADA CARRERA
% -----------------------------------------------------------------------------
%! ofrece(?Carrera, ?Expectativa) is nondet.
%  Expectativas posibles (RF-03): investigar, crear, ayudar,
%  mejorar_organizaciones. Solo desempatan el ranking (RF-17).

ofrece(computacion,                investigar).
ofrece(computacion,                crear).
ofrece(matematica,                 investigar).
ofrece(industrial,                 mejorar_organizaciones).
ofrece(medicina,                   ayudar).
ofrece(medicina,                   investigar).
ofrece(psicologia,                 ayudar).
ofrece(derecho,                    ayudar).
ofrece(arquitectura,               crear).
ofrece(diseno_comunicacion_visual, crear).


% -----------------------------------------------------------------------------
% 6. VOCABULARIO DE RASGOS
% -----------------------------------------------------------------------------
%! rasgo(?Id, ?Tipo, ?Pregunta) is nondet.
%  Lista cerrada de rasgos. Tipo es aptitud | interes | rechazo.
%  La validación (validacion.pl) y preguntas.json salen de esta misma lista;
%  todo rasgo recibido de fuera se comprueba contra ella (RNF-09).
%  Todas las preguntas se responden en escala 1–5 (1 = nada, 5 = mucho) o
%  «no sé». El texto es un borrador que se pule en la tarea 4.2.

% --- aptitud: los rasgos de los estilos (los usa estilo_de/2) ---
rasgo(logica,               aptitud, "¿Qué tan bien resuelves problemas que exigen razonar paso a paso?").
rasgo(abstraccion,          aptitud, "¿Qué tan cómodo te sientes trabajando con ideas abstractas, sin ejemplos concretos?").
rasgo(organizacion,         aptitud, "¿Qué tan bien organizas tu tiempo, tus tareas y a otras personas?").
rasgo(resolucion_problemas, aptitud, "¿Qué tan bien encuentras soluciones prácticas cuando algo no funciona?").
rasgo(empatia,              aptitud, "¿Qué tan fácil te resulta entender cómo se sienten otras personas?").
rasgo(trato_personas,       aptitud, "¿Qué tan a gusto te sientes tratando con personas durante todo el día?").
rasgo(expresion,            aptitud, "¿Qué tan bien te expresas, hablando o escribiendo, para explicar o convencer?").
rasgo(lectura_critica,      aptitud, "¿Qué tan bien analizas un texto para descubrir sus argumentos y sus fallas?").
rasgo(creatividad,          aptitud, "¿Qué tan seguido se te ocurren ideas originales?").
rasgo(sentido_visual,       aptitud, "¿Qué tan bien percibes el equilibrio, el color y la forma de lo que ves?").

% --- interes: las áreas de interés (el tercer término de `combina ... con`) ---
rasgo(tecnologia,           interes, "¿Cuánto te interesan las computadoras, las aplicaciones y la tecnología?").
rasgo(teoria_matematica,    interes, "¿Cuánto te interesa la matemática por sí misma, más allá de sus usos?").
rasgo(gestion,              interes, "¿Cuánto te interesa cómo funcionan y se mejoran las empresas y los procesos?").
rasgo(salud,                interes, "¿Cuánto te interesan la salud y el funcionamiento del cuerpo humano?").
rasgo(conducta,             interes, "¿Cuánto te interesa entender por qué las personas piensan y actúan como lo hacen?").
rasgo(sociedad,             interes, "¿Cuánto te interesan la sociedad, las leyes y la forma en que se organiza la convivencia?").
rasgo(espacios,             interes, "¿Cuánto te interesa diseñar y construir espacios, edificios y ciudades?").
rasgo(comunicacion_visual,  interes, "¿Cuánto te interesa comunicar ideas con imágenes, color y diseño gráfico?").

% --- rechazo: los rasgos de veto (1 = lo rechazo, 5 = me gusta) ---
rasgo(programar,            rechazo, "¿Te gustaría pasar buena parte del tiempo programando?").
rasgo(entornos_clinicos,    rechazo, "¿Te sentirías bien trabajando a diario en hospitales y consultorios?").
rasgo(lectura_extensa,      rechazo, "¿Te gusta leer textos largos y densos?").

% -----------------------------------------------------------------------------
% 7. HERENCIA POR deriva_de  (tarea 1.4)
% -----------------------------------------------------------------------------
% Una carrera con perfil propio lo usa tal cual. Una carrera SIN perfil propio
% hereda el de su carrera de origen (deriva_de/2, de carreras.pl). Requiere
% haber cargado carreras.pl además de este archivo.
%
% ORDEN DE LAS METAS: deriva_de(C, Base) va ANTES de la negación. Así C ya está
% instanciada cuando se ejecuta `\+` (Agents.md §5). Con el orden de design.md
% §2.2, `\+ (C combina _ con _)` fallaría siempre que C llegara sin instanciar,
% y los perfiles heredados nunca aparecerían al enumerar carreras.

%! perfil(?Carrera, ?Estilo, ?Area) is nondet.
%  Perfil efectivo: propio, o heredado por deriva_de (recursivo).
perfil(C, E, A) :-
    C combina E con A.
perfil(C, E, A) :-
    deriva_de(C, Base),
    \+ (C combina _ con _),          % C instanciada por deriva_de/2
    perfil(Base, E, A).

%! veto_de(?Carrera, ?Rasgo) is nondet.
%  Vetos efectivos: propios, o los de la carrera de origen si no tiene propios.
veto_de(C, R) :-
    veto(C, R).
veto_de(C, R) :-
    deriva_de(C, Base),
    \+ tiene_vetos_propios(C),       % C instanciada por deriva_de/2
    veto_de(Base, R).

%! ofrece_de(?Carrera, ?Expectativa) is nondet.
%  Expectativas efectivas: propias, o las de la carrera de origen si no tiene propias.
ofrece_de(C, X) :-
    ofrece(C, X).
ofrece_de(C, X) :-
    deriva_de(C, Base),
    \+ tiene_ofrece_propio(C),       % C instanciada por deriva_de/2
    ofrece_de(Base, X).

% Auxiliares (no exportados). Cortes VERDES: solo evitan soluciones repetidas
% de "existe al menos uno"; no cambian el resultado.
tiene_vetos_propios(C) :- veto(C, _), !.
tiene_ofrece_propio(C) :- ofrece(C, _), !.