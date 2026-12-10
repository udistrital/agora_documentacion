SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 01_insert_tipo_documento_proveedores.sql
-- Propósito: Crear el catálogo de tipos de documento de soporte del registro
--            de proveedores del MF.
-- Esquema  : parametros
-- Orden    : area_tipo -> tipo_parametro -> parametro
-- Fuente   : formularios de registro de proveedores del MF (paso 3).
-- Idempotente: sí; los registros se resuelven por código de abreviación.
--
-- Registro real en intranet (parametros_crud, 2026-12-03):
--   area_tipo:      Gestión de Proveedores / PROVEEDORES = 41
--   tipo_parametro: Tipo de documento de Proveedores / TIP_DOC_PROV = 247
--   parametro:      RUT = 8451
--                   RUP = 8452
--                   DECLARACION_RENTA = 8453
--
-- Los IDs anteriores son los asignados por la secuencia en intranet y son los
-- que consume el MF. Este script no fija los IDs para que pueda ejecutarse en
-- otros entornos; los IDs resultantes se consultan con
-- 03_verificacion_tipo_documento_proveedores.sql.
-- =============================================================================
BEGIN;

-- -----------------------------------------------------------------------------
-- 0. Validación preventiva de identidad del área
-- -----------------------------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.area_tipo a
        WHERE (a.nombre = 'Gestión de Proveedores'
               AND a.codigo_abreviacion IS DISTINCT FROM 'PROVEEDORES')
           OR (a.codigo_abreviacion = 'PROVEEDORES'
               AND a.nombre IS DISTINCT FROM 'Gestión de Proveedores')
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Proveedores', 'PROVEEDORES';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.area_tipo a
        WHERE a.nombre = 'Gestión de Proveedores'
           OR a.codigo_abreviacion = 'PROVEEDORES'
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varias filas para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Proveedores', 'PROVEEDORES';
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 1. Área
-- -----------------------------------------------------------------------------
INSERT INTO parametros.area_tipo
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion)
SELECT 'Gestión de Proveedores',
       'Catálogos del registro de proveedores.',
       'PROVEEDORES',
       TRUE,
       COALESCE((SELECT MAX(a.numero_orden) FROM parametros.area_tipo a), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Proveedores'
       OR a.codigo_abreviacion = 'PROVEEDORES'
);

-- -----------------------------------------------------------------------------
-- 2. Validación preventiva de identidad del tipo de parámetro
-- -----------------------------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Proveedores'
          AND a.codigo_abreviacion = 'PROVEEDORES'
          AND (
              (t.codigo_abreviacion = 'TIP_DOC_PROV'
               AND t.nombre IS DISTINCT FROM 'Tipo de documento de Proveedores')
              OR
              (t.nombre = 'Tipo de documento de Proveedores'
               AND t.codigo_abreviacion IS DISTINCT FROM 'TIP_DOC_PROV')
          )
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el tipo %, código % en el área %.',
            'Tipo de documento de Proveedores', 'TIP_DOC_PROV', 'Gestión de Proveedores';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Proveedores'
          AND a.codigo_abreviacion = 'PROVEEDORES'
          AND (t.codigo_abreviacion = 'TIP_DOC_PROV'
               OR t.nombre = 'Tipo de documento de Proveedores')
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos con el nombre % o código % en el área %.',
            'Tipo de documento de Proveedores', 'TIP_DOC_PROV', 'Gestión de Proveedores';
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 3. Tipo de parámetro
-- -----------------------------------------------------------------------------
INSERT INTO parametros.tipo_parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT 'Tipo de documento de Proveedores',
       'Tipos de documento de soporte del registro de proveedores.',
       'TIP_DOC_PROV',
       TRUE,
       COALESCE((SELECT MAX(t.numero_orden)
                 FROM parametros.tipo_parametro t
                 WHERE t.area_tipo_id = a.id), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       a.id
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Proveedores'
  AND a.codigo_abreviacion = 'PROVEEDORES'
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id
        AND (t.codigo_abreviacion = 'TIP_DOC_PROV'
             OR t.nombre = 'Tipo de documento de Proveedores')
  );

-- -----------------------------------------------------------------------------
-- 4. Valores del catálogo
--    RUT y RUP se crean en este catálogo nuevo, independiente del TIP_DOC
--    existente en Información Tributaria, porque el CRUD de proveedores usará
--    exclusivamente estos IDs para tipo_documento_id.
-- -----------------------------------------------------------------------------
INSERT INTO parametros.parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
SELECT v.nombre,
       v.descripcion,
       v.codigo_abreviacion,
       TRUE,
       v.numero_orden,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       t.id,
       NULL
FROM (VALUES
    ('RUT', 'Registro Único Tributario del proveedor.', 'RUT', 1),
    ('RUP', 'Registro Único de Proponentes del proveedor.', 'RUP', 2),
    ('Declaración de renta', 'Declaración de renta del proveedor.', 'DECLARACION_RENTA', 3)
) AS v(nombre, descripcion, codigo_abreviacion, numero_orden)
JOIN parametros.area_tipo a
  ON a.nombre = 'Gestión de Proveedores'
 AND a.codigo_abreviacion = 'PROVEEDORES'
JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id
 AND t.codigo_abreviacion = 'TIP_DOC_PROV'
WHERE NOT EXISTS (
    SELECT 1
    FROM parametros.parametro p
    WHERE p.tipo_parametro_id = t.id
      AND (p.codigo_abreviacion = v.codigo_abreviacion
           OR p.nombre = v.nombre)
);

COMMIT;
