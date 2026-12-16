SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 02_rollback_tipo_documento_cotizaciones.sql
-- Issue    : #41 - revierte los códigos del catálogo Tipo de documento de Cotizaciones.
-- Seguridad: no elimina catálogos de otros tipos ni el área mientras tenga hijos.
-- =============================================================================
BEGIN;

-- El tipo de parámetro es exclusivo de Cotizaciones y usa código diferenciado.
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
  -- Los cuatro últimos códigos solo limpian filas semilla de una revisión anterior; el INSERT actual no los crea.
  AND p.codigo_abreviacion IN ('ESTUDIOS_PREVIOS', 'ANEXO_TECNICO', 'CDP', 'DOC_INFOR', 'DOC_REQ', 'DOC_COMP', 'COTIZACION_OFERENTE', 'CERTIFICACION_BANCARIA', 'CATALOGO_TECNICO_FABRICANTE', 'CERTIFICACION_EXPERIENCIA')
  AND p.descripcion LIKE '%[Semilla: issue #41]%';

-- Elimina el tipo solo si queda vacío después de borrar sus valores propios.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE t.area_tipo_id = a.id
  AND a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
  AND t.descripcion LIKE '%[Semilla: issue #41]%'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id
  );

-- El área es compartida por los catálogos de Cotizaciones: solo se elimina vacía.
DELETE FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND a.descripcion LIKE '%[Semilla: issue #41]%'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t WHERE t.area_tipo_id = a.id
  );

COMMIT;
