SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : check_snies.sql
-- Proposito: Verificar insert_snies.sql. Solo SELECT.
-- Esquema  : parametros (area_tipo -> tipo_parametro -> parametro)
-- Issue #91: alinea el SNIES con la referencia de núcleo básico que usa V1
--            (core.snies_nucleo_basico): 8 áreas y 55 núcleos. La #50 había
--            partido 15 núcleos compuestos en 30 nombres y omitido MÚSICA.
--            - Conserva los 39 núcleos que coinciden con la referencia.
--            - Crea los 15 compuestos y MÚSICA, marcados [Semilla: issue #91].
--            - Inactiva (no borra) los 30 nombres partidos si existen,
--              marcándolos [Inactivado: issue #91].
--            Donde el SNIES no existe (producción) quedan solo los 55.
-- =============================================================================

-- Verificación 1: conteos (esperado: 1 área, 8 tipos, 55 núcleos activos;
-- inactivados: 30 en pruebas, 0 donde el SNIES se creó desde cero).
SELECT
    (SELECT COUNT(*) FROM parametros.area_tipo WHERE nombre = 'SNIES') AS area_tipo,
    (SELECT COUNT(*) FROM parametros.tipo_parametro t
       JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES') AS tipos,
    (SELECT COUNT(*) FROM parametros.parametro p
       JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
       JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
      WHERE p.activo) AS nucleos_activos,
    (SELECT COUNT(*) FROM parametros.parametro p
       JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
       JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
      WHERE strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') > 0) AS inactivados_issue_91;

-- Verificación 2: los 55 núcleos esperados (esperado: 55 filas OK).
SELECT v.tipo_codigo, v.codigo_abreviacion, v.nombre, p.id,
       CASE WHEN p.id IS NULL THEN 'FALTA'
            WHEN NOT p.activo THEN 'INACTIVO'
            WHEN p.nombre IS DISTINCT FROM v.nombre THEN 'NOMBRE_DISTINTO'
            ELSE 'OK' END AS resultado
FROM (VALUES
        ('AGRO_VET_AFINES', 'AGRONOMÍA', 'AGRONOMÍA', 'Núcleo de conocimiento relacionado con la producción agrícola y el estudio de los cultivos.', 1),
        ('AGRO_VET_AFINES', 'MED_VETERINARIA', 'MEDICINA VETERINARIA', 'Núcleo de conocimiento relacionado con la salud y el bienestar animal.', 2),
        ('AGRO_VET_AFINES', 'ZOOTECNIA', 'ZOOTECNIA', 'Núcleo de conocimiento relacionado con la producción y el manejo de animales.', 3),
        ('BELLAS_ARTES', 'ART_PLA_VIS_AFINES', 'ARTES PLÁSTICAS, VISUALES Y AFINES', 'Núcleo de conocimiento relacionado con las artes plásticas y visuales.', 1),
        ('BELLAS_ARTES', 'ART_REP', 'ARTES REPRESENTATIVAS', 'Núcleo de conocimiento relacionado con las artes escénicas y representativas.', 2),
        ('BELLAS_ARTES', 'DISEÑO', 'DISEÑO', 'Núcleo de conocimiento relacionado con el diseño y la creación de soluciones visuales.', 3),
        ('BELLAS_ARTES', 'PUBLICIDAD_AFINES', 'PUBLICIDAD Y AFINES', 'Núcleo de conocimiento relacionado con la publicidad y la comunicación comercial.', 4),
        ('BELLAS_ARTES', 'OTROS_ARTES', 'OTROS PROGRAMAS ASOCIADOS A BELLAS ARTES', 'Núcleo de conocimiento correspondiente a otros programas asociados a las bellas artes.', 5),
        ('BELLAS_ARTES', 'MUSICA', 'MÚSICA', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 28.', 6),
        ('CIENCIAS_EDUCACIÓN', 'EDUCACIÓN', 'EDUCACIÓN', 'Núcleo de conocimiento relacionado con la formación, la enseñanza y el aprendizaje.', 1),
        ('CIENCIAS_SALUD', 'BACTERIOLOGÍA', 'BACTERIOLOGÍA', 'Núcleo de conocimiento relacionado con el estudio de microorganismos y agentes biológicos.', 1),
        ('CIENCIAS_SALUD', 'ENFERMERÍA', 'ENFERMERÍA', 'Núcleo de conocimiento relacionado con el cuidado integral de la salud.', 2),
        ('CIENCIAS_SALUD', 'INST_QUIRÚRGICA', 'INSTRUMENTACIÓN QUIRÚRGICA', 'Núcleo de conocimiento relacionado con el apoyo técnico en procedimientos quirúrgicos.', 3),
        ('CIENCIAS_SALUD', 'MEDICINA', 'MEDICINA', 'Núcleo de conocimiento relacionado con la prevención, diagnóstico y tratamiento de enfermedades.', 4),
        ('CIENCIAS_SALUD', 'NUTRICIÓN_DIETÉTICA', 'NUTRICIÓN Y DIETÉTICA', 'Núcleo de conocimiento relacionado con la nutrición y la alimentación humana.', 5),
        ('CIENCIAS_SALUD', 'ODONTOLOGÍA', 'ODONTOLOGÍA', 'Núcleo de conocimiento relacionado con la salud bucal.', 6),
        ('CIENCIAS_SALUD', 'OPTOM_OTROS_SALUD', 'OPTOMETRÍA, OTROS PROGRAMAS DE CIENCIAS DE LA SALUD', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 448.', 7),
        ('CIENCIAS_SALUD', 'SALUD_PÚBLICA', 'SALUD PÚBLICA', 'Núcleo de conocimiento relacionado con la protección y promoción de la salud colectiva.', 8),
        ('CIENCIAS_SALUD', 'TERAPIAS', 'TERAPIAS', 'Núcleo de conocimiento relacionado con procesos terapéuticos y de rehabilitación.', 9),
        ('CIENCIAS_HUMANAS', 'ANTROP_ARTES_LIB', 'ANTROPOLOGÍA, ARTES LIBERALES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 553.', 1),
        ('CIENCIAS_HUMANAS', 'BIBLIO_OTROS_SOC', 'BIBLIOTECOLOGÍA, OTROS DE CIENCIAS SOCIALES Y HUMANAS', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 555.', 3),
        ('CIENCIAS_HUMANAS', 'CIENC_POL_REL_INT', 'CIENCIA POLÍTICA, RELACIONES INTERNACIONALES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 556.', 5),
        ('CIENCIAS_HUMANAS', 'COM_SOC_PERIOD', 'COMUNICACIÓN SOCIAL, PERIODISMO Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 557.', 7),
        ('CIENCIAS_HUMANAS', 'DEPOR_EDFIS_RECREA', 'DEPORTES, EDUCACIÓN FÍSICA Y RECREACIÓN', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 558.', 9),
        ('CIENCIAS_HUMANAS', 'DERECHO_AFINES', 'DERECHO Y AFINES', 'Estudio de las normas jurídicas y los sistemas legales.', 12),
        ('CIENCIAS_HUMANAS', 'FILOS_TEOLOG', 'FILOSOFÍA, TEOLOGÍA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 568.', 13),
        ('CIENCIAS_HUMANAS', 'FORMACIÓN_MIL_POL', 'FORMACIÓN RELACIONADA CON EL CAMPO MILITAR O POLICIAL', 'Formación correspondiente al ámbito militar o policial.', 15),
        ('CIENCIAS_HUMANAS', 'GEOGRAF_HISTORIA', 'GEOGRAFÍA, HISTORIA', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 562.', 16),
        ('CIENCIAS_HUMANAS', 'LENG_LIT_LING', 'LENGUAS MODERNAS, LITERATURA, LINGÜÍSTICA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 564.', 18),
        ('CIENCIAS_HUMANAS', 'PSICOLOGÍA', 'PSICOLOGÍA', 'Estudio de los procesos mentales y el comportamiento humano.', 21),
        ('CIENCIAS_HUMANAS', 'SOCIOL_TRAB_SOCIAL', 'SOCIOLOGÍA, TRABAJO SOCIAL Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 569.', 22),
        ('ECONO_ADMIN_AFINES', 'ADMINISTRACIÓN', 'ADMINISTRACIÓN', 'Núcleo de conocimiento relacionado con la gestión de organizaciones y recursos.', 1),
        ('ECONO_ADMIN_AFINES', 'CONTADURÍA_PÚBLICA', 'CONTADURÍA PÚBLICA', 'Núcleo de conocimiento relacionado con la información contable y financiera.', 2),
        ('ECONO_ADMIN_AFINES', 'ECONOMÍA', 'ECONOMÍA', 'Núcleo de conocimiento relacionado con la producción, distribución y consumo de recursos.', 3),
        ('ING_ARQ_AFINES', 'ARQUITECTURA', 'ARQUITECTURA', 'Núcleo de conocimiento relacionado con el diseño y la planificación de espacios y edificaciones.', 1),
        ('ING_ARQ_AFINES', 'ING_ADMIN_AFINES', 'INGENIERÍA ADMINISTRATIVA Y AFINES', 'Núcleo de conocimiento relacionado con la gestión de procesos y recursos de ingeniería.', 2),
        ('ING_ARQ_AFINES', 'ING_AGRIC_FOREST', 'INGENIERÍA AGRÍCOLA, FORESTAL Y AFINES', 'Núcleo de conocimiento relacionado con la ingeniería aplicada a sistemas agrícolas y forestales.', 3),
        ('ING_ARQ_AFINES', 'ING_AGROIND_ALIM', 'INGENIERÍA AGROINDUSTRIAL, ALIMENTOS Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 823.', 4),
        ('ING_ARQ_AFINES', 'ING_AGRON_PECUARIA', 'INGENIERÍA AGRONÓMICA, PECUARIA Y AFINES', 'Núcleo de conocimiento relacionado con la ingeniería aplicada a la producción agrícola y pecuaria.', 6),
        ('ING_ARQ_AFINES', 'ING_AMB_SANITARIA', 'INGENIERÍA AMBIENTAL, SANITARIA Y AFINES', 'Núcleo de conocimiento relacionado con la protección ambiental y el saneamiento.', 7),
        ('ING_ARQ_AFINES', 'ING_BIOMÉDICA_AFINES', 'INGENIERÍA BIOMÉDICA Y AFINES', 'Núcleo de conocimiento relacionado con la ingeniería aplicada a la medicina y la biología.', 8),
        ('ING_ARQ_AFINES', 'ING_CIVIL_AFINES', 'INGENIERÍA CIVIL Y AFINES', 'Núcleo de conocimiento relacionado con el diseño y construcción de infraestructura.', 9),
        ('ING_ARQ_AFINES', 'ING_MINAS_METAL', 'INGENIERÍA DE MINAS, METALURGIA Y AFINES', 'Núcleo de conocimiento relacionado con la extracción y transformación de recursos minerales.', 10),
        ('ING_ARQ_AFINES', 'ING_SIST_TELEM', 'INGENIERÍA DE SISTEMAS, TELEMÁTICA Y AFINES', 'Núcleo de conocimiento relacionado con sistemas informáticos, redes y telecomunicaciones.', 11),
        ('ING_ARQ_AFINES', 'ING_ELÉCTRICA_AFINES', 'INGENIERÍA ELÉCTRICA Y AFINES', 'Núcleo de conocimiento relacionado con la generación y utilización de energía eléctrica.', 12),
        ('ING_ARQ_AFINES', 'ING_ELECT_TELECOM', 'INGENIERÍA ELECTRÓNICA, TELECOMUNICACIONES Y AFINES', 'Núcleo de conocimiento relacionado con sistemas electrónicos y de telecomunicaciones.', 13),
        ('ING_ARQ_AFINES', 'ING_INDUSTRIAL_AFIN', 'INGENIERÍA INDUSTRIAL Y AFINES', 'Núcleo de conocimiento relacionado con la optimización de procesos y sistemas productivos.', 14),
        ('ING_ARQ_AFINES', 'ING_MECÁNICA_AFINES', 'INGENIERÍA MECÁNICA Y AFINES', 'Núcleo de conocimiento relacionado con el diseño y funcionamiento de sistemas mecánicos.', 15),
        ('ING_ARQ_AFINES', 'ING_QUÍMICA_AFINES', 'INGENIERÍA QUÍMICA Y AFINES', 'Núcleo de conocimiento relacionado con procesos químicos y transformación de materiales.', 16),
        ('ING_ARQ_AFINES', 'OTRAS_INGENIERÍAS', 'OTRAS INGENIERÍAS', 'Núcleo de conocimiento correspondiente a otros programas de ingeniería.', 17),
        ('MAT_NATURALES', 'BIOLOG_MICROBIOL', 'BIOLOGÍA, MICROBIOLOGÍA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 934.', 1),
        ('MAT_NATURALES', 'FISICA', 'FÍSICA', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 935.', 3),
        ('MAT_NATURALES', 'GEOLOG_OTROS_NAT', 'GEOLOGÍA, OTROS PROGRAMAS DE CIENCIAS NATURALES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 936.', 4),
        ('MAT_NATURALES', 'MATEM_ESTADIST', 'MATEMÁTICAS, ESTADÍSTICA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 937.', 5),
        ('MAT_NATURALES', 'QUÍMICA_AFINES', 'QUÍMICA Y AFINES', 'Núcleo de conocimiento relacionado con la composición y transformación de la materia.', 7)
     ) AS v(tipo_codigo, codigo_abreviacion, nombre, descripcion, numero_orden)
LEFT JOIN parametros.tipo_parametro t ON t.codigo_abreviacion = v.tipo_codigo
     AND t.area_tipo_id = (SELECT id FROM parametros.area_tipo WHERE nombre = 'SNIES')
LEFT JOIN parametros.parametro p ON p.tipo_parametro_id = t.id
     AND p.codigo_abreviacion = v.codigo_abreviacion
ORDER BY t.numero_orden, v.numero_orden;

-- Verificación 3: núcleos activos que no son de la referencia (esperado: 0 filas).
SELECT t.codigo_abreviacion AS tipo, p.codigo_abreviacion, p.nombre
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
WHERE p.activo
  AND (t.codigo_abreviacion, p.codigo_abreviacion) NOT IN (
      SELECT v.tipo_codigo, v.codigo_abreviacion FROM (VALUES
        ('AGRO_VET_AFINES', 'AGRONOMÍA', 'AGRONOMÍA', 'Núcleo de conocimiento relacionado con la producción agrícola y el estudio de los cultivos.', 1),
        ('AGRO_VET_AFINES', 'MED_VETERINARIA', 'MEDICINA VETERINARIA', 'Núcleo de conocimiento relacionado con la salud y el bienestar animal.', 2),
        ('AGRO_VET_AFINES', 'ZOOTECNIA', 'ZOOTECNIA', 'Núcleo de conocimiento relacionado con la producción y el manejo de animales.', 3),
        ('BELLAS_ARTES', 'ART_PLA_VIS_AFINES', 'ARTES PLÁSTICAS, VISUALES Y AFINES', 'Núcleo de conocimiento relacionado con las artes plásticas y visuales.', 1),
        ('BELLAS_ARTES', 'ART_REP', 'ARTES REPRESENTATIVAS', 'Núcleo de conocimiento relacionado con las artes escénicas y representativas.', 2),
        ('BELLAS_ARTES', 'DISEÑO', 'DISEÑO', 'Núcleo de conocimiento relacionado con el diseño y la creación de soluciones visuales.', 3),
        ('BELLAS_ARTES', 'PUBLICIDAD_AFINES', 'PUBLICIDAD Y AFINES', 'Núcleo de conocimiento relacionado con la publicidad y la comunicación comercial.', 4),
        ('BELLAS_ARTES', 'OTROS_ARTES', 'OTROS PROGRAMAS ASOCIADOS A BELLAS ARTES', 'Núcleo de conocimiento correspondiente a otros programas asociados a las bellas artes.', 5),
        ('BELLAS_ARTES', 'MUSICA', 'MÚSICA', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 28.', 6),
        ('CIENCIAS_EDUCACIÓN', 'EDUCACIÓN', 'EDUCACIÓN', 'Núcleo de conocimiento relacionado con la formación, la enseñanza y el aprendizaje.', 1),
        ('CIENCIAS_SALUD', 'BACTERIOLOGÍA', 'BACTERIOLOGÍA', 'Núcleo de conocimiento relacionado con el estudio de microorganismos y agentes biológicos.', 1),
        ('CIENCIAS_SALUD', 'ENFERMERÍA', 'ENFERMERÍA', 'Núcleo de conocimiento relacionado con el cuidado integral de la salud.', 2),
        ('CIENCIAS_SALUD', 'INST_QUIRÚRGICA', 'INSTRUMENTACIÓN QUIRÚRGICA', 'Núcleo de conocimiento relacionado con el apoyo técnico en procedimientos quirúrgicos.', 3),
        ('CIENCIAS_SALUD', 'MEDICINA', 'MEDICINA', 'Núcleo de conocimiento relacionado con la prevención, diagnóstico y tratamiento de enfermedades.', 4),
        ('CIENCIAS_SALUD', 'NUTRICIÓN_DIETÉTICA', 'NUTRICIÓN Y DIETÉTICA', 'Núcleo de conocimiento relacionado con la nutrición y la alimentación humana.', 5),
        ('CIENCIAS_SALUD', 'ODONTOLOGÍA', 'ODONTOLOGÍA', 'Núcleo de conocimiento relacionado con la salud bucal.', 6),
        ('CIENCIAS_SALUD', 'OPTOM_OTROS_SALUD', 'OPTOMETRÍA, OTROS PROGRAMAS DE CIENCIAS DE LA SALUD', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 448.', 7),
        ('CIENCIAS_SALUD', 'SALUD_PÚBLICA', 'SALUD PÚBLICA', 'Núcleo de conocimiento relacionado con la protección y promoción de la salud colectiva.', 8),
        ('CIENCIAS_SALUD', 'TERAPIAS', 'TERAPIAS', 'Núcleo de conocimiento relacionado con procesos terapéuticos y de rehabilitación.', 9),
        ('CIENCIAS_HUMANAS', 'ANTROP_ARTES_LIB', 'ANTROPOLOGÍA, ARTES LIBERALES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 553.', 1),
        ('CIENCIAS_HUMANAS', 'BIBLIO_OTROS_SOC', 'BIBLIOTECOLOGÍA, OTROS DE CIENCIAS SOCIALES Y HUMANAS', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 555.', 3),
        ('CIENCIAS_HUMANAS', 'CIENC_POL_REL_INT', 'CIENCIA POLÍTICA, RELACIONES INTERNACIONALES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 556.', 5),
        ('CIENCIAS_HUMANAS', 'COM_SOC_PERIOD', 'COMUNICACIÓN SOCIAL, PERIODISMO Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 557.', 7),
        ('CIENCIAS_HUMANAS', 'DEPOR_EDFIS_RECREA', 'DEPORTES, EDUCACIÓN FÍSICA Y RECREACIÓN', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 558.', 9),
        ('CIENCIAS_HUMANAS', 'DERECHO_AFINES', 'DERECHO Y AFINES', 'Estudio de las normas jurídicas y los sistemas legales.', 12),
        ('CIENCIAS_HUMANAS', 'FILOS_TEOLOG', 'FILOSOFÍA, TEOLOGÍA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 568.', 13),
        ('CIENCIAS_HUMANAS', 'FORMACIÓN_MIL_POL', 'FORMACIÓN RELACIONADA CON EL CAMPO MILITAR O POLICIAL', 'Formación correspondiente al ámbito militar o policial.', 15),
        ('CIENCIAS_HUMANAS', 'GEOGRAF_HISTORIA', 'GEOGRAFÍA, HISTORIA', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 562.', 16),
        ('CIENCIAS_HUMANAS', 'LENG_LIT_LING', 'LENGUAS MODERNAS, LITERATURA, LINGÜÍSTICA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 564.', 18),
        ('CIENCIAS_HUMANAS', 'PSICOLOGÍA', 'PSICOLOGÍA', 'Estudio de los procesos mentales y el comportamiento humano.', 21),
        ('CIENCIAS_HUMANAS', 'SOCIOL_TRAB_SOCIAL', 'SOCIOLOGÍA, TRABAJO SOCIAL Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 569.', 22),
        ('ECONO_ADMIN_AFINES', 'ADMINISTRACIÓN', 'ADMINISTRACIÓN', 'Núcleo de conocimiento relacionado con la gestión de organizaciones y recursos.', 1),
        ('ECONO_ADMIN_AFINES', 'CONTADURÍA_PÚBLICA', 'CONTADURÍA PÚBLICA', 'Núcleo de conocimiento relacionado con la información contable y financiera.', 2),
        ('ECONO_ADMIN_AFINES', 'ECONOMÍA', 'ECONOMÍA', 'Núcleo de conocimiento relacionado con la producción, distribución y consumo de recursos.', 3),
        ('ING_ARQ_AFINES', 'ARQUITECTURA', 'ARQUITECTURA', 'Núcleo de conocimiento relacionado con el diseño y la planificación de espacios y edificaciones.', 1),
        ('ING_ARQ_AFINES', 'ING_ADMIN_AFINES', 'INGENIERÍA ADMINISTRATIVA Y AFINES', 'Núcleo de conocimiento relacionado con la gestión de procesos y recursos de ingeniería.', 2),
        ('ING_ARQ_AFINES', 'ING_AGRIC_FOREST', 'INGENIERÍA AGRÍCOLA, FORESTAL Y AFINES', 'Núcleo de conocimiento relacionado con la ingeniería aplicada a sistemas agrícolas y forestales.', 3),
        ('ING_ARQ_AFINES', 'ING_AGROIND_ALIM', 'INGENIERÍA AGROINDUSTRIAL, ALIMENTOS Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 823.', 4),
        ('ING_ARQ_AFINES', 'ING_AGRON_PECUARIA', 'INGENIERÍA AGRONÓMICA, PECUARIA Y AFINES', 'Núcleo de conocimiento relacionado con la ingeniería aplicada a la producción agrícola y pecuaria.', 6),
        ('ING_ARQ_AFINES', 'ING_AMB_SANITARIA', 'INGENIERÍA AMBIENTAL, SANITARIA Y AFINES', 'Núcleo de conocimiento relacionado con la protección ambiental y el saneamiento.', 7),
        ('ING_ARQ_AFINES', 'ING_BIOMÉDICA_AFINES', 'INGENIERÍA BIOMÉDICA Y AFINES', 'Núcleo de conocimiento relacionado con la ingeniería aplicada a la medicina y la biología.', 8),
        ('ING_ARQ_AFINES', 'ING_CIVIL_AFINES', 'INGENIERÍA CIVIL Y AFINES', 'Núcleo de conocimiento relacionado con el diseño y construcción de infraestructura.', 9),
        ('ING_ARQ_AFINES', 'ING_MINAS_METAL', 'INGENIERÍA DE MINAS, METALURGIA Y AFINES', 'Núcleo de conocimiento relacionado con la extracción y transformación de recursos minerales.', 10),
        ('ING_ARQ_AFINES', 'ING_SIST_TELEM', 'INGENIERÍA DE SISTEMAS, TELEMÁTICA Y AFINES', 'Núcleo de conocimiento relacionado con sistemas informáticos, redes y telecomunicaciones.', 11),
        ('ING_ARQ_AFINES', 'ING_ELÉCTRICA_AFINES', 'INGENIERÍA ELÉCTRICA Y AFINES', 'Núcleo de conocimiento relacionado con la generación y utilización de energía eléctrica.', 12),
        ('ING_ARQ_AFINES', 'ING_ELECT_TELECOM', 'INGENIERÍA ELECTRÓNICA, TELECOMUNICACIONES Y AFINES', 'Núcleo de conocimiento relacionado con sistemas electrónicos y de telecomunicaciones.', 13),
        ('ING_ARQ_AFINES', 'ING_INDUSTRIAL_AFIN', 'INGENIERÍA INDUSTRIAL Y AFINES', 'Núcleo de conocimiento relacionado con la optimización de procesos y sistemas productivos.', 14),
        ('ING_ARQ_AFINES', 'ING_MECÁNICA_AFINES', 'INGENIERÍA MECÁNICA Y AFINES', 'Núcleo de conocimiento relacionado con el diseño y funcionamiento de sistemas mecánicos.', 15),
        ('ING_ARQ_AFINES', 'ING_QUÍMICA_AFINES', 'INGENIERÍA QUÍMICA Y AFINES', 'Núcleo de conocimiento relacionado con procesos químicos y transformación de materiales.', 16),
        ('ING_ARQ_AFINES', 'OTRAS_INGENIERÍAS', 'OTRAS INGENIERÍAS', 'Núcleo de conocimiento correspondiente a otros programas de ingeniería.', 17),
        ('MAT_NATURALES', 'BIOLOG_MICROBIOL', 'BIOLOGÍA, MICROBIOLOGÍA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 934.', 1),
        ('MAT_NATURALES', 'FISICA', 'FÍSICA', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 935.', 3),
        ('MAT_NATURALES', 'GEOLOG_OTROS_NAT', 'GEOLOGÍA, OTROS PROGRAMAS DE CIENCIAS NATURALES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 936.', 4),
        ('MAT_NATURALES', 'MATEM_ESTADIST', 'MATEMÁTICAS, ESTADÍSTICA Y AFINES', 'Núcleo básico de conocimiento SNIES. Equivale a core.snies_nucleo_basico 937.', 5),
        ('MAT_NATURALES', 'QUÍMICA_AFINES', 'QUÍMICA Y AFINES', 'Núcleo de conocimiento relacionado con la composición y transformación de la materia.', 7)
      ) AS v(tipo_codigo, codigo_abreviacion, nombre, descripcion, numero_orden));

-- Verificación 4: códigos o nombres activos repetidos por tipo (esperado: 0 filas).
SELECT p.tipo_parametro_id, p.codigo_abreviacion AS valor, 'CODIGO' AS repetido, COUNT(*)
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
GROUP BY 1, 2 HAVING COUNT(*) > 1
UNION ALL
SELECT p.tipo_parametro_id, p.nombre, 'NOMBRE_ACTIVO', COUNT(*)
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
WHERE p.activo
GROUP BY 1, 2 HAVING COUNT(*) > 1;

-- Verificación 5: identidad de las 8 áreas de conocimiento (esperado: 8 filas OK).
SELECT v.codigo_abreviacion, v.nombre, t.id,
       CASE WHEN t.id IS NULL THEN 'FALTA'
            WHEN t.nombre IS DISTINCT FROM v.nombre THEN 'NOMBRE_DISTINTO'
            ELSE 'OK' END AS resultado
FROM (VALUES
        ('AGRONOMÍA, VETERINARIA Y AFINES', 'Área SNIES enfocada en el estudio de la tierra, plantas y animales', 'AGRO_VET_AFINES', 1),
        ('BELLAS ARTES', 'Área SNIES enfocada en la creación y expresión artística', 'BELLAS_ARTES', 2),
        ('CIENCIAS DE LA EDUCACIÓN', 'Área SNIES enfocada en el estudio sobre la enseñanza y el aprendizaje', 'CIENCIAS_EDUCACIÓN', 3),
        ('CIENCIAS DE LA SALUD', 'Área SNIES enfocada en el estudio y promoción de la salud y bienestar', 'CIENCIAS_SALUD', 4),
        ('CIENCIAS SOCIALES Y HUMANAS', 'Área SNIES enfocada en el estudio del ser humano, la cultura y la historia', 'CIENCIAS_HUMANAS', 5),
        ('ECONOMÍA, ADMINISTRACIÓN, CONTADURÍA Y AFINES', 'Área SNIES enfocada en el estudio de negocios, capital y gestión', 'ECONO_ADMIN_AFINES', 6),
        ('INGENIERÍA, ARQUITECTURA, URBANISMO Y AFINES', 'Área SNIES enfocada en el diseño y la tecnología para transformar el entorno', 'ING_ARQ_AFINES', 7),
        ('MATEMÁTICAS Y CIENCIAS NATURALES', 'Área SNIES enfocada en el estudio de los números, la materia y los seres vivos', 'MAT_NATURALES', 8)
     ) AS v(nombre, descripcion, codigo_abreviacion, numero_orden)
LEFT JOIN parametros.tipo_parametro t ON t.codigo_abreviacion = v.codigo_abreviacion
     AND t.area_tipo_id = (SELECT id FROM parametros.area_tipo WHERE nombre = 'SNIES')
ORDER BY v.numero_orden;

-- Verificación 6: procedencia. MARCA_ISSUE_91 = creado por el cargue;
-- INACTIVADO_ISSUE_91 = nombre partido inactivado; SIN_MARCA = preexistente.
-- Esperado: 55 MARCA_ISSUE_91 donde se creó desde cero; en pruebas
-- 16 MARCA_ISSUE_91, 30 INACTIVADO_ISSUE_91 y 39 SIN_MARCA.
SELECT CASE WHEN strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0 THEN 'MARCA_ISSUE_91'
            WHEN strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') > 0 THEN 'INACTIVADO_ISSUE_91'
            ELSE 'SIN_MARCA' END AS procedencia,
       COUNT(*) AS nucleos
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
GROUP BY 1 ORDER BY 1;

-- Verificación 7: nombres o descripciones de más de 150 caracteres (esperado: 0 filas).
SELECT p.codigo_abreviacion
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
WHERE LENGTH(p.nombre) > 150 OR LENGTH(p.descripcion) > 150;
