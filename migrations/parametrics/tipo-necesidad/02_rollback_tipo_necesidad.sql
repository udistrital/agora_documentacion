SET client_encoding TO 'UTF8';
-- =============================================================================
-- Versión única del catálogo (Issue #86, consolidada con la Issue #41).
-- Lógica de validación y reversión de la Issue #86 aplicada sobre la marca
-- [Semilla: issue #41], que es la que tienen los registros ya cargados.
-- Se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen (#82, D6).
-- =============================================================================

-- =============================================================================
-- Script   : 02_rollback_tipo_necesidad.sql
-- Issue    : #86 - Reversión controlada del catálogo tipo bien/servicio.
-- Catálogo : Tipo de necesidad (TIP_NEC_COT)
-- Seguridad: solo elimina registros marcados como semilla de issue #41.
-- Nota     : nunca elimina el área compartida COTIZACIONES.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids sin llave foránea (otra base):
--   hist_det_solicitud_cotizacion.tipo_bien_servicio_id y la clasificación
--   de hist_mst_solicitud_cotizacion. No ejecutar en un ambiente donde
--   Cotizaciones ya tenga ítems o solicitudes; antes, confirmar con una
--   consulta de solo lectura en la base de Cotizaciones (ver README).
-- =============================================================================

BEGIN;

-- 1. Validar identidad y unicidad del área y del tipo.
DO $$
DECLARE
    v_area_id parametros.area_tipo.id%TYPE;
    v_tipo_id parametros.tipo_parametro.id%TYPE;
    v_area_count INTEGER;
    v_tipo_count INTEGER;
    v_param_count INTEGER;
    v RECORD;
    v_param_id parametros.parametro.id%TYPE;
BEGIN
    SELECT COUNT(*)
    INTO v_area_count
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
       OR a.codigo_abreviacion = 'COTIZACIONES';

    IF v_area_count = 0 THEN
        RAISE NOTICE 'El área COTIZACIONES no existe. No hay registros que revertir.';
        RETURN;
    ELSIF v_area_count <> 1 THEN
        RAISE EXCEPTION
            'Rollback cancelado: hay áreas duplicadas o con identidad incompatible.';
    END IF;

    SELECT a.id
    INTO v_area_id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES';

    IF v_area_id IS NULL THEN
        RAISE EXCEPTION
            'Rollback cancelado: identidad del área incompatible.';
    END IF;

    SELECT COUNT(*)
    INTO v_tipo_count
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND (
          t.codigo_abreviacion = 'TIP_NEC_COT'
          OR t.nombre = 'Tipo de necesidad'
      );

    IF v_tipo_count = 0 THEN
        RAISE NOTICE 'El tipo TIP_NEC_COT no existe. No hay registros que revertir.';
        RETURN;
    ELSIF v_tipo_count <> 1 THEN
        RAISE EXCEPTION
            'Rollback cancelado: hay tipos duplicados o con identidad incompatible.';
    END IF;

    SELECT t.id
    INTO v_tipo_id
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND t.codigo_abreviacion = 'TIP_NEC_COT'
      AND t.nombre = 'Tipo de necesidad';

    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION
            'Rollback cancelado: identidad del tipo incompatible.';
    END IF;

    -- El tipo puede ser preexistente; su marca solo se evalúa al eliminarlo.

    -- 2. Validar identidad, marca y dependencias de los tres parámetros.
    FOR v IN
        SELECT *
        FROM (VALUES
            ('BIEN', 'Bien'),
            ('SERVICIO', 'Servicio'),
            ('BIENES_SERVICIOS', 'Bienes y servicios')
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
                'Rollback cancelado: duplicados para código % o nombre %.',
                v.codigo, v.nombre;
        END IF;

        IF v_param_count = 1 THEN
            SELECT p.id
            INTO v_param_id
            FROM parametros.parametro p
            WHERE p.tipo_parametro_id = v_tipo_id
              AND p.codigo_abreviacion = v.codigo
              AND p.nombre = v.nombre;

            IF v_param_id IS NULL THEN
                RAISE EXCEPTION
                    'Rollback cancelado: identidad incompatible para %.',
                    v.codigo;
            END IF;

            -- Los parámetros preexistentes sin marca se conservan.
            -- Solo se validan dependencias de parámetros creados por issue #41.
            IF EXISTS (
                SELECT 1
                FROM parametros.parametro p
                WHERE p.id = v_param_id
                  AND strpos(
                      COALESCE(p.descripcion, ''),
                      '[Semilla: issue #41]'
                  ) > 0
            ) THEN
                IF EXISTS (
                    SELECT 1
                    FROM parametros.parametro_periodo pp
                    WHERE pp.parametro_id = v_param_id
                ) OR EXISTS (
                    SELECT 1
                    FROM parametros.parametro hijo
                    WHERE hijo.parametro_padre_id = v_param_id
                ) THEN
                    RAISE EXCEPTION
                        'Rollback cancelado: el parámetro % tiene dependencias.',
                        v.codigo;
                END IF;
            END IF;
        END IF;
    END LOOP;
END $$;

-- 3. Eliminar exclusivamente los parámetros creados por issue #41.
DELETE FROM parametros.parametro p
WHERE p.tipo_parametro_id = (
    SELECT t.id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.nombre = 'Tipo de necesidad'
      AND t.codigo_abreviacion = 'TIP_NEC_COT'
)
AND strpos(
    COALESCE(p.descripcion, ''),
    '[Semilla: issue #41]'
) > 0
AND (p.codigo_abreviacion, p.nombre) IN (
    ('BIEN', 'Bien'),
    ('SERVICIO', 'Servicio'),
    ('BIENES_SERVICIOS', 'Bienes y servicios')
);

-- 4. Eliminar el tipo solo si fue creado por issue #41 y quedó vacío.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Tipo de necesidad'
  AND t.codigo_abreviacion = 'TIP_NEC_COT'
  AND strpos(
      COALESCE(t.descripcion, ''),
      '[Semilla: issue #41]'
  ) > 0
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.parametro p
      WHERE p.tipo_parametro_id = t.id
  );

-- El área COTIZACIONES es compartida y nunca se elimina.

COMMIT;
