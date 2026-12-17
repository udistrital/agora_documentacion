SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 01_insert_estado_solicitud_cotizacion.sql
-- Issue    : #91 - Estados de la solicitud según la máquina de estados aprobada.
-- Catálogo : Estado de solicitud de cotización (EST_SOL_COT)
-- Resultado: 13 estados activos, con códigos terminados en _COT.
--   Con los 9 estados de la issue #41 ya cargados (pruebas): actualiza 7
--     conservando su id, crea 6 e inactiva ABIERTA y CERRADA.
--   Sin el catálogo (producción): crea el área, el tipo y los 13 estados.
-- Motor    : PostgreSQL | Esquema: parametros
-- Repetible: una segunda ejecución no cambia nada.
-- Seguridad: no fija ids. Si encuentra duplicados o datos inesperados, se
--   detiene y revierte toda la transacción.
-- ADVERTENCIA: cotizaciones_mid y gestion_cotizaciones_mf buscan los estados
--   por código. Coordinar la ejecución con su ajuste.
-- =============================================================================
BEGIN;
SET LOCAL lock_timeout = '5s';

DO $$
DECLARE
    c_marca_41 CONSTANT TEXT := '[Semilla: issue #41]';
    c_marca_91 CONSTANT TEXT := '[Semilla: issue #91]';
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
      AND (codigo_abreviacion = 'EST_SOL_COT' OR nombre = 'Estado de solicitud de cotización');
    IF v_n > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos EST_SOL_COT en el área COTIZACIONES.';
    ELSIF v_n = 0 THEN
        INSERT INTO parametros.tipo_parametro
            (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
             fecha_creacion, fecha_modificacion, area_tipo_id)
        VALUES ('Estado de solicitud de cotización',
                'Estados de la solicitud según la máquina de estados aprobada. ' || c_marca_91,
                'EST_SOL_COT', TRUE,
                COALESCE((SELECT MAX(numero_orden) FROM parametros.tipo_parametro
                          WHERE area_tipo_id = v_area_id), 0) + 1,
                CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_area_id);
    END IF;
    SELECT id INTO v_tipo_id FROM parametros.tipo_parametro
    WHERE area_tipo_id = v_area_id
      AND codigo_abreviacion = 'EST_SOL_COT' AND nombre = 'Estado de solicitud de cotización';
    IF v_tipo_id IS NULL THEN
        RAISE EXCEPTION 'El tipo EST_SOL_COT existe con otro nombre o código.';
    END IF;

    -- 3. Estados: actualiza el que ya existe, crea el que falta.
    FOR v IN
        SELECT * FROM (VALUES
            (1,  'BORRADOR',      'Borrador',      'BORRADOR_COT',         'Borrador',                                 'Solicitud en preparación. Se puede enviar a los proveedores o cancelar.'),
            (2,  'PUBLICADA',     'Publicada',     'ENVIADA_PROV_COT',     'Enviada a proveedores',                    'Versión vigente enviada a los proveedores. Recibe ofertas hasta que vence el plazo.'),
            (3,  NULL,            NULL,            'MODIFICANDO_SOL_COT',  'Modificando solicitud',                    'Borrador de un cambio a una solicitud ya enviada, antes de pasar a revisión del ordenador.'),
            (4,  NULL,            NULL,            'EN_REVISION_ORD_COT',  'En revisión del ordenador',                'Modificación enviada al ordenador, que decide si la aprueba o la rechaza.'),
            (5,  NULL,            NULL,            'MODIF_RECHAZADA_COT',  'Modificación rechazada',                   'El ordenador rechazó la modificación. Se restablece la versión anterior vigente.'),
            (6,  NULL,            NULL,            'ENVIADA_PROV_MOD_COT', 'Enviada a proveedores con modificaciones', 'Nueva versión vigente con la modificación aprobada. Recibe ofertas hasta que vence el plazo.'),
            (7,  'EN_EVALUACION', 'En evaluación', 'EN_EVALUACION_COT',    'En evaluación',                            'Venció el plazo de recepción. El jefe evalúa las ofertas y sugiere un oferente.'),
            (8,  'SELECCIONADA',  'Seleccionada',  'APROBACION_ORD_COT',   'Aprobación del ordenador',                 'El ordenador confirma el oferente sugerido por el jefe o selecciona otro.'),
            (9,  'VALIDADA',      'Validada',      'ADJUDICADA_COT',       'Adjudicada',                               'Adjudicación preliminar, sujeta al plazo de observaciones.'),
            (10, NULL,            NULL,            'OBS_ADJUDICACION_COT', 'Observaciones a la adjudicación',          'Hay observaciones a la adjudicación. Se responden y se ratifica o se revierte la decisión.'),
            (11, NULL,            NULL,            'ADJUDICADA_CONF_COT',  'Adjudicación confirmada',                  'Adjudicación en firme, sin observaciones o ratificada después de responderlas. Estado final.'),
            (12, 'DESIERTA',      'Desierta',      'DESIERTA_COT',         'Desierta',                                 'Proceso cerrado sin adjudicación por no cumplir las condiciones. Estado final.'),
            (13, 'CANCELADA',     'Cancelada',     'CANCELADA_COT',        'Cancelada',                                'Solicitud cancelada antes de enviarse a los proveedores. Estado final.')
        ) AS e(orden, codigo_previo, nombre_previo, codigo, nombre, descripcion)
        ORDER BY orden
    LOOP
        SELECT COUNT(*) INTO v_n FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND (p.codigo_abreviacion IN (v.codigo, v.codigo_previo)
               OR p.nombre IN (v.nombre, v.nombre_previo));

        IF v_n > 1 THEN
            RAISE EXCEPTION 'Hay varias filas para el estado % (código previo %).', v.codigo, v.codigo_previo;
        ELSIF v_n = 0 THEN
            INSERT INTO parametros.parametro
                (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
                 fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
            VALUES (v.nombre, v.descripcion || ' ' || c_marca_91, v.codigo, TRUE, v.orden,
                    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, v_tipo_id, NULL);
            v_creados := v_creados + 1;
        ELSE
            SELECT p.* INTO v_fila FROM parametros.parametro p
            WHERE p.tipo_parametro_id = v_tipo_id
              AND ((p.codigo_abreviacion = v.codigo AND p.nombre = v.nombre)
                   OR (p.codigo_abreviacion = v.codigo_previo AND p.nombre = v.nombre_previo));
            IF NOT FOUND THEN
                RAISE EXCEPTION 'El estado % existe con un código o nombre inesperado.', v.codigo;
            END IF;

            -- Se conserva la marca: el rollback la usa para distinguir
            -- lo actualizado (#41) de lo creado (#91).
            IF strpos(COALESCE(v_fila.descripcion, ''), c_marca_41) > 0 THEN
                v_desc := v.descripcion || ' ' || c_marca_41;
            ELSIF strpos(COALESCE(v_fila.descripcion, ''), c_marca_91) > 0 THEN
                v_desc := v.descripcion || ' ' || c_marca_91;
            ELSE
                RAISE EXCEPTION 'El estado % (id %) no tiene marca de origen.', v_fila.codigo_abreviacion, v_fila.id;
            END IF;

            UPDATE parametros.parametro p
            SET codigo_abreviacion = v.codigo, nombre = v.nombre, descripcion = v_desc,
                numero_orden = v.orden, activo = TRUE, fecha_modificacion = CURRENT_TIMESTAMP
            WHERE p.id = v_fila.id
              AND (p.codigo_abreviacion, p.nombre, p.descripcion, p.numero_orden, p.activo)
                  IS DISTINCT FROM (v.codigo, v.nombre, v_desc, v.orden::NUMERIC, TRUE);
            GET DIAGNOSTICS v_n = ROW_COUNT;
            v_actualizados := v_actualizados + v_n;
        END IF;
    END LOOP;

    -- 4. Estados que no están en la máquina de estados. No se crean si faltan.
    UPDATE parametros.parametro
    SET activo = FALSE, fecha_modificacion = CURRENT_TIMESTAMP
    WHERE tipo_parametro_id = v_tipo_id AND activo
      AND (codigo_abreviacion, nombre) IN (('ABIERTA', 'Abierta'), ('CERRADA', 'Cerrada'));
    GET DIAGNOSTICS v_inactivados = ROW_COUNT;

    -- 5. Control final: exactamente 13 activos, todos terminados en _COT.
    SELECT COUNT(*) INTO v_n FROM parametros.parametro WHERE tipo_parametro_id = v_tipo_id AND activo;
    IF v_n <> 13 OR EXISTS (
        SELECT 1 FROM parametros.parametro
        WHERE tipo_parametro_id = v_tipo_id AND activo AND right(codigo_abreviacion, 4) IS DISTINCT FROM '_COT'
    ) THEN
        RAISE EXCEPTION 'Control final: hay % estados activos o alguno no esperado; se esperaban 13.', v_n;
    END IF;

    RAISE NOTICE 'EST_SOL_COT: % creados, % actualizados, % inactivados.', v_creados, v_actualizados, v_inactivados;
END $$;

COMMIT;
