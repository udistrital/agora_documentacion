SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 01_insert_estado_postulacion_cotizacion.sql
-- Issue    : #122 - Estados de la postulación según la máquina de estados (#118).
-- Catálogo : Estado de postulación del proveedor (EST_POST_COT)
-- Resultado: 10 estados activos, con códigos terminados en _POST.
--   Con los 4 valores de la issue #41 ya cargados (pruebas): crea 10 e
--     inactiva INVITADO, SIN_RESPUESTA, PARTICIPA y DECLINA, sin borrarlos.
--   Sin el catálogo (producción): crea el área, el tipo y los 10 estados.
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
    c_inactivo  CONSTANT TEXT := '[Inactivado: issue #122]';
    c_desc_tipo CONSTANT TEXT := 'Estados de la postulación según la máquina de estados aprobada.';
    v_area_id  parametros.area_tipo.id%TYPE;
    v_tipo_id  parametros.tipo_parametro.id%TYPE;
    v_fila     parametros.parametro%ROWTYPE;
    v_desc     TEXT;
    v_n        INTEGER;
    v_creados      INTEGER := 0;
    v_actualizados INTEGER := 0;
    v_inactivados  INTEGER := 0;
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
      AND (codigo_abreviacion = 'EST_POST_COT' OR nombre = 'Estado de postulación del proveedor');
    IF v_n > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos EST_POST_COT en el área COTIZACIONES.';
    ELSIF v_n = 0 THEN
        INSERT INTO parametros.tipo_parametro
            (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
             fecha_creacion, fecha_modificacion, area_tipo_id)
        VALUES ('Estado de postulación del proveedor', c_desc_tipo || ' ' || c_marca_122,
                'EST_POST_COT', TRUE,
                COALESCE((SELECT MAX(numero_orden) FROM parametros.tipo_parametro
                          WHERE area_tipo_id = v_area_id), 0) + 1,
                CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_area_id);
    END IF;
    SELECT id INTO v_tipo_id FROM parametros.tipo_parametro
    WHERE area_tipo_id = v_area_id AND activo
      AND codigo_abreviacion = 'EST_POST_COT' AND nombre = 'Estado de postulación del proveedor';
    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION 'El tipo EST_POST_COT existe con otro nombre o código, o está inactivo.';
    END IF;

    -- La descripción de la issue #41 decía que los estados estaban por validar.
    UPDATE parametros.tipo_parametro
    SET descripcion = c_desc_tipo || ' ' || c_marca_41, fecha_modificacion = CURRENT_TIMESTAMP
    WHERE id = v_tipo_id
      AND strpos(COALESCE(descripcion, ''), c_marca_41) > 0
      AND descripcion IS DISTINCT FROM c_desc_tipo || ' ' || c_marca_41;

    -- 3. Estados: crea el que falta y corrige el que ya creó esta issue.
    FOR v IN
        SELECT * FROM (VALUES
            (1, 'APLICANDO_POST', 'Aplicando', 'El proveedor prepara su oferta y aún no la envía. Estado inicial.'),
            (2, 'OFERTA_ENVIADA_POST', 'Oferta enviada', 'Oferta enviada dentro del plazo de recepción.'),
            (3, 'PEND_AJUSTE_POST', 'Pendiente de ajuste', 'La solicitud cambió. El proveedor debe ajustar o reconfirmar su oferta.'),
            (4, 'AJUSTE_CONF_POST', 'Ajuste confirmado', 'El proveedor mantuvo o actualizó su oferta después de la modificación.'),
            (5, 'EN_EVALUACION_POST', 'En evaluación', 'Venció el plazo de recepción y la oferta se evalúa, con o sin ajustes.'),
            (6, 'ADJUDICADA_POST', 'Adjudicada', 'Oferta seleccionada, sujeta al plazo de observaciones.'),
            (7, 'NO_ADJUDICADA_POST', 'No adjudicada', 'Oferta no seleccionada. Se puede observar la decisión dentro del plazo.'),
            (8, 'ADJUDICADA_CONF_POST', 'Adjudicación confirmada', 'Adjudicación en firme para la oferta ganadora. Estado final.'),
            (9, 'NO_ADJUDIC_CONF_POST', 'No adjudicación confirmada', 'Adjudicación en firme para otra oferta. Estado final.'),
            (10, 'VENCIDA_POST', 'Vencida', 'Venció el plazo sin que el proveedor enviara la oferta. Estado final.')
        ) AS e(orden, codigo, nombre, descripcion)
        ORDER BY orden
    LOOP
        SELECT COUNT(*) INTO v_n FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND (p.codigo_abreviacion = v.codigo OR p.nombre = v.nombre);

        v_desc := v.descripcion || ' ' || c_marca_122;
        IF v_n > 1 THEN
            RAISE EXCEPTION 'Hay varias filas para el estado %.', v.codigo;
        ELSIF v_n = 0 THEN
            INSERT INTO parametros.parametro
                (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
                 fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
            VALUES (v.nombre, v_desc, v.codigo, TRUE, v.orden,
                    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_tipo_id, NULL);
            v_creados := v_creados + 1;
        ELSE
            SELECT p.* INTO v_fila FROM parametros.parametro p
            WHERE p.tipo_parametro_id = v_tipo_id
              AND p.codigo_abreviacion = v.codigo AND p.nombre = v.nombre
              AND strpos(COALESCE(p.descripcion, ''), c_marca_122) > 0;
            IF NOT FOUND THEN
                RAISE EXCEPTION 'El estado % existe con un código, nombre u origen inesperado.', v.codigo;
            END IF;
            UPDATE parametros.parametro p
            SET descripcion = v_desc, numero_orden = v.orden, activo = TRUE,
                fecha_modificacion = CURRENT_TIMESTAMP
            WHERE p.id = v_fila.id
              AND (p.descripcion, p.numero_orden, p.activo)
                  IS DISTINCT FROM (v_desc, v.orden::NUMERIC, TRUE);
            GET DIAGNOSTICS v_n = ROW_COUNT;
            v_actualizados := v_actualizados + v_n;
        END IF;
    END LOOP;

    -- 4. Valores de la issue #41: se inactivan sin borrar. No se crean si faltan.
    UPDATE parametros.parametro
    SET activo = FALSE, descripcion = descripcion || ' ' || c_inactivo,
        fecha_modificacion = CURRENT_TIMESTAMP
    WHERE tipo_parametro_id = v_tipo_id AND activo
      AND strpos(COALESCE(descripcion, ''), c_marca_41) > 0
      AND strpos(descripcion, c_inactivo) = 0
      AND (codigo_abreviacion, nombre) IN (('INVITADO', 'Invitado'), ('SIN_RESPUESTA', 'Sin respuesta'),
                                         ('PARTICIPA', 'Participa'), ('DECLINA', 'Declina'));
    GET DIAGNOSTICS v_inactivados = ROW_COUNT;

    -- 5. Control final: exactamente 10 activos, todos terminados en _POST.
    SELECT COUNT(*) INTO v_n FROM parametros.parametro WHERE tipo_parametro_id = v_tipo_id AND activo;
    IF v_n <> 10 OR EXISTS (
        SELECT 1 FROM parametros.parametro
        WHERE tipo_parametro_id = v_tipo_id AND activo AND right(codigo_abreviacion, 5) IS DISTINCT FROM '_POST'
    ) THEN
        RAISE EXCEPTION 'Control final: hay % estados activos o alguno no esperado; se esperaban 10.', v_n;
    END IF;

    RAISE NOTICE 'EST_POST_COT: % creados, % actualizados, % inactivados.', v_creados, v_actualizados, v_inactivados;
END $$;

COMMIT;
