SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 02_rollback_unidad_ejecutora_cotizacion.sql
-- Revierte los códigos del catálogo Unidad Ejecutora de Cotización.
-- Seguridad: no elimina catálogos de otros tipos ni el área mientras tenga hijos.
-- Issue #91: antes de borrar valida duplicados y dependencias en parametros.
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids en mst_solicitud_cotizacion.unidad_ejecutora_id
--   (y su histórico), en otra base y sin llave foránea. No ejecutar donde ya haya
--   solicitudes con estas unidades; confirmarlo antes con una consulta de solo
--   lectura en esa base.
-- =============================================================================
BEGIN;

-- Issue #91: validaciones.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM parametros.area_tipo
        WHERE nombre = 'Gestión de Cotizaciones' OR codigo_abreviacion = 'COTIZACIONES') > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varias áreas de Cotizaciones.';
    END IF;
    IF (SELECT COUNT(*) FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND (t.codigo_abreviacion = 'UND_EJEC_COT' OR t.nombre = 'Unidad Ejecutora de Cotización')) > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos UND_EJEC_COT.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones' AND t.codigo_abreviacion = 'UND_EJEC_COT'
        GROUP BY p.codigo_abreviacion HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay códigos repetidos en UND_EJEC_COT.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones' AND t.codigo_abreviacion = 'UND_EJEC_COT'
          AND p.codigo_abreviacion IN ('RECTORIA', 'IDEXUD')
          AND p.descripcion LIKE '%[Semilla: UND_EJEC_COT]%'
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay unidades ejecutoras marcadas con dependencias.';
    END IF;
END $$;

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
