SET client_encoding TO 'UTF8';
-- =============================================================================
-- Versión única del catálogo (Issue #86, consolidada con la Issue #41).
-- Lógica de validación y reversión de la Issue #86 aplicada sobre la marca
-- [Semilla: issue #41], que es la que tienen los registros ya cargados.
-- Se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen (#82, D6).
-- =============================================================================

-- =============================================================================
-- Script   : 02_rollback_estado_solicitud_cotizacion.sql
-- Issue    : #86 - Reversión controlada de estados de solicitud.
-- Catálogo : Estado de solicitud de cotización (EST_SOL_COT)
-- Seguridad: valida identidad, duplicados y dependencias antes de eliminar.
-- Nota     : conserva registros preexistentes y el área compartida.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids sin llave foránea (otra base):
--   hist_mst_solicitud_cotizacion.estado_id (obligatorio) y
--   hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id. No ejecutar en
--   un ambiente donde Cotizaciones ya tenga solicitudes; antes, confirmar con
--   una consulta de solo lectura en la base de Cotizaciones (ver README).
-- =============================================================================

BEGIN;

-- 1. Validar identidad del área, tipo y parámetros.
DO $$
DECLARE
    v_area_id parametros.area_tipo.id%TYPE;
    v_tipo_id parametros.tipo_parametro.id%TYPE;
    v_area_count INTEGER;
    v_tipo_count INTEGER;
    v_param_count INTEGER;
    v_param_id parametros.parametro.id%TYPE;
    v_param_semilla BOOLEAN;
    v RECORD;
BEGIN
    -- Validar área.
    SELECT COUNT(*)
    INTO v_area_count
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
       OR a.codigo_abreviacion = 'COTIZACIONES';

    IF v_area_count > 1 THEN
        RAISE EXCEPTION
            'Rollback cancelado: hay áreas duplicadas o con identidad incompatible.';
    END IF;

    IF v_area_count = 0 THEN
        RAISE NOTICE 'El área no existe. No hay registros que revertir.';
        RETURN;
    END IF;

    SELECT a.id
    INTO v_area_id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES';

    IF v_area_id IS NULL THEN
        RAISE EXCEPTION
            'Rollback cancelado: el área encontrada no coincide con la identidad esperada.';
    END IF;

    -- Validar tipo.
    SELECT COUNT(*)
    INTO v_tipo_count
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND (
          t.codigo_abreviacion = 'EST_SOL_COT'
          OR t.nombre = 'Estado de solicitud de cotización'
      );

    IF v_tipo_count > 1 THEN
        RAISE EXCEPTION
            'Rollback cancelado: hay tipos duplicados o con identidad incompatible.';
    END IF;

    IF v_tipo_count = 0 THEN
        RAISE NOTICE 'El tipo EST_SOL_COT no existe. No hay registros que revertir.';
        RETURN;
    END IF;

    SELECT t.id
    INTO v_tipo_id
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND t.codigo_abreviacion = 'EST_SOL_COT'
      AND t.nombre = 'Estado de solicitud de cotización';

    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION
            'Rollback cancelado: el tipo encontrado no coincide con la identidad esperada.';
    END IF;

    -- 2. Validar los nueve parámetros.
    -- Los parámetros preexistentes sin marca se conservan.
    FOR v IN
        SELECT *
        FROM (VALUES
            ('BORRADOR', 'Borrador'),
            ('PUBLICADA', 'Publicada'),
            ('ABIERTA', 'Abierta'),
            ('CERRADA', 'Cerrada'),
            ('EN_EVALUACION', 'En evaluación'),
            ('SELECCIONADA', 'Seleccionada'),
            ('VALIDADA', 'Validada'),
            ('DESIERTA', 'Desierta'),
            ('CANCELADA', 'Cancelada')
        ) AS esperados(codigo, nombre)
    LOOP
        SELECT COUNT(*)
        INTO v_param_count
        FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND (
              p.codigo_abreviacion = v.codigo
              OR p.nombre = v.nombre
          );

        IF v_param_count > 1 THEN
            RAISE EXCEPTION
                'Rollback cancelado: hay duplicados para código % o nombre %.',
                v.codigo, v.nombre;
        END IF;

        IF v_param_count = 1 THEN
            SELECT
                p.id,
                strpos(
                    COALESCE(p.descripcion, ''),
                    '[Semilla: issue #41]'
                ) > 0
            INTO v_param_id, v_param_semilla
            FROM parametros.parametro p
            WHERE p.tipo_parametro_id = v_tipo_id
              AND (
                  p.codigo_abreviacion = v.codigo
                  OR p.nombre = v.nombre
              )
              AND p.codigo_abreviacion = v.codigo
              AND p.nombre = v.nombre;

            IF v_param_id IS NULL THEN
                RAISE EXCEPTION
                    'Rollback cancelado: identidad incompatible para código % y nombre %.',
                    v.codigo, v.nombre;
            END IF;

            -- Comprobar dependencias únicamente de registros creados
            -- por la issue #41, que son los únicos que se eliminarán.
            IF v_param_semilla AND EXISTS (
                SELECT 1
                FROM parametros.parametro p
                WHERE p.id = v_param_id
                  AND (
                      EXISTS (
                          SELECT 1
                          FROM parametros.parametro_periodo pp
                          WHERE pp.parametro_id = p.id
                      )
                      OR EXISTS (
                          SELECT 1
                          FROM parametros.parametro hijo
                          WHERE hijo.parametro_padre_id = p.id
                      )
                  )
            ) THEN
                RAISE EXCEPTION
                    'Rollback cancelado: el parámetro % tiene dependencias.',
                    v.codigo;
            END IF;
        END IF;
    END LOOP;
END $$;

-- 3. Eliminar únicamente los parámetros creados por la issue #41.
-- No se eliminan parámetros preexistentes sin la marca de semilla.
DELETE FROM parametros.parametro p
WHERE p.tipo_parametro_id = (
    SELECT t.id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.nombre = 'Estado de solicitud de cotización'
      AND t.codigo_abreviacion = 'EST_SOL_COT'
)
AND strpos(
    COALESCE(p.descripcion, ''),
    '[Semilla: issue #41]'
) > 0
AND (p.codigo_abreviacion, p.nombre) IN (
    ('BORRADOR', 'Borrador'),
    ('PUBLICADA', 'Publicada'),
    ('ABIERTA', 'Abierta'),
    ('CERRADA', 'Cerrada'),
    ('EN_EVALUACION', 'En evaluación'),
    ('SELECCIONADA', 'Seleccionada'),
    ('VALIDADA', 'Validada'),
    ('DESIERTA', 'Desierta'),
    ('CANCELADA', 'Cancelada')
);

-- 4. Eliminar el tipo únicamente si fue creado por la issue #41
-- y no tiene parámetros asociados.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Estado de solicitud de cotización'
  AND t.codigo_abreviacion = 'EST_SOL_COT'
  AND strpos(
      COALESCE(t.descripcion, ''),
      '[Semilla: issue #41]'
  ) > 0
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.parametro p
      WHERE p.tipo_parametro_id = t.id
  );

-- El área no se elimina porque es compartida por otros catálogos.

COMMIT;
