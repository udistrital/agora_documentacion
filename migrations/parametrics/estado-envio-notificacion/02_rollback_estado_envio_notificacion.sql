SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_estado_envio_notificacion.sql
-- Issue    : #122 - Revierte 01_insert_estado_envio_notificacion.sql.
-- Catálogo : Estado de envío de la notificación (EST_ENV_NOT_COT)
--   Valores y tipo con marca de semilla #122: se eliminan.
--   El área COTIZACIONES se conserva porque la comparten otros catálogos.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids en otra base, sin llave foránea:
--   notificacion.estado_envio_id. Antes de ejecutar, confirmar allí que no se usen.
-- =============================================================================
BEGIN;
SET LOCAL lock_timeout = '5s';

DO $$
DECLARE
    c_marca_122 CONSTANT TEXT := '[Semilla: issue #122]';
    v_tipo_id    parametros.tipo_parametro.id%TYPE;
    v_n          INTEGER;
    v_eliminados INTEGER := 0;
BEGIN
    SELECT COUNT(*), MIN(t.id) INTO v_n, v_tipo_id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.nombre = 'Estado de envío de la notificación' AND t.codigo_abreviacion = 'EST_ENV_NOT_COT';
    IF v_n = 0 THEN
        RAISE NOTICE 'El tipo EST_ENV_NOT_COT no existe. No hay nada que revertir.';
        RETURN;
    ELSIF v_n > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos EST_ENV_NOT_COT.';
    END IF;

    -- 1. Los valores que se van a eliminar no pueden tener dependencias.
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND strpos(COALESCE(p.descripcion, ''), c_marca_122) > 0
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: un valor creado por la issue #122 tiene dependencias.';
    END IF;

    -- 2. Eliminar los valores creados por la issue #122.
    DELETE FROM parametros.parametro
    WHERE tipo_parametro_id = v_tipo_id
      AND strpos(COALESCE(descripcion, ''), c_marca_122) > 0;
    GET DIAGNOSTICS v_eliminados = ROW_COUNT;

    -- 3. Eliminar el tipo solo si lo creó la issue #122 y quedó vacío.
    DELETE FROM parametros.tipo_parametro t
    WHERE t.id = v_tipo_id
      AND strpos(COALESCE(t.descripcion, ''), c_marca_122) > 0
      AND NOT EXISTS (SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id);

    RAISE NOTICE 'EST_ENV_NOT_COT: % eliminados.', v_eliminados;
END $$;

COMMIT;
