SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : insert_snies.sql
-- Proposito: Cargar las áreas y núcleos básicos de conocimiento SNIES.
-- Esquema  : parametros (area_tipo -> tipo_parametro -> parametro)
-- Issue #91: alinea el SNIES con la referencia de núcleo básico que usa V1
--            (core.snies_nucleo_basico): 8 áreas y 55 núcleos. La #50 había
--            partido 15 núcleos compuestos en 30 nombres y omitido MÚSICA.
--            - Conserva los 39 núcleos que coinciden con la referencia.
--            - Crea los 15 compuestos y MÚSICA, marcados [Semilla: issue #91].
--            - Inactiva (no borra) los 30 nombres partidos si existen,
--              marcándolos [Inactivado: issue #91].
--            Donde el SNIES no existe (producción) quedan solo los 55.
--            Al final comprueba que queden exactamente los 55 activos;
--            si no, cancela todo el cargue.
-- =============================================================================
-- Idempotente: SI. Los ids se asignan por secuencia, en el orden del catálogo.

BEGIN;

-- 0. Validación de identidad: un área SNIES, y cada área de conocimiento con
--    un solo tipo cuyo nombre y código coincidan.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM parametros.area_tipo WHERE nombre = 'SNIES') > 1 THEN
        RAISE EXCEPTION 'Hay varias áreas SNIES; revise parametros.area_tipo.';
    END IF;
    IF EXISTS (
        SELECT 1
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
        JOIN parametros.tipo_parametro t
          ON t.codigo_abreviacion = v.codigo_abreviacion OR t.nombre = v.nombre
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
        GROUP BY v.codigo_abreviacion
        HAVING COUNT(*) > 1
            OR bool_or(t.codigo_abreviacion IS DISTINCT FROM v.codigo_abreviacion
                       OR t.nombre IS DISTINCT FROM v.nombre)
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad o duplicados en los tipos SNIES.';
    END IF;
END $$;

-- 1. Área SNIES.
INSERT INTO parametros.area_tipo (nombre, descripcion, codigo_abreviacion, activo,
                                  numero_orden, fecha_creacion, fecha_modificacion)
SELECT 'SNIES',
       'Clasificaciones del Sistema Nacional de Información de la Educación Superior [Semilla: issue #91]',
       'SNIES', TRUE,
       COALESCE((SELECT MAX(numero_orden) FROM parametros.area_tipo), 0) + 1,
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM parametros.area_tipo WHERE nombre = 'SNIES');

-- 2. Áreas de conocimiento (un tipo por área).
INSERT INTO parametros.tipo_parametro (nombre, descripcion, codigo_abreviacion, activo,
                                       numero_orden, fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT v.nombre, v.descripcion || ' [Semilla: issue #91]', v.codigo_abreviacion, TRUE,
       v.numero_orden, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, a.id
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
CROSS JOIN parametros.area_tipo a
WHERE a.nombre = 'SNIES'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id AND t.nombre = v.nombre
  )
ORDER BY v.numero_orden;

-- 3. Validación de núcleos: sin códigos repetidos y sin un código existente con
--    otro nombre.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
        GROUP BY p.tipo_parametro_id, p.codigo_abreviacion HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Hay códigos de núcleo SNIES repetidos.';
    END IF;
    IF EXISTS (
        SELECT 1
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
        JOIN parametros.tipo_parametro t ON t.codigo_abreviacion = v.tipo_codigo
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
        JOIN parametros.parametro p ON p.tipo_parametro_id = t.id
                                   AND p.codigo_abreviacion = v.codigo_abreviacion
        WHERE p.nombre IS DISTINCT FROM v.nombre
    ) THEN
        RAISE EXCEPTION 'Hay un núcleo SNIES con el código esperado y otro nombre.';
    END IF;
END $$;

-- 4. Los 55 núcleos básicos de la referencia. Solo inserta los que faltan.
INSERT INTO parametros.parametro (nombre, descripcion, codigo_abreviacion, activo,
                                  numero_orden, fecha_creacion, fecha_modificacion,
                                  tipo_parametro_id, parametro_padre_id)
SELECT v.nombre, v.descripcion || ' [Semilla: issue #91]', v.codigo_abreviacion, TRUE,
       v.numero_orden, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, t.id, NULL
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
JOIN parametros.tipo_parametro t ON t.codigo_abreviacion = v.tipo_codigo
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.parametro p
    WHERE p.tipo_parametro_id = t.id AND p.codigo_abreviacion = v.codigo_abreviacion
)
ORDER BY t.numero_orden, v.numero_orden;

-- 5. Inactiva los 30 nombres partidos por la #50, si existen (pruebas).
--    No se borran, para no romper ids que ya se hayan usado.
UPDATE parametros.parametro p
SET activo = FALSE,
    descripcion = COALESCE(p.descripcion, '') || ' [Inactivado: issue #91]',
    fecha_modificacion = CURRENT_TIMESTAMP
FROM (VALUES
        ('CIENCIAS_SALUD', 'OPTOMETRÍA', 'OPTOMETRÍA'),
        ('CIENCIAS_SALUD', 'OTROS_PROG_SALUD', 'OTROS PROGRAMAS DE CIENCIAS DE LA SALUD'),
        ('CIENCIAS_HUMANAS', 'ANTROPOLOGÍA', 'ANTROPOLOGÍA'),
        ('CIENCIAS_HUMANAS', 'ARTES_LIBERALES', 'ARTES LIBERALES'),
        ('CIENCIAS_HUMANAS', 'BIBLIOTECOLOGÍA', 'BIBLIOTECOLOGÍA'),
        ('CIENCIAS_HUMANAS', 'OTROS_SOC_HUMANAS', 'OTROS DE CIENCIAS SOCIALES Y HUMANAS'),
        ('CIENCIAS_HUMANAS', 'CIENCIA_POLÍTICA', 'CIENCIA POLÍTICA'),
        ('CIENCIAS_HUMANAS', 'REL_INTER', 'RELACIONES INTERNACIONALES'),
        ('CIENCIAS_HUMANAS', 'COM_SOCIAL', 'COMUNICACIÓN SOCIAL'),
        ('CIENCIAS_HUMANAS', 'PERIODISMO_AFINES', 'PERIODISMO Y AFINES'),
        ('CIENCIAS_HUMANAS', 'DEPORTES', 'DEPORTES'),
        ('CIENCIAS_HUMANAS', 'EDUCACIÓN_FÍSICA', 'EDUCACIÓN FÍSICA'),
        ('CIENCIAS_HUMANAS', 'RECREACIÓN', 'RECREACIÓN'),
        ('CIENCIAS_HUMANAS', 'FILOSOFÍA', 'FILOSOFÍA'),
        ('CIENCIAS_HUMANAS', 'TEOLOGÍA_AFINES', 'TEOLOGÍA Y AFINES'),
        ('CIENCIAS_HUMANAS', 'GEOGRAFÍA', 'GEOGRAFÍA'),
        ('CIENCIAS_HUMANAS', 'HISTORIA', 'HISTORIA'),
        ('CIENCIAS_HUMANAS', 'LENGUAS_MODERNAS', 'LENGUAS MODERNAS'),
        ('CIENCIAS_HUMANAS', 'LITERATURA', 'LITERATURA'),
        ('CIENCIAS_HUMANAS', 'LINGÜÍSTICA_AFINES', 'LINGÜÍSTICA Y AFINES'),
        ('CIENCIAS_HUMANAS', 'SOCIOLOGÍA', 'SOCIOLOGÍA'),
        ('CIENCIAS_HUMANAS', 'TRABAJO_SOCIAL_AFIN', 'TRABAJO SOCIAL Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_AGROINDUSTRIAL', 'INGENIERÍA AGROINDUSTRIAL'),
        ('ING_ARQ_AFINES', 'ALIMENTOS_AFINES', 'ALIMENTOS Y AFINES'),
        ('MAT_NATURALES', 'BIOLOGÍA', 'BIOLOGÍA'),
        ('MAT_NATURALES', 'MICROBIOLOGÍA_AFINES', 'MICROBIOLOGÍA Y AFINES'),
        ('MAT_NATURALES', 'FÍSICA_GEO_OTROS', 'FÍSICA, GEOLOGÍA Y OTROS'),
        ('MAT_NATURALES', 'PROG_CIENCIAS_NAT', 'PROGRAMAS DE CIENCIAS NATURALES'),
        ('MAT_NATURALES', 'MATEMÁTICAS', 'MATEMÁTICAS'),
        ('MAT_NATURALES', 'ESTADÍSTICA_AFINES', 'ESTADÍSTICA Y AFINES')
     ) AS v(tipo_codigo, codigo_abreviacion, nombre),
     parametros.tipo_parametro t, parametros.area_tipo a
WHERE t.codigo_abreviacion = v.tipo_codigo
  AND a.id = t.area_tipo_id AND a.nombre = 'SNIES'
  AND p.tipo_parametro_id = t.id
  AND p.codigo_abreviacion = v.codigo_abreviacion
  AND p.nombre = v.nombre
  AND p.activo
  AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') = 0;

-- 6. Comprobación final: el SNIES debe quedar con 8 áreas de conocimiento
--    activas y exactamente los 55 núcleos de la referencia activos. Si no,
--    se cancela todo el cargue (nada queda aplicado).
DO $$
DECLARE
    v_activos   integer;
    v_esperados integer;
    v_tipos     integer;
BEGIN
    SELECT COUNT(*) INTO v_tipos
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
    WHERE t.activo;

    SELECT COUNT(*) INTO v_activos
    FROM parametros.parametro p
    JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
    WHERE p.activo;

    SELECT COUNT(*) INTO v_esperados
    FROM (VALUES
        ('AGRO_VET_AFINES', 'AGRONOMÍA', 'AGRONOMÍA'),
        ('AGRO_VET_AFINES', 'MED_VETERINARIA', 'MEDICINA VETERINARIA'),
        ('AGRO_VET_AFINES', 'ZOOTECNIA', 'ZOOTECNIA'),
        ('BELLAS_ARTES', 'ART_PLA_VIS_AFINES', 'ARTES PLÁSTICAS, VISUALES Y AFINES'),
        ('BELLAS_ARTES', 'ART_REP', 'ARTES REPRESENTATIVAS'),
        ('BELLAS_ARTES', 'DISEÑO', 'DISEÑO'),
        ('BELLAS_ARTES', 'PUBLICIDAD_AFINES', 'PUBLICIDAD Y AFINES'),
        ('BELLAS_ARTES', 'OTROS_ARTES', 'OTROS PROGRAMAS ASOCIADOS A BELLAS ARTES'),
        ('BELLAS_ARTES', 'MUSICA', 'MÚSICA'),
        ('CIENCIAS_EDUCACIÓN', 'EDUCACIÓN', 'EDUCACIÓN'),
        ('CIENCIAS_SALUD', 'BACTERIOLOGÍA', 'BACTERIOLOGÍA'),
        ('CIENCIAS_SALUD', 'ENFERMERÍA', 'ENFERMERÍA'),
        ('CIENCIAS_SALUD', 'INST_QUIRÚRGICA', 'INSTRUMENTACIÓN QUIRÚRGICA'),
        ('CIENCIAS_SALUD', 'MEDICINA', 'MEDICINA'),
        ('CIENCIAS_SALUD', 'NUTRICIÓN_DIETÉTICA', 'NUTRICIÓN Y DIETÉTICA'),
        ('CIENCIAS_SALUD', 'ODONTOLOGÍA', 'ODONTOLOGÍA'),
        ('CIENCIAS_SALUD', 'OPTOM_OTROS_SALUD', 'OPTOMETRÍA, OTROS PROGRAMAS DE CIENCIAS DE LA SALUD'),
        ('CIENCIAS_SALUD', 'SALUD_PÚBLICA', 'SALUD PÚBLICA'),
        ('CIENCIAS_SALUD', 'TERAPIAS', 'TERAPIAS'),
        ('CIENCIAS_HUMANAS', 'ANTROP_ARTES_LIB', 'ANTROPOLOGÍA, ARTES LIBERALES'),
        ('CIENCIAS_HUMANAS', 'BIBLIO_OTROS_SOC', 'BIBLIOTECOLOGÍA, OTROS DE CIENCIAS SOCIALES Y HUMANAS'),
        ('CIENCIAS_HUMANAS', 'CIENC_POL_REL_INT', 'CIENCIA POLÍTICA, RELACIONES INTERNACIONALES'),
        ('CIENCIAS_HUMANAS', 'COM_SOC_PERIOD', 'COMUNICACIÓN SOCIAL, PERIODISMO Y AFINES'),
        ('CIENCIAS_HUMANAS', 'DEPOR_EDFIS_RECREA', 'DEPORTES, EDUCACIÓN FÍSICA Y RECREACIÓN'),
        ('CIENCIAS_HUMANAS', 'DERECHO_AFINES', 'DERECHO Y AFINES'),
        ('CIENCIAS_HUMANAS', 'FILOS_TEOLOG', 'FILOSOFÍA, TEOLOGÍA Y AFINES'),
        ('CIENCIAS_HUMANAS', 'FORMACIÓN_MIL_POL', 'FORMACIÓN RELACIONADA CON EL CAMPO MILITAR O POLICIAL'),
        ('CIENCIAS_HUMANAS', 'GEOGRAF_HISTORIA', 'GEOGRAFÍA, HISTORIA'),
        ('CIENCIAS_HUMANAS', 'LENG_LIT_LING', 'LENGUAS MODERNAS, LITERATURA, LINGÜÍSTICA Y AFINES'),
        ('CIENCIAS_HUMANAS', 'PSICOLOGÍA', 'PSICOLOGÍA'),
        ('CIENCIAS_HUMANAS', 'SOCIOL_TRAB_SOCIAL', 'SOCIOLOGÍA, TRABAJO SOCIAL Y AFINES'),
        ('ECONO_ADMIN_AFINES', 'ADMINISTRACIÓN', 'ADMINISTRACIÓN'),
        ('ECONO_ADMIN_AFINES', 'CONTADURÍA_PÚBLICA', 'CONTADURÍA PÚBLICA'),
        ('ECONO_ADMIN_AFINES', 'ECONOMÍA', 'ECONOMÍA'),
        ('ING_ARQ_AFINES', 'ARQUITECTURA', 'ARQUITECTURA'),
        ('ING_ARQ_AFINES', 'ING_ADMIN_AFINES', 'INGENIERÍA ADMINISTRATIVA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_AGRIC_FOREST', 'INGENIERÍA AGRÍCOLA, FORESTAL Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_AGROIND_ALIM', 'INGENIERÍA AGROINDUSTRIAL, ALIMENTOS Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_AGRON_PECUARIA', 'INGENIERÍA AGRONÓMICA, PECUARIA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_AMB_SANITARIA', 'INGENIERÍA AMBIENTAL, SANITARIA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_BIOMÉDICA_AFINES', 'INGENIERÍA BIOMÉDICA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_CIVIL_AFINES', 'INGENIERÍA CIVIL Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_MINAS_METAL', 'INGENIERÍA DE MINAS, METALURGIA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_SIST_TELEM', 'INGENIERÍA DE SISTEMAS, TELEMÁTICA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_ELÉCTRICA_AFINES', 'INGENIERÍA ELÉCTRICA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_ELECT_TELECOM', 'INGENIERÍA ELECTRÓNICA, TELECOMUNICACIONES Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_INDUSTRIAL_AFIN', 'INGENIERÍA INDUSTRIAL Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_MECÁNICA_AFINES', 'INGENIERÍA MECÁNICA Y AFINES'),
        ('ING_ARQ_AFINES', 'ING_QUÍMICA_AFINES', 'INGENIERÍA QUÍMICA Y AFINES'),
        ('ING_ARQ_AFINES', 'OTRAS_INGENIERÍAS', 'OTRAS INGENIERÍAS'),
        ('MAT_NATURALES', 'BIOLOG_MICROBIOL', 'BIOLOGÍA, MICROBIOLOGÍA Y AFINES'),
        ('MAT_NATURALES', 'FISICA', 'FÍSICA'),
        ('MAT_NATURALES', 'GEOLOG_OTROS_NAT', 'GEOLOGÍA, OTROS PROGRAMAS DE CIENCIAS NATURALES'),
        ('MAT_NATURALES', 'MATEM_ESTADIST', 'MATEMÁTICAS, ESTADÍSTICA Y AFINES'),
        ('MAT_NATURALES', 'QUÍMICA_AFINES', 'QUÍMICA Y AFINES')
         ) AS v(tipo_codigo, codigo_abreviacion, nombre)
    JOIN parametros.tipo_parametro t ON t.codigo_abreviacion = v.tipo_codigo
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
    JOIN parametros.parametro p ON p.tipo_parametro_id = t.id
                               AND p.codigo_abreviacion = v.codigo_abreviacion
                               AND p.nombre = v.nombre
                               AND p.activo;

    IF v_tipos <> 8 OR v_activos <> 55 OR v_esperados <> 55 THEN
        RAISE EXCEPTION 'Cargue cancelado: quedarían % áreas de conocimiento activas y % núcleos activos, de ellos % de la referencia (se esperan 8, 55 y 55). No se aplicó ningún cambio.',
            v_tipos, v_activos, v_esperados;
    END IF;
    RAISE NOTICE 'Comprobación final OK: 8 áreas de conocimiento y 55 núcleos activos de la referencia.';
END $$;

COMMIT;
