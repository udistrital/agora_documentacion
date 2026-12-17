SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_estado_solicitud_cotizacion.sql
-- Issue    : #91 - Revierte 01_insert_estado_solicitud_cotizacion.sql.
-- Catálogo : Estado de solicitud de cotización (EST_SOL_COT)
--   Estados con marca #41: recuperan código, nombre, descripción y orden
--     anteriores, y se reactivan ABIERTA y CERRADA. Conservan su id.
--   Estados y tipo con marca #91: se eliminan.
--   El área COTIZACIONES se conserva porque la comparten otros catálogos.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids sin llave foránea (otra base):
--   hist_mst_solicitud_cotizacion.estado_id y
--   hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id. Antes de
--   ejecutar, confirmar allí que no se usen los estados creados (ver README).
-- =============================================================================
BEGIN;
SET LOCAL lock_timeout = '5s';

DO $$
DECLARE
    c_marca_41 CONSTANT TEXT := '[Semilla: issue #41]';
    c_marca_91 CONSTANT TEXT := '[Semilla: issue #91]';
    v_tipo_id  parametros.tipo_parametro.id%TYPE;
    v_n            INTEGER;
    v_restaurados  INTEGER := 0;
    v_eliminados   INTEGER := 0;
    v RECORD;
BEGIN
    SELECT COUNT(*), MIN(t.id) INTO v_n, v_tipo_id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.nombre = 'Estado de solicitud de cotización' AND t.codigo_abreviacion = 'EST_SOL_COT';
    IF v_n = 0 THEN
        RAISE NOTICE 'El tipo EST_SOL_COT no existe. No hay nada que revertir.';
        RETURN;
    ELSIF v_n > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos EST_SOL_COT.';
    END IF;

    -- 1. Los estados que se van a eliminar no pueden tener dependencias.
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND strpos(COALESCE(p.descripcion, ''), c_marca_91) > 0
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: un estado creado por la issue #91 tiene dependencias.';
    END IF;

    -- 2. Restaurar los estados de la issue #41.
    FOR v IN
        SELECT * FROM (VALUES
            ('BORRADOR_COT',       'BORRADOR',      'Borrador',      'Solicitud en preparación, aún no publicada. Hipótesis del modelo #32.', 1),
            ('ENVIADA_PROV_COT',   'PUBLICADA',     'Publicada',     'Solicitud procesada y publicada para consulta. Hipótesis del modelo #32.', 2),
            ('ABIERTA',            'ABIERTA',       'Abierta',       'Solicitud abierta para recibir ofertas. Hipótesis #32.', 3),
            ('CERRADA',            'CERRADA',       'Cerrada',       'Finalizó el periodo de recepción. Hipótesis del modelo #32.', 4),
            ('EN_EVALUACION_COT',  'EN_EVALUACION', 'En evaluación', 'Solicitud en etapa de evaluación de ofertas. Hipótesis del modelo #32.', 5),
            ('APROBACION_ORD_COT', 'SELECCIONADA',  'Seleccionada',  'Existe una oferta seleccionada por el solicitante. Hipótesis del modelo #32.', 6),
            ('ADJUDICADA_COT',     'VALIDADA',      'Validada',      'Selección validada por el ordenador del gasto. Hipótesis del modelo #32.', 7),
            ('DESIERTA_COT',       'DESIERTA',      'Desierta',      'Proceso sin selección de oferta. Hipótesis del modelo #32.', 8),
            ('CANCELADA_COT',      'CANCELADA',     'Cancelada',     'Solicitud cancelada de acuerdo con reglas de negocio. Hipótesis del modelo #32.', 9)
        ) AS e(codigo_actual, codigo, nombre, descripcion, orden)
    LOOP
        UPDATE parametros.parametro p
        SET codigo_abreviacion = v.codigo, nombre = v.nombre,
            descripcion = v.descripcion || ' ' || c_marca_41,
            numero_orden = v.orden, activo = TRUE, fecha_modificacion = CURRENT_TIMESTAMP
        WHERE p.tipo_parametro_id = v_tipo_id
          AND p.codigo_abreviacion = v.codigo_actual
          AND strpos(COALESCE(p.descripcion, ''), c_marca_41) > 0
          AND (p.codigo_abreviacion <> v.codigo OR NOT p.activo);
        GET DIAGNOSTICS v_n = ROW_COUNT;
        v_restaurados := v_restaurados + v_n;
    END LOOP;

    -- 3. Eliminar lo creado por la issue #91.
    DELETE FROM parametros.parametro
    WHERE tipo_parametro_id = v_tipo_id
      AND strpos(COALESCE(descripcion, ''), c_marca_91) > 0;
    GET DIAGNOSTICS v_eliminados = ROW_COUNT;

    DELETE FROM parametros.tipo_parametro t
    WHERE t.id = v_tipo_id
      AND strpos(COALESCE(t.descripcion, ''), c_marca_91) > 0
      AND NOT EXISTS (SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id);

    RAISE NOTICE 'EST_SOL_COT: % restaurados, % eliminados.', v_restaurados, v_eliminados;
END $$;

COMMIT;
