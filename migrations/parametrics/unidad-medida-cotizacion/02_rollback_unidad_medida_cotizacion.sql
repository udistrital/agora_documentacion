SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_unidad_medida_cotizacion.sql
-- Issue    : #91
-- Catálogo : Unidades de Medida de Cotizaciones (UND_MED_COT)
-- Qué hace :
--   1. Valida identidad y duplicados, y cancela si alguna unidad creada por el
--      cargue tiene dependencias en parametros (periodos o hijos).
--   2. Reactiva el tipo U_COMERCIO y los valores que el cargue inactivó
--      (marca [Inactivado: issue #91]) y les quita la marca.
--   3. Elimina solo las unidades marcadas [Semilla: issue #91] y el tipo, si
--      también lo creó el cargue y queda sin valores. El área se conserva
--      porque la comparten otros catálogos.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Los módulos de Cotizaciones guardan estos ids sin llave foránea (otra
--   base). No ejecutar en un ambiente donde ya se usen; antes, confirmarlo
--   con una consulta de solo lectura en la base que los use.
-- =============================================================================

BEGIN;

-- 1. Validar identidad, duplicados y dependencias.
DO $$
DECLARE
    v_area_count integer;
    v_area_id    parametros.area_tipo.id%TYPE;
    v_tipo_count integer;
    v_tipo_id    parametros.tipo_parametro.id%TYPE;
BEGIN
    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.codigo_abreviacion = 'UM'
          AND (t.codigo_abreviacion = 'U_COMERCIO' OR t.nombre = 'UNIDAD DE COMERCIALIZACIÓN')
    ) > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos U_COMERCIO en el área UM.';
    END IF;

    SELECT COUNT(*) INTO v_area_count
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES';

    IF v_area_count > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay áreas duplicadas o con identidad incompatible.';
    END IF;

    IF v_area_count = 0 THEN
        RAISE NOTICE 'El área de Cotizaciones no existe: no hay unidades que eliminar.';
        RETURN;
    END IF;

    SELECT a.id INTO v_area_id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES';

    IF v_area_id IS NULL THEN
        RAISE EXCEPTION 'Rollback cancelado: el área encontrada no coincide con la identidad esperada.';
    END IF;

    SELECT COUNT(*) INTO v_tipo_count
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND (t.codigo_abreviacion = 'UND_MED_COT' OR t.nombre = 'Unidades de Medida');

    IF v_tipo_count > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay tipos duplicados o con identidad incompatible.';
    END IF;

    IF v_tipo_count = 0 THEN
        RAISE NOTICE 'El tipo UND_MED_COT no existe: no hay unidades que eliminar.';
        RETURN;
    END IF;

    SELECT t.id INTO v_tipo_id
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND t.codigo_abreviacion = 'UND_MED_COT'
      AND t.nombre = 'Unidades de Medida';

    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION 'Rollback cancelado: el tipo encontrado no coincide con la identidad esperada.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
        GROUP BY p.codigo_abreviacion
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay códigos repetidos en UND_MED_COT.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
          AND (
              EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
              OR EXISTS (SELECT 1 FROM parametros.parametro hijo WHERE hijo.parametro_padre_id = p.id)
          )
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: alguna unidad de UND_MED_COT tiene dependencias en parametros.';
    END IF;
END $$;

-- 2. Reactivar U_COMERCIO: primero el tipo y luego los valores que el cargue inactivó.
UPDATE parametros.tipo_parametro t
SET activo = TRUE,
    descripcion = replace(t.descripcion, ' [Inactivado: issue #91]', ''),
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.area_tipo a
WHERE a.codigo_abreviacion = 'UM'
  AND t.area_tipo_id = a.id
  AND t.codigo_abreviacion = 'U_COMERCIO'
  AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
  AND strpos(COALESCE(t.descripcion, ''), '[Inactivado: issue #91]') > 0;

UPDATE parametros.parametro p
SET activo = TRUE,
    descripcion = replace(p.descripcion, ' [Inactivado: issue #91]', ''),
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.tipo_parametro t, parametros.area_tipo a
WHERE a.codigo_abreviacion = 'UM'
  AND t.area_tipo_id = a.id
  AND t.codigo_abreviacion = 'U_COMERCIO'
  AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
  AND p.tipo_parametro_id = t.id
  AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') > 0;

-- 3. Eliminar solo las unidades creadas por el cargue.
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.codigo_abreviacion = 'UND_MED_COT'
  AND t.nombre = 'Unidades de Medida'
  AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0;

-- 4. Eliminar el tipo si lo creó el cargue y quedó sin valores.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.codigo_abreviacion = 'UND_MED_COT'
  AND t.nombre = 'Unidades de Medida'
  AND strpos(COALESCE(t.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (
      SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id
  );

-- El área no se elimina porque es compartida por otros catálogos.

COMMIT;
