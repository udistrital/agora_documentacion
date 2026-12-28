SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 01_insert_tarifas_iva.sql
-- Issue    : #41; ampliado en la #122 con las 7 tarifas de Ágora V1.
-- Catálogo : Tarifa de IVA (TARIFA_IVA_COT)
-- Resultado: 7 valores activos.
--   Con IVA_05 e IVA_19 ya cargados (pruebas): los conserva y crea los otros 5.
--   Sin el catálogo (producción): crea el área, el tipo y los 7 valores.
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
      AND (codigo_abreviacion = 'TARIFA_IVA_COT' OR nombre = 'Tarifa de IVA');
    IF v_n > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos TARIFA_IVA_COT en el área COTIZACIONES.';
    ELSIF v_n = 0 THEN
        INSERT INTO parametros.tipo_parametro
            (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
             fecha_creacion, fecha_modificacion, area_tipo_id)
        VALUES ('Tarifa de IVA',
                'Tarifas de IVA para Cotizaciones; porcentaje en código y descripción. ' || c_marca_122,
                'TARIFA_IVA_COT', TRUE,
                COALESCE((SELECT MAX(numero_orden) FROM parametros.tipo_parametro
                          WHERE area_tipo_id = v_area_id), 0) + 1,
                CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_area_id);
    END IF;
    SELECT id INTO v_tipo_id FROM parametros.tipo_parametro
    WHERE area_tipo_id = v_area_id AND activo
      AND codigo_abreviacion = 'TARIFA_IVA_COT' AND nombre = 'Tarifa de IVA';
    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION 'El tipo TARIFA_IVA_COT existe con otro nombre o código, o está inactivo.';
    END IF;

    -- 3. Valores: crea los que faltan. Los existentes no se modifican.
    FOR v IN
        SELECT * FROM (VALUES
            (1, 'IVA_05', '5 %', 'Tarifa 5 %; aplicabilidad depende del bien o servicio.'),
            (2, 'IVA_19', '19 %', 'Tarifa 19 %; aplicabilidad depende del bien o servicio.'),
            (3, 'IVA_00', 'Tarifa de Cero', 'Ítem con tarifa de IVA de 0 %.'),
            (4, 'IVA_EXENTO', 'Exento', 'Ítem exento de IVA.'),
            (5, 'IVA_04', '4 %', 'Tarifa 4 %; aplicabilidad depende del bien o servicio.'),
            (6, 'IVA_10', '10 %', 'Tarifa 10 %; aplicabilidad depende del bien o servicio.'),
            (7, 'IVA_16', '16 %', 'Tarifa 16 %; aplicabilidad depende del bien o servicio.')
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

    -- 4. Control final: exactamente 7 activos. Los 7 esperados ya se comprobaron.
    SELECT COUNT(*) INTO v_n FROM parametros.parametro WHERE tipo_parametro_id = v_tipo_id AND activo;
    IF v_n <> 7 THEN
        RAISE EXCEPTION 'Control final: hay % valores activos; se esperaban 7.', v_n;
    END IF;

    RAISE NOTICE 'TARIFA_IVA_COT: % creados, % conservados.', v_creados, 7 - v_creados;
END $$;

COMMIT;
