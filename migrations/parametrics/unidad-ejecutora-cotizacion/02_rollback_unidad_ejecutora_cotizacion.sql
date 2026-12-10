-- =============================================================================
-- Script   : 02_rollback_unidad_ejecutora_cotizacion.sql
-- Revierte los códigos del catálogo Unidad Ejecutora de Cotización.
-- Seguridad: no elimina catálogos de otros tipos ni el área mientras tenga hijos.
-- =============================================================================
BEGIN;

-- Elimina solo los valores propios de esta semilla.
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'UND_EJEC_COT'
  AND p.codigo_abreviacion IN ('RECTORIA', 'IDEXUD')
  AND p.descripcion LIKE '%[Semilla: UND_EJEC_COT]%';

-- Elimina el tipo solo si queda vacío después de borrar sus valores propios.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'UND_EJEC_COT'
  AND t.descripcion LIKE '%[Semilla: UND_EJEC_COT]%'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id
  );

-- El área es compartida por los catálogos de Cotizaciones: solo se elimina vacía
-- y si fue creada por esta semilla.
DELETE FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND a.descripcion LIKE '%[Semilla: UND_EJEC_COT]%'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t WHERE t.area_tipo_id = a.id
  );

COMMIT;
