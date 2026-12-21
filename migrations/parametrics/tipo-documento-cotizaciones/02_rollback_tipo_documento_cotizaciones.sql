SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_tipo_documento_cotizaciones.sql
-- Issue    : #41; ajustado en la #91 para controlar dependencias.
-- Catálogo : Tipo de documento de Cotizaciones (TIP_DOC_COT)
-- Seguridad: valida identidad, duplicados y dependencias antes de eliminar.
-- Nota     : solo elimina lo marcado [Semilla: issue #41]; conserva el área.
-- Issue #91: primero reactiva lo que el cargue inactivó ([Inactivado: issue #91]),
--            y luego elimina lo marcado [Semilla: issue #41].
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids sin llave foránea (otra base):
--   documento.tipo_documento_id y documento_requerido.tipo_documento_id.
--   No ejecutar en un ambiente donde ya se usen; antes, confirmarlo con
--   una consulta de solo lectura en la base que los use.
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
          t.codigo_abreviacion = 'TIP_DOC_COT'
          OR t.nombre = 'Tipo de documento de Cotizaciones'
      );

    IF v_tipo_count > 1 THEN
        RAISE EXCEPTION
            'Rollback cancelado: hay tipos duplicados o con identidad incompatible.';
    END IF;

    IF v_tipo_count = 0 THEN
        RAISE NOTICE 'El tipo TIP_DOC_COT no existe. No hay registros que revertir.';
        RETURN;
    END IF;

    SELECT t.id
    INTO v_tipo_id
    FROM parametros.tipo_parametro t
    WHERE t.area_tipo_id = v_area_id
      AND t.codigo_abreviacion = 'TIP_DOC_COT'
      AND t.nombre = 'Tipo de documento de Cotizaciones';

    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION
            'Rollback cancelado: el tipo encontrado no coincide con la identidad esperada.';
    END IF;

    -- 2. Validar los parámetros.
    -- Los parámetros preexistentes sin marca se conservan.
    FOR v IN
        SELECT *
        FROM (VALUES
            ('ESTUDIOS_PREVIOS', 'Estudios previos'),
            ('ANEXO_TECNICO', 'Anexo técnico'),
            ('CDP', 'Certificado de disponibilidad presupuestal (CDP)'),
            ('DOC_INFOR', 'Documentación informativa'),
            ('DOC_REQ', 'Documentación requerida'),
            ('DOC_COMP', 'Documentación complementaria')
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

-- 3. Issue #91: reactivar los tipos fijos que inactivó el cargue.
UPDATE parametros.parametro p
SET activo = TRUE,
    descripcion = replace(p.descripcion, ' [Inactivado: issue #91]', ''),
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Tipo de documento de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
  AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') > 0;

-- 4. Eliminar únicamente los parámetros creados por la issue #41.
-- No se eliminan parámetros preexistentes sin la marca de semilla.
DELETE FROM parametros.parametro p
WHERE p.tipo_parametro_id = (
    SELECT t.id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.nombre = 'Tipo de documento de Cotizaciones'
      AND t.codigo_abreviacion = 'TIP_DOC_COT'
)
AND strpos(
    COALESCE(p.descripcion, ''),
    '[Semilla: issue #41]'
) > 0
AND (p.codigo_abreviacion, p.nombre) IN (
    ('ESTUDIOS_PREVIOS', 'Estudios previos'),
    ('ANEXO_TECNICO', 'Anexo técnico'),
    ('CDP', 'Certificado de disponibilidad presupuestal (CDP)'),
    ('DOC_INFOR', 'Documentación informativa'),
    ('DOC_REQ', 'Documentación requerida'),
    ('DOC_COMP', 'Documentación complementaria')
);

-- 5. Eliminar el tipo únicamente si fue creado por la issue #41
-- y no tiene parámetros asociados.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Tipo de documento de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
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
