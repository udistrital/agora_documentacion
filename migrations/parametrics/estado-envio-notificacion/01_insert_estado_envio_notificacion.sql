SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 01_insert_estado_envio_notificacion.sql
-- Issue    : #122 - Estado de envío de la notificación al proveedor.
-- Catálogo : Estado de envío de la notificación (EST_ENV_NOT_COT)
-- Campo    : cotizaciones.notificacion.estado_envio_id (obligatorio, sin llave foránea).
-- Resultado: 4 valores activos. El catálogo es nuevo en todos los ambientes.
--   Crea el área COTIZACIONES si falta (producción).
-- Motor    : PostgreSQL | Esquema: parametros
-- Repetible: una segunda ejecución no cambia nada.
-- Seguridad: no fija ids. Si encuentra duplicados o datos inesperados, se
--   detiene y revierte toda la transacción.
-- =============================================================================
BEGIN;
SET LOCAL lock_timeout = '5s';

DO $$
DECLARE
    c_marca_41  CONSTANT TEXT := '[Semilla: issue #41]';
    c_marca_122 CONSTANT TEXT := '[Semilla: issue #122]';
    v_area_id  parametros.area_tipo.id%TYPE;
    v_tipo_id  parametros.tipo_parametro.id%TYPE;
    v_n        INTEGER;
    v_creados  INTEGER := 0;
    v RECORD;
BEGIN
    -- 1. Área: se reutiliza si existe con la identidad exacta.
    SELECT COUNT(*) INTO v_n FROM parametros.area_tipo
    WHERE nombre = 'Gestión de Cotizaciones' OR codigo_abreviacion = 'COTIZACIONES';
    IF v_n > 1 THEN
        RAISE EXCEPTION 'Hay varias filas para el área COTIZACIONES.';
    ELSIF v_n = 0 THEN
        INSERT INTO parametros.area_tipo
            (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
             fecha_creacion, fecha_modificacion)
        VALUES ('Gestión de Cotizaciones',
                'Catálogos exclusivos o diferenciados del módulo de Cotizaciones. ' || c_marca_41,
                'COTIZACIONES', TRUE,
                COALESCE((SELECT MAX(numero_orden) FROM parametros.area_tipo), 0) + 1,
                CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);
    END IF;
    SELECT id INTO v_area_id FROM parametros.area_tipo
    WHERE nombre = 'Gestión de Cotizaciones' AND codigo_abreviacion = 'COTIZACIONES';
    IF v_area_id IS NULL THEN
        RAISE EXCEPTION 'El área COTIZACIONES existe con otro nombre o código.';
    END IF;

    -- 2. Tipo: se reutiliza si existe con la identidad exacta.
    SELECT COUNT(*) INTO v_n FROM parametros.tipo_parametro
    WHERE area_tipo_id = v_area_id
      AND (codigo_abreviacion = 'EST_ENV_NOT_COT' OR nombre = 'Estado de envío de la notificación');
    IF v_n > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos EST_ENV_NOT_COT en el área COTIZACIONES.';
    ELSIF v_n = 0 THEN
        INSERT INTO parametros.tipo_parametro
            (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
             fecha_creacion, fecha_modificacion, area_tipo_id)
        VALUES ('Estado de envío de la notificación',
                'Resultado del envío de la notificación al proveedor. ' || c_marca_122,
                'EST_ENV_NOT_COT', TRUE,
                COALESCE((SELECT MAX(numero_orden) FROM parametros.tipo_parametro
                          WHERE area_tipo_id = v_area_id), 0) + 1,
                CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_area_id);
    END IF;
    SELECT id INTO v_tipo_id FROM parametros.tipo_parametro
    WHERE area_tipo_id = v_area_id AND activo
      AND codigo_abreviacion = 'EST_ENV_NOT_COT' AND nombre = 'Estado de envío de la notificación';
    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION 'El tipo EST_ENV_NOT_COT existe con otro nombre o código, o está inactivo.';
    END IF;

    -- 3. Valores: crea los que faltan. Los existentes no se modifican.
    FOR v IN
        SELECT * FROM (VALUES
            (1, 'PENDIENTE_NOT', 'Pendiente', 'Notificación registrada, aún sin enviar.'),
            (2, 'ENVIADA_NOT', 'Enviada', 'Notificación enviada al proveedor.'),
            (3, 'FALLIDA_NOT', 'Fallida', 'El envío falló y se puede reintentar.'),
            (4, 'DESCARTADA_NOT', 'Descartada', 'Se agotaron los reintentos. No se vuelve a enviar.')
        ) AS e(orden, codigo, nombre, descripcion)
        ORDER BY orden
    LOOP
        SELECT COUNT(*) INTO v_n FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND (p.codigo_abreviacion = v.codigo OR p.nombre = v.nombre);

        IF v_n > 1 THEN
            RAISE EXCEPTION 'Hay varias filas para el valor %.', v.codigo;
        ELSIF v_n = 0 THEN
            INSERT INTO parametros.parametro
                (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
                 fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
            VALUES (v.nombre, v.descripcion || ' ' || c_marca_122, v.codigo, TRUE, v.orden,
                    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_tipo_id, NULL);
            v_creados := v_creados + 1;
        ELSIF NOT EXISTS (
            SELECT 1 FROM parametros.parametro p
            WHERE p.tipo_parametro_id = v_tipo_id AND p.activo
              AND p.codigo_abreviacion = v.codigo AND p.nombre = v.nombre
              AND p.numero_orden = v.orden
        ) THEN
            RAISE EXCEPTION 'El valor % existe con un código, nombre u orden inesperado, o está inactivo.', v.codigo;
        END IF;
    END LOOP;

    -- 4. Control final: exactamente 4 activos. Los 4 esperados ya se comprobaron.
    SELECT COUNT(*) INTO v_n FROM parametros.parametro WHERE tipo_parametro_id = v_tipo_id AND activo;
    IF v_n <> 4 THEN
        RAISE EXCEPTION 'Control final: hay % valores activos; se esperaban 4.', v_n;
    END IF;

    RAISE NOTICE 'EST_ENV_NOT_COT: % creados, % conservados.', v_creados, 4 - v_creados;
END $$;

COMMIT;
