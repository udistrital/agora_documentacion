-- =============================================================================
-- Script   : 01_insert_rango_edad.sql
-- Proposito: Crear el grupo RANGO_EDAD y sus cinco opciones.
-- Esquema  : terceros
-- Tablas   : grupo_info_complementaria -> info_complementaria
-- Motor    : PostgreSQL
-- Idempotente: SI. No modifica registros existentes ni duplica opciones.
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- 1. GRUPO_INFO_COMPLEMENTARIA
-- -----------------------------------------------------------------------------
INSERT INTO terceros.grupo_info_complementaria
    (nombre, descripcion, codigo_abreviacion, activo,
     fecha_creacion, fecha_modificacion)
SELECT 'RANGO DE EDAD',
       'rangos de edad',
       'RANGO_EDAD',
       TRUE,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'RANGO_EDAD'
);

-- -----------------------------------------------------------------------------
-- 2. INFO_COMPLEMENTARIA
-- -----------------------------------------------------------------------------
INSERT INTO terceros.info_complementaria
    (nombre, codigo_abreviacion, activo, tipo_de_dato,
     grupo_info_complementaria_id, fecha_creacion, fecha_modificacion)
SELECT v.nombre,
       v.codigo_abreviacion,
       TRUE,
       'string',
       g.id,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
FROM (VALUES
    ('20 A 24 AÑOS', 'EDAD_20_24'),
    ('25 A 29',      'EDAD_25_29'),
    ('30 A 39',      'EDAD_30_39'),
    ('40 AÑOS O MÁS','EDAD_40_MAS'),
    ('50 AÑOS O MÁS','EDAD_50_MAS')
) AS v(nombre, codigo_abreviacion)
CROSS JOIN (
    SELECT id
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'RANGO_EDAD'
) AS g
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.info_complementaria i
    WHERE i.grupo_info_complementaria_id = g.id
      AND i.codigo_abreviacion = v.codigo_abreviacion
);

COMMIT;
