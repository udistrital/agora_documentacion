SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 02_rollback_tipo_documento_proveedores.sql
-- Propósito: Revertir 01_insert_tipo_documento_proveedores.sql.
-- Esquema  : parametros
-- Orden    : parametro -> tipo_parametro -> area_tipo
-- Seguridad: solo elimina el catálogo exclusivo de proveedores. No toca el
--            TIP_DOC existente en Información Tributaria ni otros catálogos.
--
-- Registro real en intranet (parametros_crud, 2026-12-03):
--   area_tipo:      PROVEEDORES = 41
--   tipo_parametro: TIP_DOC_PROV = 247
--   parametro:      RUT = 8451, RUP = 8452, DECLARACION_RENTA = 8453
-- =============================================================================
BEGIN;

-- -----------------------------------------------------------------------------
-- 1. Parámetros del catálogo
-- -----------------------------------------------------------------------------
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Proveedores'
  AND a.codigo_abreviacion = 'PROVEEDORES'
  AND t.nombre = 'Tipo de documento de Proveedores'
  AND t.codigo_abreviacion = 'TIP_DOC_PROV'
  AND p.codigo_abreviacion IN ('RUT', 'RUP', 'DECLARACION_RENTA');

-- -----------------------------------------------------------------------------
-- 2. Tipo de parámetro, solo si quedó vacío
-- -----------------------------------------------------------------------------
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Proveedores'
  AND a.codigo_abreviacion = 'PROVEEDORES'
  AND t.nombre = 'Tipo de documento de Proveedores'
  AND t.codigo_abreviacion = 'TIP_DOC_PROV'
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.parametro p
      WHERE p.tipo_parametro_id = t.id
  );

-- -----------------------------------------------------------------------------
-- 3. Área, solo si quedó vacía
-- -----------------------------------------------------------------------------
DELETE FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Proveedores'
  AND a.codigo_abreviacion = 'PROVEEDORES'
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id
  );

COMMIT;
