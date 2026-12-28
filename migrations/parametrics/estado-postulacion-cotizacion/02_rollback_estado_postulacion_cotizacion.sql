SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_estado_postulacion_cotizacion.sql
-- Issue    : #122 - Revierte 01_insert_estado_postulacion_cotizacion.sql.
-- Catálogo : Estado de postulación del proveedor (EST_POST_COT)
--   Estados y tipo con marca de semilla #122: se eliminan.
--   Valores de la issue #41 inactivados por la #122: se reactivan con su
--     descripción e id anteriores.
--   El área COTIZACIONES se conserva porque la comparten otros catálogos.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids sin llave foránea (otra base):
--   hist_mst_cotizacion.estado_id y
--   hist_mst_cotizacion_estado_hist.estado_hist_id. Antes de ejecutar,
--   confirmar allí que no se usen los estados creados (ver README).
-- =============================================================================
BEGIN;
SET LOCAL lock_timeout = '5s';

DO $$
DECLARE
    c_marca_41  CONSTANT TEXT := '[Semilla: issue #41]';
    c_marca_122 CONSTANT TEXT := '[Semilla: issue #122]';
    c_inactivo  CONSTANT TEXT := '[Inactivado: issue #122]';
    v_tipo_id  parametros.tipo_parametro.id%TYPE;
    v_n            INTEGER;
    v_reactivados  INTEGER := 0;
    v_eliminados   INTEGER := 0;
BEGIN
    SELECT COUNT(*), MIN(t.id) INTO v_n, v_tipo_id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.nombre = 'Estado de postulación del proveedor' AND t.codigo_abreviacion = 'EST_POST_COT';
    IF v_n = 0 THEN
        RAISE NOTICE 'El tipo EST_POST_COT no existe. No hay nada que revertir.';
        RETURN;
    ELSIF v_n > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos EST_POST_COT.';
    END IF;

    -- 1. Los estados que se van a eliminar no pueden tener dependencias.
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND strpos(COALESCE(p.descripcion, ''), c_marca_122) > 0
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: un estado creado por la issue #122 tiene dependencias.';
    END IF;

    -- 2. Reactivar los valores de la issue #41 que inactivó el cargue.
    UPDATE parametros.parametro
    SET activo = TRUE, descripcion = replace(descripcion, ' ' || c_inactivo, ''),
        fecha_modificacion = CURRENT_TIMESTAMP
    WHERE tipo_parametro_id = v_tipo_id
      AND strpos(COALESCE(descripcion, ''), c_inactivo) > 0
      AND strpos(descripcion, c_marca_41) > 0;
    GET DIAGNOSTICS v_reactivados = ROW_COUNT;

    -- 3. Eliminar lo creado por la issue #122.
    DELETE FROM parametros.parametro
    WHERE tipo_parametro_id = v_tipo_id
      AND strpos(COALESCE(descripcion, ''), c_marca_122) > 0;
    GET DIAGNOSTICS v_eliminados = ROW_COUNT;

    -- 4. Tipo: se elimina si lo creó la #122; si es de la #41, recupera su descripción.
    DELETE FROM parametros.tipo_parametro t
    WHERE t.id = v_tipo_id
      AND strpos(COALESCE(t.descripcion, ''), c_marca_122) > 0
      AND NOT EXISTS (SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id);

    UPDATE parametros.tipo_parametro
    SET descripcion = 'Estados propuestos de postulación; validar con diagrama #34. ' || c_marca_41,
        fecha_modificacion = CURRENT_TIMESTAMP
    WHERE id = v_tipo_id
      AND descripcion = 'Estados de la postulación según la máquina de estados aprobada. ' || c_marca_41;

    RAISE NOTICE 'EST_POST_COT: % reactivados, % eliminados.', v_reactivados, v_eliminados;
END $$;

COMMIT;
