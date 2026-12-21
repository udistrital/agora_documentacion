SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 01_insert_tipo_forma_pago.sql
-- Issue    : #41 - Creación de scripts SQL de los parámetros de Cotizaciones
-- Catálogo : Tipo de forma de pago
-- Fuente   : Issue #32, comentario “Cotizaciones — atributos extraídos de los manuales de Ágora V1” (M5 pp.28–30); propuesta V2, 15-10-2026.
-- Motor    : PostgreSQL | Esquema: parametros
-- Orden    : area_tipo -> tipo_parametro -> parametro
-- Idempotente: sí; identifica registros mediante códigos de abreviación.
-- Issue #91: corrige la descripción de CONTRAENTREGA (paso 4), también
--   donde el valor ya estaba cargado. Su id no cambia.
-- =============================================================================
BEGIN;

-- Validación preventiva de identidad del área (issue #41).
-- Detiene la transacción si el nombre y el código apuntan a filas incompatibles o duplicadas.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.area_tipo a
        WHERE (a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion IS DISTINCT FROM 'COTIZACIONES')
           OR (a.codigo_abreviacion = 'COTIZACIONES' AND a.nombre IS DISTINCT FROM 'Gestión de Cotizaciones')
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Cotizaciones', 'COTIZACIONES';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.area_tipo a
        WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES'
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varias filas para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Cotizaciones', 'COTIZACIONES';
    END IF;
END $$;


-- 1. Área dedicada. Se reutiliza si ya existe por nombre o código.
INSERT INTO parametros.area_tipo
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion)
SELECT 'Gestión de Cotizaciones',
       'Catálogos exclusivos o diferenciados del módulo de Cotizaciones. [Semilla: issue #41]',
       'COTIZACIONES',
       TRUE,
       COALESCE((SELECT MAX(numero_orden) FROM parametros.area_tipo), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES'
);

-- Validación preventiva de identidad del tipo de parámetro (issue #41).
-- Permite que exista el tipo correcto; rechaza colisiones por nombre/código y duplicados.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (
              (t.codigo_abreviacion = 'TIP_FOR_PAG_COT' AND t.nombre IS DISTINCT FROM 'Tipo de forma de pago')
              OR
              (t.nombre = 'Tipo de forma de pago' AND t.codigo_abreviacion IS DISTINCT FROM 'TIP_FOR_PAG_COT')
          )
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el tipo %, código % en el área %.',
            'Tipo de forma de pago', 'TIP_FOR_PAG_COT', 'Gestión de Cotizaciones';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (t.codigo_abreviacion = 'TIP_FOR_PAG_COT' OR t.nombre = 'Tipo de forma de pago')
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos con el nombre % o código % en el área %.',
            'Tipo de forma de pago', 'TIP_FOR_PAG_COT', 'Gestión de Cotizaciones';
    END IF;
END $$;

-- 2. Tipo de parámetro propio de este catálogo.
INSERT INTO parametros.tipo_parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT 'Tipo de forma de pago',
       'Modalidades de pago aplicables a solicitudes de cotización. [Semilla: issue #41]',
       'TIP_FOR_PAG_COT',
       TRUE,
       COALESCE((SELECT MAX(t.numero_orden)
                 FROM parametros.tipo_parametro t
                 WHERE t.area_tipo_id = a.id), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       a.id
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id
        AND (t.codigo_abreviacion = 'TIP_FOR_PAG_COT'
             OR t.nombre = 'Tipo de forma de pago')
  );

-- 3. Valores: solo se insertan los códigos que aún no existen en este tipo.
INSERT INTO parametros.parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
SELECT v.nombre,
       v.descripcion || ' [Semilla: issue #41]',
       v.codigo_abreviacion,
       TRUE,
       v.numero_orden,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       t.id,
       NULL
FROM (VALUES
    ('CONTRAENTREGA', 'Contraentrega', 'Pago único del 100 % del valor pactado contra la condición de entrega.', 1),
    ('PAGOS_PARCIALES', 'Pagos parciales', 'Pago mediante varias condiciones o hitos parciales.', 2)
) AS v(codigo_abreviacion, nombre, descripcion, numero_orden)
JOIN parametros.area_tipo a ON a.nombre = 'Gestión de Cotizaciones'
JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id
 AND t.codigo_abreviacion = 'TIP_FOR_PAG_COT'
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.parametro p
    WHERE p.tipo_parametro_id = t.id
      AND (p.codigo_abreviacion = v.codigo_abreviacion OR p.nombre = v.nombre)
)
-- Los ids se asignan en el orden del catálogo.
ORDER BY v.numero_orden;


-- 4. Issue #91: descripción aprobada de CONTRAENTREGA. Aplica donde el valor ya
-- existía con la descripción anterior; conserva el id y la marca de origen.
UPDATE parametros.parametro p
SET descripcion = 'Pago único del 100 % del valor pactado contra la condición de entrega. [Semilla: issue #41]',
    fecha_modificacion = CURRENT_TIMESTAMP
FROM parametros.tipo_parametro t
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE p.tipo_parametro_id = t.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.codigo_abreviacion = 'TIP_FOR_PAG_COT'
  AND p.codigo_abreviacion = 'CONTRAENTREGA'
  AND p.nombre = 'Contraentrega'
  AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #41]') > 0
  AND p.descripcion IS DISTINCT FROM 'Pago único del 100 % del valor pactado contra la condición de entrega. [Semilla: issue #41]';

COMMIT;
