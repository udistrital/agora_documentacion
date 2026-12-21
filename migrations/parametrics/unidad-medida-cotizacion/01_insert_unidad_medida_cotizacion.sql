SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 01_insert_unidad_medida_cotizacion.sql
-- Issue    : #91 - Validación de los catálogos paramétricos de Cotizaciones
-- Catálogo : Unidades de Medida de Cotizaciones
-- Código   : UND_MED_COT
-- Área     : Gestión de Cotizaciones (COTIZACIONES)
-- Fuente   : las 43 unidades de la plantilla de ítems entregada al equipo
--            (hoja "parámetros unidad"), que son las mismas 43 de agora.unidad
--            de Ágora V1, con los mismos nombres. Decisión del líder técnico
--            del 21 de diciembre de 2026: el catálogo es propio de Ágora y va
--            en el área de Cotizaciones, no en el área transversal UM.
-- Motor    : PostgreSQL | Esquema: parametros
-- Orden    : area_tipo -> tipo_parametro -> parametro
-- Idempotente: sí; identifica registros por código de abreviación y nombre.
-- Qué hace :
--   - Crea el tipo UND_MED_COT y sus 43 unidades, marcadas [Semilla: issue #91].
--     El orden (numero_orden) es el id de V1 más uno, para facilitar la
--     migración: NO APLICA (id 0 en V1) queda con orden 1.
--   - Códigos: el nombre sin tildes, con guion bajo; la Ñ se escribe NI (AÑOS = ANIOS).
--   - Inactiva (no borra) el tipo U_COMERCIO del área UM y sus valores, si
--     existen, marcándolos [Inactivado: issue #91]. Ese tipo lo creó la #50 en
--     el área transversal; en producción no existe y no hay nada que inactivar.
--   - Al final comprueba que queden exactamente las 43 unidades activas y
--     ningún valor activo de U_COMERCIO; si no, cancela todo el cargue.
-- =============================================================================
BEGIN;

-- Validación preventiva de identidad del área.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.area_tipo a
        WHERE (a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion IS DISTINCT FROM 'COTIZACIONES')
           OR (a.codigo_abreviacion = 'COTIZACIONES' AND a.nombre IS DISTINCT FROM 'Gestión de Cotizaciones')
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Cotizaciones', 'COTIZACIONES';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.area_tipo a
        WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES'
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varias filas para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Cotizaciones', 'COTIZACIONES';
    END IF;
END $$;

-- 1. Área dedicada. Se reutiliza si ya existe por nombre o código.
INSERT INTO parametros.area_tipo
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion)
SELECT 'Gestión de Cotizaciones',
       'Catálogos exclusivos o diferenciados del módulo de Cotizaciones. [Semilla: issue #91]',
       'COTIZACIONES',
       TRUE,
       COALESCE((SELECT MAX(numero_orden) FROM parametros.area_tipo), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES'
);

-- Validación preventiva de identidad del tipo y de U_COMERCIO.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (
              (t.codigo_abreviacion = 'UND_MED_COT' AND t.nombre IS DISTINCT FROM 'Unidades de Medida')
              OR
              (t.nombre = 'Unidades de Medida' AND t.codigo_abreviacion IS DISTINCT FROM 'UND_MED_COT')
          )
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el tipo %, código % en el área %.',
            'Unidades de Medida', 'UND_MED_COT', 'Gestión de Cotizaciones';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (t.codigo_abreviacion = 'UND_MED_COT' OR t.nombre = 'Unidades de Medida')
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos con el nombre % o código % en el área %.',
            'Unidades de Medida', 'UND_MED_COT', 'Gestión de Cotizaciones';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.codigo_abreviacion = 'UM'
          AND (t.codigo_abreviacion = 'U_COMERCIO' OR t.nombre = 'UNIDAD DE COMERCIALIZACIÓN')
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos U_COMERCIO en el área UM; revise antes de inactivar.';
    END IF;
END $$;

-- 2. Tipo de parámetro propio de este catálogo.
INSERT INTO parametros.tipo_parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT 'Unidades de Medida',
       'Unidades de medida de los ítems de las solicitudes de cotización de Ágora. [Semilla: issue #91]',
       'UND_MED_COT',
       TRUE,
       COALESCE((SELECT MAX(t.numero_orden)
                 FROM parametros.tipo_parametro t
                 WHERE t.area_tipo_id = a.id), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       a.id
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id
        AND (t.codigo_abreviacion = 'UND_MED_COT'
             OR t.nombre = 'Unidades de Medida')
  );

-- 3. Valores: solo se insertan los que aún no existen en este tipo,
--    en el orden del listado (los ids quedan en ese mismo orden).
INSERT INTO parametros.parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
SELECT v.nombre,
       'Unidad de medida ' || v.nombre || '. [Semilla: issue #91]',
       v.codigo_abreviacion,
       TRUE,
       v.numero_orden,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       t.id,
       NULL
FROM (VALUES
    ('NO_APLICA', 'NO APLICA', 1),
    ('METRO', 'METRO', 2),
    ('KILOMETRO', 'KILOMETRO', 3),
    ('CENTIMETRO', 'CENTIMETRO', 4),
    ('KILOGRAMO', 'KILOGRAMO', 5),
    ('GRAMO', 'GRAMO', 6),
    ('DIAS', 'DIAS', 7),
    ('MESES', 'MESES', 8),
    ('ANIOS', 'AÑOS', 9),
    ('SEGUNDOS', 'SEGUNDOS', 10),
    ('MINUTOS', 'MINUTOS', 11),
    ('HORAS', 'HORAS', 12),
    ('LITRO', 'LITRO', 13),
    ('UNIDAD', 'UNIDAD', 14),
    ('CENTILITRO', 'CENTILITRO', 15),
    ('MILILITRO', 'MILILITRO', 16),
    ('KILOMETRO_CUADRADO', 'KILÓMETRO CUADRADO', 17),
    ('HECTOMETRO_CUADRADO', 'HECTÓMETRO CUADRADO', 18),
    ('DECAMETRO_CUADRADO', 'DECÁMETRO CUADRADO', 19),
    ('METRO_CUADRADO', 'METRO CUADRADO', 20),
    ('DECIMETRO_CUADRADO', 'DECÍMETRO CUADRADO', 21),
    ('CENTIMETRO_CUADRADO', 'CENTÍMETRO CUADRADO', 22),
    ('MILIMETRO_CUADRADO', 'MILÍMETRO CUADRADO', 23),
    ('KILOMETRO_CUBICO', 'KILÓMETRO CÚBICO', 24),
    ('HECTOMETRO_CUBICO', 'HECTÓMETRO CÚBICO', 25),
    ('DECAMETRO_CUBICO', 'DECÁMETRO CÚBICO', 26),
    ('METRO_CUBICO', 'METRO CÚBICO', 27),
    ('DECIMETRO_CUBICO', 'DECÍMETRO CÚBICO', 28),
    ('CENTIMETRO_CUBICO', 'CENTÍMETRO CÚBICO', 29),
    ('MILIMETRO_CUBICO', 'MILÍMETRO CÚBICO', 30),
    ('HECTOMETRO', 'HECTÓMETRO', 31),
    ('DECAMETRO', 'DECÁMETRO', 32),
    ('DECIMETRO', 'DECÍMETRO', 33),
    ('MILIMETRO', 'MILÍMETRO', 34),
    ('HECTOGRAMO', 'HECTOGRAMO', 35),
    ('DECAGRAMO', 'DECAGRAMO', 36),
    ('DECIGRAMO', 'DECIGRAMO', 37),
    ('CENTIGRAMO', 'CENTIGRAMO', 38),
    ('MILIGRAMO', 'MILIGRAMO', 39),
    ('KILOLITRO', 'KILOLITRO', 40),
    ('HECTOLITRO', 'HECTOLITRO', 41),
    ('DECALITRO', 'DECALITRO', 42),
    ('DECILITRO', 'DECILITRO', 43)
) AS v(codigo_abreviacion, nombre, numero_orden)
JOIN parametros.area_tipo a
  ON a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES'
JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id
 AND t.codigo_abreviacion = 'UND_MED_COT'
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.parametro p
    WHERE p.tipo_parametro_id = t.id
      AND (p.codigo_abreviacion = v.codigo_abreviacion OR p.nombre = v.nombre)
)
ORDER BY v.numero_orden;

-- 4. Inactivar los valores de U_COMERCIO (área UM), si existen. No se borran,
--    para no romper ids que ya se hayan usado.
UPDATE parametros.parametro p
SET activo = FALSE,
    descripcion = COALESCE(p.descripcion, '') || ' [Inactivado: issue #91]',
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.tipo_parametro t, parametros.area_tipo a
WHERE a.codigo_abreviacion = 'UM'
  AND t.area_tipo_id = a.id
  AND t.codigo_abreviacion = 'U_COMERCIO'
  AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
  AND p.tipo_parametro_id = t.id
  AND p.activo
  AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') = 0;

-- 5. Inactivar el tipo U_COMERCIO, si existe.
UPDATE parametros.tipo_parametro t
SET activo = FALSE,
    descripcion = COALESCE(t.descripcion, '') || ' [Inactivado: issue #91]',
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.area_tipo a
WHERE a.codigo_abreviacion = 'UM'
  AND t.area_tipo_id = a.id
  AND t.codigo_abreviacion = 'U_COMERCIO'
  AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
  AND t.activo
  AND strpos(COALESCE(t.descripcion, ''), '[Inactivado: issue #91]') = 0;

-- 6. Comprobación final. UND_MED_COT debe quedar activo y con exactamente las
--    43 unidades activas (código, nombre y orden), y U_COMERCIO sin valores
--    activos ni tipo activo. Si no, se cancela todo el cargue.
DO $$
DECLARE
    v_tipo        integer;
    v_activos     integer;
    v_esperados   integer;
    v_comercio    integer;
BEGIN
    SELECT COUNT(*) INTO v_tipo
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.codigo_abreviacion = 'UND_MED_COT'
      AND t.activo;

    SELECT COUNT(*) INTO v_activos
    FROM parametros.parametro p
    JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.codigo_abreviacion = 'UND_MED_COT'
      AND p.activo;

    SELECT COUNT(*) INTO v_esperados
    FROM (VALUES
    ('NO_APLICA', 'NO APLICA', 1),
    ('METRO', 'METRO', 2),
    ('KILOMETRO', 'KILOMETRO', 3),
    ('CENTIMETRO', 'CENTIMETRO', 4),
    ('KILOGRAMO', 'KILOGRAMO', 5),
    ('GRAMO', 'GRAMO', 6),
    ('DIAS', 'DIAS', 7),
    ('MESES', 'MESES', 8),
    ('ANIOS', 'AÑOS', 9),
    ('SEGUNDOS', 'SEGUNDOS', 10),
    ('MINUTOS', 'MINUTOS', 11),
    ('HORAS', 'HORAS', 12),
    ('LITRO', 'LITRO', 13),
    ('UNIDAD', 'UNIDAD', 14),
    ('CENTILITRO', 'CENTILITRO', 15),
    ('MILILITRO', 'MILILITRO', 16),
    ('KILOMETRO_CUADRADO', 'KILÓMETRO CUADRADO', 17),
    ('HECTOMETRO_CUADRADO', 'HECTÓMETRO CUADRADO', 18),
    ('DECAMETRO_CUADRADO', 'DECÁMETRO CUADRADO', 19),
    ('METRO_CUADRADO', 'METRO CUADRADO', 20),
    ('DECIMETRO_CUADRADO', 'DECÍMETRO CUADRADO', 21),
    ('CENTIMETRO_CUADRADO', 'CENTÍMETRO CUADRADO', 22),
    ('MILIMETRO_CUADRADO', 'MILÍMETRO CUADRADO', 23),
    ('KILOMETRO_CUBICO', 'KILÓMETRO CÚBICO', 24),
    ('HECTOMETRO_CUBICO', 'HECTÓMETRO CÚBICO', 25),
    ('DECAMETRO_CUBICO', 'DECÁMETRO CÚBICO', 26),
    ('METRO_CUBICO', 'METRO CÚBICO', 27),
    ('DECIMETRO_CUBICO', 'DECÍMETRO CÚBICO', 28),
    ('CENTIMETRO_CUBICO', 'CENTÍMETRO CÚBICO', 29),
    ('MILIMETRO_CUBICO', 'MILÍMETRO CÚBICO', 30),
    ('HECTOMETRO', 'HECTÓMETRO', 31),
    ('DECAMETRO', 'DECÁMETRO', 32),
    ('DECIMETRO', 'DECÍMETRO', 33),
    ('MILIMETRO', 'MILÍMETRO', 34),
    ('HECTOGRAMO', 'HECTOGRAMO', 35),
    ('DECAGRAMO', 'DECAGRAMO', 36),
    ('DECIGRAMO', 'DECIGRAMO', 37),
    ('CENTIGRAMO', 'CENTIGRAMO', 38),
    ('MILIGRAMO', 'MILIGRAMO', 39),
    ('KILOLITRO', 'KILOLITRO', 40),
    ('HECTOLITRO', 'HECTOLITRO', 41),
    ('DECALITRO', 'DECALITRO', 42),
    ('DECILITRO', 'DECILITRO', 43)
    ) AS v(codigo_abreviacion, nombre, numero_orden)
    JOIN parametros.area_tipo a
      ON a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES'
    JOIN parametros.tipo_parametro t
      ON t.area_tipo_id = a.id AND t.codigo_abreviacion = 'UND_MED_COT'
    JOIN parametros.parametro p
      ON p.tipo_parametro_id = t.id
     AND p.codigo_abreviacion = v.codigo_abreviacion
     AND p.nombre = v.nombre
     AND p.numero_orden = v.numero_orden
     AND p.activo;

    SELECT COUNT(*) INTO v_comercio
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    LEFT JOIN parametros.parametro p ON p.tipo_parametro_id = t.id AND p.activo
    WHERE a.codigo_abreviacion = 'UM'
      AND t.codigo_abreviacion = 'U_COMERCIO'
      AND (t.activo OR p.id IS NOT NULL);

    IF v_tipo <> 1 OR v_activos <> 43 OR v_esperados <> 43 OR v_comercio <> 0 THEN
        RAISE EXCEPTION 'Cargue cancelado: quedarían % tipos UND_MED_COT activos, % unidades activas, de ellas % esperadas, y % registros activos de U_COMERCIO (se esperan 1, 43, 43 y 0). No se aplicó ningún cambio.',
            v_tipo, v_activos, v_esperados, v_comercio;
    END IF;
    RAISE NOTICE 'Comprobación final OK: UND_MED_COT con las 43 unidades activas y U_COMERCIO inactivo o inexistente.';
END $$;

COMMIT;
