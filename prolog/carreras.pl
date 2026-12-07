% =============================================================================
% carreras.pl — Catálogo de carreras de Brújula
% =============================================================================
% Este modulo no depende de ningún otro.
%
% Fuentes (las únicas permitidas, ver Agents.md):
%   - Plan_de_Plazas.md      nombre de la carrera y CES        (113 carreras)
%   - Division_por_Areas.md  área, área secundaria, subfamilia,
%                            deriva_de, y las 2 carreras nuevas  (115 carreras)
%   - Brújula.md             nombres de átomo ya usados (medicina, derecho...)
%
% Totales esperados (criterio «Hecho cuando» de la tarea 1.1):
%   carrera/1 -> 115 soluciones;  90 con nivel `ipu`  y  25 con `ciclo_corto`.
%
% Convenciones de nombres (Agents.md §5):
%   - Átomos en snake_case, sin tildes ni eñ.
%   - Sufijo `_lic` (IPU) / `_ts` (Ciclo Corto) cuando dos carreras comparten
%     nombre en ambos niveles. TODAS las de Ciclo Corto llevan `_ts`.
%   - Las de Educación llevan el prefijo `educ_` para no chocar con la
%     disciplina de origen (p. ej. `educ_quimica` frente a `quimica`).
%
% Vocabulario cerrado de este archivo:
%   nivel_estudio : ipu | ciclo_corto
%   ces           : uh | cujae | uci | ucmh | ucpejv | unah | uprhs | umoa
%                   | ucfd | ucrr | por_confirmar
%   area          : ingenieria | informatica_datos | exactas_tierra
%                   | vida_agropecuarias | salud_deporte
%                   | sociales_humanidades | economia_gestion
%                   | arquitectura_diseno | educacion
%   subfamilia    : (solo Salud y Deporte) cuidados_clinicos
%                   | laboratorio_diagnostico | rehabilitacion_apoyo
%                   | salud_publica_nutricion | tecnologia_medica | deporte
% =============================================================================

:- encoding(utf8).

% Los hechos de cada predicado se escriben agrupados POR CARRERA (para poder
% auditar una carrera de un vistazo), así que las cláusulas de un mismo
% predicado quedan separadas en el archivo. Sin esta directiva, SWI-Prolog
% avisaría «Clauses of ... are not together» al cargar.
:- discontiguous carrera/1,
                 nivel_estudio/2,
                 ces/2,
                 area/2,
                 area_secundaria/2,
                 subfamilia/2,
                 deriva_de/2,
                 subgrupo_educacion/2.

%! carrera(?Id) is nondet.
%  Catálogo maestro: una solución por cada una de las 115 carreras.

%! nivel_estudio(?Carrera, ?Nivel) is nondet.
%  Nivel de estudio (`ipu` o `ciclo_corto`). No confundir con nivel/3 (afinidad).

%! ces(?Carrera, ?Centro) is nondet.
%  Centro de educación superior donde se estudia (`por_confirmar` si falta, P1).

%! area(?Carrera, ?Area) is nondet.
%  Área principal. Toda carrera tiene exactamente una.

%! area_secundaria(?Carrera, ?Area) is nondet.
%  Segunda pertenencia de área (30 carreras). Solo si existe.

%! subfamilia(?Carrera, ?Subfamilia) is nondet.
%  Subfamilia de Salud y Deporte (A–F). Solo para las 31 carreras de esa área.

%! deriva_de(?Carrera, ?Base) is nondet.
%  La carrera hereda su perfil de Base (se usa en conocimiento.pl, tarea 1.4).
%  Una sola carrera de origen por carrera (la principal, ver P7).


% =============================================================================
% 1. INGENIERÍA (14 IPU)
% =============================================================================

% Minería
carrera(mineria).
nivel_estudio(mineria, ipu).    ces(mineria, umoa).
area(mineria, ingenieria).      area_secundaria(mineria, exactas_tierra).

% Metalurgia
carrera(metalurgia).
nivel_estudio(metalurgia, ipu). ces(metalurgia, cujae).
area(metalurgia, ingenieria).

% Eléctrica
carrera(electrica).
nivel_estudio(electrica, ipu).  ces(electrica, cujae).
area(electrica, ingenieria).

% Mecánica
carrera(mecanica).
nivel_estudio(mecanica, ipu).   ces(mecanica, cujae).
area(mecanica, ingenieria).

% Ingeniería Química
carrera(ing_quimica).
nivel_estudio(ing_quimica, ipu). ces(ing_quimica, cujae).
area(ing_quimica, ingenieria).   area_secundaria(ing_quimica, exactas_tierra).

% Automática
carrera(automatica).
nivel_estudio(automatica, ipu). ces(automatica, cujae).
area(automatica, ingenieria).   area_secundaria(automatica, informatica_datos).

% Telecomunicaciones y Electrónica
carrera(telecomunicaciones).
nivel_estudio(telecomunicaciones, ipu). ces(telecomunicaciones, cujae).
area(telecomunicaciones, ingenieria).
area_secundaria(telecomunicaciones, informatica_datos).

% Industrial
carrera(industrial).
nivel_estudio(industrial, ipu). ces(industrial, cujae).
area(industrial, ingenieria).   area_secundaria(industrial, economia_gestion).

% Hidráulica
carrera(hidraulica).
nivel_estudio(hidraulica, ipu). ces(hidraulica, cujae).
area(hidraulica, ingenieria).

% Civil
carrera(civil).
nivel_estudio(civil, ipu).      ces(civil, cujae).
area(civil, ingenieria).        area_secundaria(civil, arquitectura_diseno).

% Ingeniería Agrícola
carrera(ing_agricola).
nivel_estudio(ing_agricola, ipu). ces(ing_agricola, unah).
area(ing_agricola, ingenieria).   area_secundaria(ing_agricola, vida_agropecuarias).

% Ingeniería en Transporte
carrera(ing_transporte).
nivel_estudio(ing_transporte, ipu). ces(ing_transporte, ucrr).
area(ing_transporte, ingenieria).

% Ingeniería en Inst. Nucleares y Energéticas
carrera(ing_inst_nucleares).
nivel_estudio(ing_inst_nucleares, ipu). ces(ing_inst_nucleares, uh).
area(ing_inst_nucleares, ingenieria).
area_secundaria(ing_inst_nucleares, exactas_tierra).

% Ingeniería Biomédica
carrera(ing_biomedica).
nivel_estudio(ing_biomedica, ipu). ces(ing_biomedica, cujae).
area(ing_biomedica, ingenieria).   area_secundaria(ing_biomedica, salud_deporte).


% =============================================================================
% 2. INFORMÁTICA Y DATOS (6 IPU + 1 Ciclo Corto)
% =============================================================================

% Informática
carrera(informatica).
nivel_estudio(informatica, ipu). ces(informatica, cujae).
area(informatica, informatica_datos).

% Ciencias de la Computación (átomo `computacion`, como en Brújula.md)
carrera(computacion).
nivel_estudio(computacion, ipu). ces(computacion, uh).
area(computacion, informatica_datos). area_secundaria(computacion, exactas_tierra).

% Ciencia de Datos
carrera(ciencia_datos).
nivel_estudio(ciencia_datos, ipu). ces(ciencia_datos, uh).
area(ciencia_datos, informatica_datos). area_secundaria(ciencia_datos, exactas_tierra).

% Ingeniería en Ciencias Informáticas
carrera(ing_ciencias_informaticas).
nivel_estudio(ing_ciencias_informaticas, ipu). ces(ing_ciencias_informaticas, uci).
area(ing_ciencias_informaticas, informatica_datos).

% Bioinformática
carrera(bioinformatica).
nivel_estudio(bioinformatica, ipu). ces(bioinformatica, uci).
area(bioinformatica, informatica_datos). area_secundaria(bioinformatica, vida_agropecuarias).

% Ingeniería en Ciberseguridad
carrera(ing_ciberseguridad).
nivel_estudio(ing_ciberseguridad, ipu). ces(ing_ciberseguridad, uci).
area(ing_ciberseguridad, informatica_datos).

% T.S. en Redes y Seguridad Informática
carrera(redes_seguridad_ts).
nivel_estudio(redes_seguridad_ts, ciclo_corto). ces(redes_seguridad_ts, uci).
area(redes_seguridad_ts, informatica_datos).
deriva_de(redes_seguridad_ts, ing_ciberseguridad).


% =============================================================================
% 3. CIENCIAS EXACTAS Y DE LA TIERRA (9 IPU)
% =============================================================================

% Matemática
carrera(matematica).
nivel_estudio(matematica, ipu). ces(matematica, uh).
area(matematica, exactas_tierra).

% Física
carrera(fisica).
nivel_estudio(fisica, ipu).     ces(fisica, uh).
area(fisica, exactas_tierra).

% Química
carrera(quimica).
nivel_estudio(quimica, ipu).    ces(quimica, uh).
area(quimica, exactas_tierra).

% Geografía
carrera(geografia).
nivel_estudio(geografia, ipu).  ces(geografia, uh).
area(geografia, exactas_tierra). area_secundaria(geografia, sociales_humanidades).

% Física Nuclear
carrera(fisica_nuclear).
nivel_estudio(fisica_nuclear, ipu). ces(fisica_nuclear, uh).
area(fisica_nuclear, exactas_tierra).

% Radioquímica Nuclear
carrera(radioquimica_nuclear).
nivel_estudio(radioquimica_nuclear, ipu). ces(radioquimica_nuclear, uh).
area(radioquimica_nuclear, exactas_tierra).

% Meteorología
carrera(meteorologia).
nivel_estudio(meteorologia, ipu). ces(meteorologia, uh).
area(meteorologia, exactas_tierra).

% Geología
carrera(geologia).
nivel_estudio(geologia, ipu).   ces(geologia, uprhs).
area(geologia, exactas_tierra). area_secundaria(geologia, ingenieria).

% Geofísica
carrera(geofisica).
nivel_estudio(geofisica, ipu).  ces(geofisica, cujae).
area(geofisica, exactas_tierra). area_secundaria(geofisica, ingenieria).


% =============================================================================
% 4. CIENCIAS DE LA VIDA Y AGROPECUARIAS (8 IPU)
% =============================================================================

% Biología
carrera(biologia).
nivel_estudio(biologia, ipu).   ces(biologia, uh).
area(biologia, vida_agropecuarias).

% Bioquímica
carrera(bioquimica).
nivel_estudio(bioquimica, ipu). ces(bioquimica, uh).
area(bioquimica, vida_agropecuarias).

% Microbiología
carrera(microbiologia).
nivel_estudio(microbiologia, ipu). ces(microbiologia, uh).
area(microbiologia, vida_agropecuarias).

% Ciencias Alimentarias
carrera(ciencias_alimentarias).
nivel_estudio(ciencias_alimentarias, ipu). ces(ciencias_alimentarias, uh).
area(ciencias_alimentarias, vida_agropecuarias).
area_secundaria(ciencias_alimentarias, salud_deporte).

% Ciencias Farmacéuticas
carrera(ciencias_farmaceuticas).
nivel_estudio(ciencias_farmaceuticas, ipu). ces(ciencias_farmaceuticas, uh).
area(ciencias_farmaceuticas, vida_agropecuarias).
area_secundaria(ciencias_farmaceuticas, salud_deporte).

% Agronomía
carrera(agronomia).
nivel_estudio(agronomia, ipu).  ces(agronomia, unah).
area(agronomia, vida_agropecuarias).

% Forestal
carrera(forestal).
nivel_estudio(forestal, ipu).   ces(forestal, uprhs).
area(forestal, vida_agropecuarias).

% Veterinaria
carrera(veterinaria).
nivel_estudio(veterinaria, ipu). ces(veterinaria, unah).
area(veterinaria, vida_agropecuarias). area_secundaria(veterinaria, salud_deporte).


% =============================================================================
% 5. SALUD Y DEPORTE (12 IPU + 19 Ciclo Corto), por subfamilia A–F
% =============================================================================

% ---- A. Cuidados clínicos (3 IPU + 4 CC) ------------------------------------

% Medicina
carrera(medicina).
nivel_estudio(medicina, ipu).   ces(medicina, ucmh).
area(medicina, salud_deporte).  subfamilia(medicina, cuidados_clinicos).

% Estomatología
carrera(estomatologia).
nivel_estudio(estomatologia, ipu). ces(estomatologia, ucmh).
area(estomatologia, salud_deporte). subfamilia(estomatologia, cuidados_clinicos).

% Lic. en Enfermería
carrera(enfermeria_lic).
nivel_estudio(enfermeria_lic, ipu). ces(enfermeria_lic, ucmh).
area(enfermeria_lic, salud_deporte). subfamilia(enfermeria_lic, cuidados_clinicos).

% T.S. en Enfermería
carrera(enfermeria_ts).
nivel_estudio(enfermeria_ts, ciclo_corto). ces(enfermeria_ts, ucmh).
area(enfermeria_ts, salud_deporte). subfamilia(enfermeria_ts, cuidados_clinicos).
deriva_de(enfermeria_ts, enfermeria_lic).

% T.S. en Anestesia
carrera(anestesia_ts).
nivel_estudio(anestesia_ts, ciclo_corto). ces(anestesia_ts, ucmh).
area(anestesia_ts, salud_deporte). subfamilia(anestesia_ts, cuidados_clinicos).
deriva_de(anestesia_ts, medicina).

% T.S. en Neurofisiología Clínica
carrera(neurofisiologia_ts).
nivel_estudio(neurofisiologia_ts, ciclo_corto). ces(neurofisiologia_ts, ucmh).
area(neurofisiologia_ts, salud_deporte). subfamilia(neurofisiologia_ts, cuidados_clinicos).
deriva_de(neurofisiologia_ts, medicina).

% T.S. en Servicios Estomatológicos
carrera(servicios_estomatologicos_ts).
nivel_estudio(servicios_estomatologicos_ts, ciclo_corto). ces(servicios_estomatologicos_ts, ucmh).
area(servicios_estomatologicos_ts, salud_deporte).
subfamilia(servicios_estomatologicos_ts, cuidados_clinicos).
deriva_de(servicios_estomatologicos_ts, estomatologia).

% ---- B. Laboratorio y diagnóstico (1 IPU + 3 CC) ----------------------------

% Lic. Bioanálisis Clínico
carrera(bioanalisis_clinico).
nivel_estudio(bioanalisis_clinico, ipu). ces(bioanalisis_clinico, ucmh).
area(bioanalisis_clinico, salud_deporte). subfamilia(bioanalisis_clinico, laboratorio_diagnostico).

% T.S. en Análisis Clínico y Medicina Transfusional
carrera(analisis_clinico_ts).
nivel_estudio(analisis_clinico_ts, ciclo_corto). ces(analisis_clinico_ts, ucmh).
area(analisis_clinico_ts, salud_deporte). subfamilia(analisis_clinico_ts, laboratorio_diagnostico).
deriva_de(analisis_clinico_ts, bioanalisis_clinico).

% T.S. en Citohistopatología
carrera(citohistopatologia_ts).
nivel_estudio(citohistopatologia_ts, ciclo_corto). ces(citohistopatologia_ts, ucmh).
area(citohistopatologia_ts, salud_deporte). subfamilia(citohistopatologia_ts, laboratorio_diagnostico).
deriva_de(citohistopatologia_ts, bioanalisis_clinico).

% T.S. en Fisiología e Inmunoalergia
carrera(fisiologia_inmunoalergia_ts).
nivel_estudio(fisiologia_inmunoalergia_ts, ciclo_corto). ces(fisiologia_inmunoalergia_ts, ucmh).
area(fisiologia_inmunoalergia_ts, salud_deporte).
subfamilia(fisiologia_inmunoalergia_ts, laboratorio_diagnostico).
deriva_de(fisiologia_inmunoalergia_ts, bioanalisis_clinico).

% ---- C. Rehabilitación y apoyo funcional (3 IPU + 4 CC) ---------------------

% Lic. Rehabilitación en Salud
carrera(rehabilitacion_salud).
nivel_estudio(rehabilitacion_salud, ipu). ces(rehabilitacion_salud, ucmh).
area(rehabilitacion_salud, salud_deporte). subfamilia(rehabilitacion_salud, rehabilitacion_apoyo).

% Lic. Logofonoaudiología
carrera(logofonoaudiologia_lic).
nivel_estudio(logofonoaudiologia_lic, ipu). ces(logofonoaudiologia_lic, ucmh).
area(logofonoaudiologia_lic, salud_deporte). subfamilia(logofonoaudiologia_lic, rehabilitacion_apoyo).

% Lic. en Optometría y Óptica
carrera(optometria_optica).
nivel_estudio(optometria_optica, ipu). ces(optometria_optica, ucmh).
area(optometria_optica, salud_deporte). subfamilia(optometria_optica, rehabilitacion_apoyo).

% T.S. en Terapia Física y Ocupacional
carrera(terapia_fisica_ocupacional_ts).
nivel_estudio(terapia_fisica_ocupacional_ts, ciclo_corto). ces(terapia_fisica_ocupacional_ts, ucmh).
area(terapia_fisica_ocupacional_ts, salud_deporte).
subfamilia(terapia_fisica_ocupacional_ts, rehabilitacion_apoyo).
deriva_de(terapia_fisica_ocupacional_ts, rehabilitacion_salud).

% T.S. en Servicios Ortopédicos
carrera(servicios_ortopedicos_ts).
nivel_estudio(servicios_ortopedicos_ts, ciclo_corto). ces(servicios_ortopedicos_ts, ucmh).
area(servicios_ortopedicos_ts, salud_deporte). subfamilia(servicios_ortopedicos_ts, rehabilitacion_apoyo).
deriva_de(servicios_ortopedicos_ts, rehabilitacion_salud).

% T.S. en Logofonoaudiología
carrera(logofonoaudiologia_ts).
nivel_estudio(logofonoaudiologia_ts, ciclo_corto). ces(logofonoaudiologia_ts, ucmh).
area(logofonoaudiologia_ts, salud_deporte). subfamilia(logofonoaudiologia_ts, rehabilitacion_apoyo).
deriva_de(logofonoaudiologia_ts, logofonoaudiologia_lic).

% T.S. en Óptica y Optometría
carrera(optica_optometria_ts).
nivel_estudio(optica_optometria_ts, ciclo_corto). ces(optica_optometria_ts, ucmh).
area(optica_optometria_ts, salud_deporte). subfamilia(optica_optometria_ts, rehabilitacion_apoyo).
deriva_de(optica_optometria_ts, optometria_optica).

% ---- D. Salud pública, nutrición y farmacia (3 IPU + 5 CC) ------------------

% Lic. Sistemas de Información en Salud
carrera(sistemas_info_salud).
nivel_estudio(sistemas_info_salud, ipu). ces(sistemas_info_salud, ucmh).
area(sistemas_info_salud, salud_deporte). subfamilia(sistemas_info_salud, salud_publica_nutricion).
area_secundaria(sistemas_info_salud, informatica_datos).

% Lic. en Nutrición
carrera(nutricion).
nivel_estudio(nutricion, ipu).  ces(nutricion, ucmh).
area(nutricion, salud_deporte). subfamilia(nutricion, salud_publica_nutricion).
area_secundaria(nutricion, vida_agropecuarias).

% Lic. Higiene y Epidemiología
carrera(higiene_epidemiologia_lic).
nivel_estudio(higiene_epidemiologia_lic, ipu). ces(higiene_epidemiologia_lic, ucmh).
area(higiene_epidemiologia_lic, salud_deporte).
subfamilia(higiene_epidemiologia_lic, salud_publica_nutricion).

% T.S. en Estadística en Salud
carrera(estadistica_salud_ts).
nivel_estudio(estadistica_salud_ts, ciclo_corto). ces(estadistica_salud_ts, ucmh).
area(estadistica_salud_ts, salud_deporte). subfamilia(estadistica_salud_ts, salud_publica_nutricion).
deriva_de(estadistica_salud_ts, sistemas_info_salud).

% T.S. en Nutrición y Dietética
carrera(nutricion_dietetica_ts).
nivel_estudio(nutricion_dietetica_ts, ciclo_corto). ces(nutricion_dietetica_ts, ucmh).
area(nutricion_dietetica_ts, salud_deporte). subfamilia(nutricion_dietetica_ts, salud_publica_nutricion).
deriva_de(nutricion_dietetica_ts, nutricion).

% T.S. en Higiene y Epidemiología
carrera(higiene_epidemiologia_ts).
nivel_estudio(higiene_epidemiologia_ts, ciclo_corto). ces(higiene_epidemiologia_ts, ucmh).
area(higiene_epidemiologia_ts, salud_deporte).
subfamilia(higiene_epidemiologia_ts, salud_publica_nutricion).
deriva_de(higiene_epidemiologia_ts, higiene_epidemiologia_lic).

% T.S. en Servicios Farmacéuticos
carrera(servicios_farmaceuticos_ts).
nivel_estudio(servicios_farmaceuticos_ts, ciclo_corto). ces(servicios_farmaceuticos_ts, ucmh).
area(servicios_farmaceuticos_ts, salud_deporte).
subfamilia(servicios_farmaceuticos_ts, salud_publica_nutricion).
deriva_de(servicios_farmaceuticos_ts, ciencias_farmaceuticas).

% T.S. en Trabajo Social en Salud
carrera(trabajo_social_salud_ts).
nivel_estudio(trabajo_social_salud_ts, ciclo_corto). ces(trabajo_social_salud_ts, ucmh).
area(trabajo_social_salud_ts, salud_deporte). subfamilia(trabajo_social_salud_ts, salud_publica_nutricion).
deriva_de(trabajo_social_salud_ts, psicologia).

% ---- E. Tecnología médica (1 IPU + 2 CC) ------------------------------------

% Lic. Imagenología y Radiofísica Médica
carrera(imagenologia_radiofisica).
nivel_estudio(imagenologia_radiofisica, ipu). ces(imagenologia_radiofisica, ucmh).
area(imagenologia_radiofisica, salud_deporte). subfamilia(imagenologia_radiofisica, tecnologia_medica).
area_secundaria(imagenologia_radiofisica, exactas_tierra).

% T.S. en Radiofisióbica Médica
% P2 (abierta): el Plan de Plazas escribe «Radiofisióbica»; puede ser «Radiofísica».
% Se conserva el nombre del Plan de Plazas hasta que el autor decida.
carrera(radiofisiobica_ts).
nivel_estudio(radiofisiobica_ts, ciclo_corto). ces(radiofisiobica_ts, ucmh).
area(radiofisiobica_ts, salud_deporte). subfamilia(radiofisiobica_ts, tecnologia_medica).
deriva_de(radiofisiobica_ts, imagenologia_radiofisica).

% T.S. en Electromedicina
carrera(electromedicina_ts).
nivel_estudio(electromedicina_ts, ciclo_corto). ces(electromedicina_ts, ucmh).
area(electromedicina_ts, salud_deporte). subfamilia(electromedicina_ts, tecnologia_medica).
deriva_de(electromedicina_ts, ing_biomedica).

% ---- F. Deporte (1 IPU + 1 CC) ----------------------------------------------

% Cultura Física
carrera(cultura_fisica).
nivel_estudio(cultura_fisica, ipu). ces(cultura_fisica, ucfd).
area(cultura_fisica, salud_deporte). subfamilia(cultura_fisica, deporte).
area_secundaria(cultura_fisica, educacion).

% T.S. de Entrenador Deportivo
carrera(entrenador_deportivo_ts).
nivel_estudio(entrenador_deportivo_ts, ciclo_corto). ces(entrenador_deportivo_ts, ucfd).
area(entrenador_deportivo_ts, salud_deporte). subfamilia(entrenador_deportivo_ts, deporte).
deriva_de(entrenador_deportivo_ts, cultura_fisica).


% =============================================================================
% 6. CIENCIAS SOCIALES Y HUMANIDADES (12 IPU + 1 Ciclo Corto)
% =============================================================================

% Historia
carrera(historia).
nivel_estudio(historia, ipu).   ces(historia, uh).
area(historia, sociales_humanidades).

% Derecho
carrera(derecho).
nivel_estudio(derecho, ipu).    ces(derecho, uh).
area(derecho, sociales_humanidades).

% Historia del Arte
carrera(historia_arte).
nivel_estudio(historia_arte, ipu). ces(historia_arte, uh).
area(historia_arte, sociales_humanidades).

% Ciencias de la Información
carrera(ciencias_informacion).
nivel_estudio(ciencias_informacion, ipu). ces(ciencias_informacion, uh).
area(ciencias_informacion, sociales_humanidades).
area_secundaria(ciencias_informacion, informatica_datos).

% Psicología
carrera(psicologia).
nivel_estudio(psicologia, ipu). ces(psicologia, uh).
area(psicologia, sociales_humanidades). area_secundaria(psicologia, salud_deporte).

% Letras
carrera(letras).
nivel_estudio(letras, ipu).     ces(letras, uh).
area(letras, sociales_humanidades).

% Filosofía
carrera(filosofia).
nivel_estudio(filosofia, ipu).  ces(filosofia, uh).
area(filosofia, sociales_humanidades).

% Lenguas Extranjeras
carrera(lenguas_extranjeras).
nivel_estudio(lenguas_extranjeras, ipu). ces(lenguas_extranjeras, uh).
area(lenguas_extranjeras, sociales_humanidades).

% Sociología
carrera(sociologia).
nivel_estudio(sociologia, ipu). ces(sociologia, uh).
area(sociologia, sociales_humanidades).

% Comunicación Social
% P5 (abierta): se parece mucho a Periodismo; por ahora se acepta el empate.
carrera(comunicacion_social).
nivel_estudio(comunicacion_social, ipu). ces(comunicacion_social, uh).
area(comunicacion_social, sociales_humanidades).

% Periodismo  (carrera NUEVA, no figura en Plan_de_Plazas.md)
% P1 (abierta): CES por confirmar.
carrera(periodismo).
nivel_estudio(periodismo, ipu). ces(periodismo, por_confirmar).
area(periodismo, sociales_humanidades).

% Relaciones Internacionales  (carrera NUEVA, no figura en Plan_de_Plazas.md)
% P1 (abierta): CES por confirmar.
carrera(relaciones_internacionales).
nivel_estudio(relaciones_internacionales, ipu). ces(relaciones_internacionales, por_confirmar).
area(relaciones_internacionales, sociales_humanidades).
area_secundaria(relaciones_internacionales, economia_gestion).

% T.S. Traducción e Interp. de Lenguaje de Señas
carrera(traduccion_senas_ts).
nivel_estudio(traduccion_senas_ts, ciclo_corto). ces(traduccion_senas_ts, uh).
area(traduccion_senas_ts, sociales_humanidades).
deriva_de(traduccion_senas_ts, lenguas_extranjeras).


% =============================================================================
% 7. ECONOMÍA Y GESTIÓN (3 IPU + 4 Ciclo Corto)
% =============================================================================

% Economía
carrera(economia).
nivel_estudio(economia, ipu).   ces(economia, uh).
area(economia, economia_gestion).

% Contabilidad
carrera(contabilidad).
nivel_estudio(contabilidad, ipu). ces(contabilidad, uh).
area(contabilidad, economia_gestion).

% Turismo
carrera(turismo).
nivel_estudio(turismo, ipu).    ces(turismo, uh).
area(turismo, economia_gestion). area_secundaria(turismo, sociales_humanidades).

% T.S. en Asistencia Turística
carrera(asistencia_turistica_ts).
nivel_estudio(asistencia_turistica_ts, ciclo_corto). ces(asistencia_turistica_ts, uh).
area(asistencia_turistica_ts, economia_gestion).
deriva_de(asistencia_turistica_ts, turismo).

% T.S. en Auditoría
carrera(auditoria_ts).
nivel_estudio(auditoria_ts, ciclo_corto). ces(auditoria_ts, uh).
area(auditoria_ts, economia_gestion).
deriva_de(auditoria_ts, contabilidad).

% T.S. en Logística
% P7 (abierta): dos carreras de origen (Ing. en Transporte / Industrial).
% Se usa la primera que aparece en Division_por_Areas.md: ing_transporte.
% Alternativa pendiente de decisión:  deriva_de(logistica_ts, industrial).
carrera(logistica_ts).
nivel_estudio(logistica_ts, ciclo_corto). ces(logistica_ts, cujae).
area(logistica_ts, economia_gestion).
deriva_de(logistica_ts, ing_transporte).

% T.S. en Mantenimiento para el Turismo
% P7 (abierta): dos carreras de origen (Turismo / Mecánica).
% Se usa la primera que aparece en Division_por_Areas.md: turismo.
% Alternativa pendiente de decisión:  deriva_de(mantenimiento_turismo_ts, mecanica).
% Es la ÚNICA carrera de Ciclo Corto con área secundaria (P4: las demás no la heredan).
carrera(mantenimiento_turismo_ts).
nivel_estudio(mantenimiento_turismo_ts, ciclo_corto). ces(mantenimiento_turismo_ts, cujae).
area(mantenimiento_turismo_ts, economia_gestion).
area_secundaria(mantenimiento_turismo_ts, ingenieria).
deriva_de(mantenimiento_turismo_ts, turismo).


% =============================================================================
% 8. ARQUITECTURA Y DISEÑO (3 IPU)
% =============================================================================

% Arquitectura
carrera(arquitectura).
nivel_estudio(arquitectura, ipu). ces(arquitectura, cujae).
area(arquitectura, arquitectura_diseno). area_secundaria(arquitectura, ingenieria).

% Diseño Industrial
carrera(diseno_industrial).
nivel_estudio(diseno_industrial, ipu). ces(diseno_industrial, uh).
area(diseno_industrial, arquitectura_diseno). area_secundaria(diseno_industrial, ingenieria).

% Diseño de Comunicación Visual
carrera(diseno_comunicacion_visual).
nivel_estudio(diseno_comunicacion_visual, ipu). ces(diseno_comunicacion_visual, uh).
area(diseno_comunicacion_visual, arquitectura_diseno).
area_secundaria(diseno_comunicacion_visual, sociales_humanidades).


% =============================================================================
% 9. EDUCACIÓN (23 IPU, todas en UCPEJV)
% =============================================================================
% Se agrupan en 4 subgrupos (9.1–9.4) según Division_por_Areas.md. Los subgrupos
% se dejan como comentario: la fuente no los pide como hecho en el catálogo
% (RF-01 solo pide subfamilia para Salud).
% `deriva_de` apunta a la disciplina de origen que indica la fuente.

% ---- 9.1 Ciencias y tecnología (6) ------------------------------------------

% Lic. Educación Matemática
carrera(educ_matematica).
nivel_estudio(educ_matematica, ipu). ces(educ_matematica, ucpejv).
area(educ_matematica, educacion).    deriva_de(educ_matematica, matematica).

% Lic. Educación en Física
carrera(educ_fisica).
nivel_estudio(educ_fisica, ipu).     ces(educ_fisica, ucpejv).
area(educ_fisica, educacion).        deriva_de(educ_fisica, fisica).

% Lic. Educación Química
carrera(educ_quimica).
nivel_estudio(educ_quimica, ipu).    ces(educ_quimica, ucpejv).
area(educ_quimica, educacion).       deriva_de(educ_quimica, quimica).

% Lic. Educación Biología
carrera(educ_biologia).
nivel_estudio(educ_biologia, ipu).   ces(educ_biologia, ucpejv).
area(educ_biologia, educacion).      deriva_de(educ_biologia, biologia).

% Lic. Educación Geografía
carrera(educ_geografia).
nivel_estudio(educ_geografia, ipu).  ces(educ_geografia, ucpejv).
area(educ_geografia, educacion).     deriva_de(educ_geografia, geografia).

% Lic. Educación Informática
carrera(educ_informatica).
nivel_estudio(educ_informatica, ipu). ces(educ_informatica, ucpejv).
area(educ_informatica, educacion).    deriva_de(educ_informatica, informatica).

% ---- 9.2 Humanidades y artes (5) --------------------------------------------

% Lic. Educación Español-Literatura
carrera(educ_espanol_literatura).
nivel_estudio(educ_espanol_literatura, ipu). ces(educ_espanol_literatura, ucpejv).
area(educ_espanol_literatura, educacion).    deriva_de(educ_espanol_literatura, letras).

% Lic. Educación Marxismo Len-Historia
carrera(educ_marxismo_historia).
nivel_estudio(educ_marxismo_historia, ipu). ces(educ_marxismo_historia, ucpejv).
area(educ_marxismo_historia, educacion).    deriva_de(educ_marxismo_historia, historia).

% Lic. Educación Lenguas Extranjeras
carrera(educ_lenguas_extranjeras).
nivel_estudio(educ_lenguas_extranjeras, ipu). ces(educ_lenguas_extranjeras, ucpejv).
area(educ_lenguas_extranjeras, educacion).    deriva_de(educ_lenguas_extranjeras, lenguas_extranjeras).

% Lic. Educación Artística
carrera(educ_artistica).
nivel_estudio(educ_artistica, ipu). ces(educ_artistica, ucpejv).
area(educ_artistica, educacion).    deriva_de(educ_artistica, historia_arte).

% Lic. Educación Economía
carrera(educ_economia).
nivel_estudio(educ_economia, ipu).  ces(educ_economia, ucpejv).
area(educ_economia, educacion).     deriva_de(educ_economia, economia).

% ---- 9.3 Técnico-profesional (7) --------------------------------------------

% Lic. Educación Laboral
% P3 (abierta): sin disciplina de origen («por definir»). Sin deriva_de y sin
% perfil por ahora; se lista en su subgrupo.
carrera(educ_laboral).
nivel_estudio(educ_laboral, ipu).    ces(educ_laboral, ucpejv).
area(educ_laboral, educacion).

% Lic. Educación Agropecuaria
carrera(educ_agropecuaria).
nivel_estudio(educ_agropecuaria, ipu). ces(educ_agropecuaria, ucpejv).
area(educ_agropecuaria, educacion).    deriva_de(educ_agropecuaria, agronomia).

% Lic. Educación Mecanización
carrera(educ_mecanizacion).
nivel_estudio(educ_mecanizacion, ipu). ces(educ_mecanizacion, ucpejv).
area(educ_mecanizacion, educacion).    deriva_de(educ_mecanizacion, ing_agricola).

% Lic. Educación Mecánica
carrera(educ_mecanica).
nivel_estudio(educ_mecanica, ipu).   ces(educ_mecanica, ucpejv).
area(educ_mecanica, educacion).      deriva_de(educ_mecanica, mecanica).

% Lic. Educación Construcción
carrera(educ_construccion).
nivel_estudio(educ_construccion, ipu). ces(educ_construccion, ucpejv).
area(educ_construccion, educacion).    deriva_de(educ_construccion, civil).

% Lic. Educación Eléctrica
carrera(educ_electrica).
nivel_estudio(educ_electrica, ipu).  ces(educ_electrica, ucpejv).
area(educ_electrica, educacion).     deriva_de(educ_electrica, electrica).

% Lic. Educación Química Industrial
carrera(educ_quimica_industrial).
nivel_estudio(educ_quimica_industrial, ipu). ces(educ_quimica_industrial, ucpejv).
area(educ_quimica_industrial, educacion).    deriva_de(educ_quimica_industrial, ing_quimica).

% ---- 9.4 Infancia y necesidades educativas (5) ------------------------------

% Lic. Educación Primaria
% P3 (abierta): sin disciplina de origen. Sin deriva_de ni perfil por ahora.
carrera(educ_primaria).
nivel_estudio(educ_primaria, ipu).   ces(educ_primaria, ucpejv).
area(educ_primaria, educacion).

% Lic. Educación Preescolar
% P3 (abierta): sin disciplina de origen. Sin deriva_de ni perfil por ahora.
carrera(educ_preescolar).
nivel_estudio(educ_preescolar, ipu). ces(educ_preescolar, ucpejv).
area(educ_preescolar, educacion).

% Lic. Educación Especial
% P3 (abierta): sin disciplina de origen. Sin deriva_de ni perfil por ahora.
carrera(educ_especial).
nivel_estudio(educ_especial, ipu).   ces(educ_especial, ucpejv).
area(educ_especial, educacion).

% Lic. Educación Logopedia
carrera(educ_logopedia).
nivel_estudio(educ_logopedia, ipu).  ces(educ_logopedia, ucpejv).
area(educ_logopedia, educacion).     deriva_de(educ_logopedia, logofonoaudiologia_lic).

% Lic. Educación Pedagogía-Psicología
carrera(educ_pedagogia_psicologia).
nivel_estudio(educ_pedagogia_psicologia, ipu). ces(educ_pedagogia_psicologia, ucpejv).
area(educ_pedagogia_psicologia, educacion).    deriva_de(educ_pedagogia_psicologia, psicologia).


% =============================================================================
% SUBGRUPOS DE EDUCACIÓN (23 carreras, según División por Áreas §9)
% =============================================================================
%! subgrupo_educacion(?Carrera, ?Subgrupo) is nondet.
%  Subgrupo al que pertenece cada carrera de Educación (9.1–9.4).
%  Se usa para filtrar las carreras de Educación tras la selección del subgrupo.

% 9.1 Ciencias y tecnología (6)
subgrupo_educacion(educ_matematica,         ciencias_tecnologia).
subgrupo_educacion(educ_fisica,             ciencias_tecnologia).
subgrupo_educacion(educ_quimica,            ciencias_tecnologia).
subgrupo_educacion(educ_biologia,           ciencias_tecnologia).
subgrupo_educacion(educ_geografia,          ciencias_tecnologia).
subgrupo_educacion(educ_informatica,        ciencias_tecnologia).

% 9.2 Humanidades y artes (5)
subgrupo_educacion(educ_espanol_literatura, humanidades_artes).
subgrupo_educacion(educ_marxismo_historia,  humanidades_artes).
subgrupo_educacion(educ_lenguas_extranjeras, humanidades_artes).
subgrupo_educacion(educ_artistica,          humanidades_artes).
subgrupo_educacion(educ_economia,           humanidades_artes).

% 9.3 Técnico-profesional (7)
subgrupo_educacion(educ_laboral,            tecnico_profesional).
subgrupo_educacion(educ_agropecuaria,       tecnico_profesional).
subgrupo_educacion(educ_mecanizacion,       tecnico_profesional).
subgrupo_educacion(educ_mecanica,           tecnico_profesional).
subgrupo_educacion(educ_construccion,       tecnico_profesional).
subgrupo_educacion(educ_electrica,          tecnico_profesional).
subgrupo_educacion(educ_quimica_industrial, tecnico_profesional).

% 9.4 Infancia y necesidades educativas (5)
subgrupo_educacion(educ_primaria,           infancia_necesidades_educativas).
subgrupo_educacion(educ_preescolar,         infancia_necesidades_educativas).
subgrupo_educacion(educ_especial,           infancia_necesidades_educativas).
subgrupo_educacion(educ_logopedia,          infancia_necesidades_educativas).
subgrupo_educacion(educ_pedagogia_psicologia, infancia_necesidades_educativas).
