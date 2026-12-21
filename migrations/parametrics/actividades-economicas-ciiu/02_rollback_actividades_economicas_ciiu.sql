SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_actividades_economicas_ciiu.sql
-- Proposito: Revertir 01_insert_actividades_economicas_ciiu.sql
-- Issue #91: reversión controlada. Solo elimina lo que creó el cargue, es decir,
--            lo marcado [Semilla: issue #91]. Los registros sin marca (por
--            ejemplo, el catálogo cargado en pruebas por la #26) se conservan.
-- Orden    : parametro -> tipo_parametro -> area_tipo
-- Seguridad: valida duplicados y dependencias en parametros antes de borrar;
--            el tipo y el área solo se borran si tienen la marca y quedan vacíos.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Proveedores y Cotizaciones guardan estos ids sin llave foránea (otras bases):
--   actividad_economica_proveedor.actividad_economica_id y
--   solicitud_cotizacion_actividad_economica.actividad_economica_id.
--   No ejecutar donde ya haya asociaciones con estos ids; confirmarlo antes con
--   una consulta de solo lectura en esas bases (ver README).
-- =============================================================================

BEGIN;

-- 1. Validaciones.
DO $$
DECLARE
    v_tipo_id parametros.tipo_parametro.id%TYPE;
BEGIN
    IF (SELECT COUNT(*) FROM parametros.area_tipo WHERE nombre = 'Información Tributaria') > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varias áreas Información Tributaria.';
    END IF;

    IF (SELECT COUNT(*) FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Información Tributaria'
          AND (t.codigo_abreviacion = 'CIIU' OR t.nombre = 'Actividades Económicas (CIIU)')) > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos CIIU.';
    END IF;

    SELECT t.id INTO v_tipo_id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Información Tributaria'
      AND t.codigo_abreviacion = 'CIIU'
      AND t.nombre = 'Actividades Económicas (CIIU)';

    IF v_tipo_id IS NULL THEN
        RAISE NOTICE 'El tipo CIIU no existe. No hay registros que revertir.';
        RETURN;
    END IF;

    IF EXISTS (
        SELECT p.codigo_abreviacion FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
        GROUP BY p.codigo_abreviacion HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay códigos CIIU repetidos.';
    END IF;

    -- Dependencias de los registros que se van a borrar (los marcados).
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay parámetros CIIU marcados con dependencias.';
    END IF;
END $$;

-- 2. Parámetros creados por el cargue.
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND a.id = t.area_tipo_id
  AND a.nombre = 'Información Tributaria'
  AND t.codigo_abreviacion = 'CIIU'
  AND t.nombre = 'Actividades Económicas (CIIU)'
  AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0;

-- 3. Tipo, solo si lo creó el cargue y quedó vacío.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE a.id = t.area_tipo_id
  AND a.nombre = 'Información Tributaria'
  AND t.codigo_abreviacion = 'CIIU'
  AND t.nombre = 'Actividades Económicas (CIIU)'
  AND strpos(COALESCE(t.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id);

-- 4. Área, solo si la creó el cargue y quedó sin tipos (puede ser compartida).
DELETE FROM parametros.area_tipo a
WHERE a.nombre = 'Información Tributaria'
  AND strpos(COALESCE(a.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (SELECT 1 FROM parametros.tipo_parametro t WHERE t.area_tipo_id = a.id);

COMMIT;
