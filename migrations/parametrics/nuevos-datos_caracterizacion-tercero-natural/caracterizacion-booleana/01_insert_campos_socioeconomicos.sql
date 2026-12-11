-- =============================================================================
-- Script   : 01_insert_campos_socioeconomicos.sql
-- Proposito: Agregar tres campos de informacion socioeconomica al grupo Grupo_9.
-- Esquema  : terceros
-- Tablas   : info_complementaria (usa el grupo existente Grupo_9)
-- Motor    : PostgreSQL
-- Idempotente: SI. Se puede ejecutar varias veces sin duplicar registros.
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- INFO_COMPLEMENTARIA
--    Los dos primeros campos son de tipo Check; el rango de edad es texto.
-- -----------------------------------------------------------------------------
INSERT INTO terceros.info_complementaria
    (nombre, codigo_abreviacion, activo, tipo_de_dato,
     grupo_info_complementaria_id, fecha_creacion, fecha_modificacion)
SELECT v.nombre,
       v.codigo_abreviacion,
       TRUE,
       v.tipo_de_dato,
       g.id,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
FROM (VALUES
    ('ES REINCORPORADO',      'REINCORPORADO',        'Check'),
    ('PRIMERA VINCULACIÓN',   'PRIMERA_VINCULACIÓN',  'Check')
) AS v(nombre, codigo_abreviacion, tipo_de_dato)
CROSS JOIN (
    SELECT id
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'Grupo_9'
) AS g
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.info_complementaria i
    WHERE i.grupo_info_complementaria_id = g.id
      AND i.codigo_abreviacion = v.codigo_abreviacion
);

COMMIT;
