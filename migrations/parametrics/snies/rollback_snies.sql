SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : rollback_snies.sql
-- Proposito: Revertir insert_snies.sql.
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
-- Reversión controlada: reactiva lo inactivado por el cargue y borra solo lo
-- marcado [Semilla: issue #91]; el tipo y el área solo si tienen la marca y quedan vacíos.
-- Los núcleos sin marca (cargados por la #50) se conservan.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids sin llave foránea
--   (solicitud_cotizacion_nucleo_basico.nucleo_basico_id). No ejecutar donde ya
--   haya solicitudes con los núcleos creados; confirmarlo antes con una consulta
--   de solo lectura en esa base.
-- =============================================================================

BEGIN;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM parametros.area_tipo WHERE nombre = 'SNIES') > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varias áreas SNIES.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
        GROUP BY t.codigo_abreviacion HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay tipos SNIES repetidos.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
        GROUP BY p.tipo_parametro_id, p.codigo_abreviacion HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay códigos de núcleo SNIES repetidos.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id AND a.nombre = 'SNIES'
        WHERE strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay núcleos SNIES marcados con dependencias.';
    END IF;
END $$;

-- 1. Reactiva los nombres partidos que inactivó el cargue.
UPDATE parametros.parametro p
SET activo = TRUE,
    descripcion = replace(p.descripcion, ' [Inactivado: issue #91]', ''),
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND a.id = t.area_tipo_id AND a.nombre = 'SNIES'
  AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') > 0;

-- 2. Núcleos creados por el cargue.
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND a.id = t.area_tipo_id AND a.nombre = 'SNIES'
  AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0;

-- 3. Tipos creados por el cargue que quedaron vacíos.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE a.id = t.area_tipo_id AND a.nombre = 'SNIES'
  AND t.codigo_abreviacion IN (
        'AGRO_VET_AFINES',
        'BELLAS_ARTES',
        'CIENCIAS_EDUCACIÓN',
        'CIENCIAS_SALUD',
        'CIENCIAS_HUMANAS',
        'ECONO_ADMIN_AFINES',
        'ING_ARQ_AFINES',
        'MAT_NATURALES'
  )
  AND strpos(COALESCE(t.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id);

-- 4. Área, si la creó el cargue y quedó sin tipos.
DELETE FROM parametros.area_tipo a
WHERE a.nombre = 'SNIES'
  AND strpos(COALESCE(a.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (SELECT 1 FROM parametros.tipo_parametro t WHERE t.area_tipo_id = a.id);

COMMIT;
