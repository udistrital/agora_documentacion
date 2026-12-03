-- =============================================================================
-- Script   : 01_insert_proveedor_juridico.sql
-- Proposito: Crear el grupo PROVEEDOR_JURIDICO y las opciones de informacion
--            complementaria usadas por el dominio 2 de persona juridica.
-- Esquema  : terceros
-- Tablas   : grupo_info_complementaria -> info_complementaria (orden por FK)
-- Motor    : PostgreSQL
-- Idempotente: SI. Se puede ejecutar varias veces sin duplicar registros.
-- Nota     : no se hardcodean Ids; el grupo y las opciones se resuelven por
--            codigo_abreviacion. En pruebasapi el grupo quedo con Id 1649 y las
--            filas 493-497; esos Ids no forman parte del contrato.
-- Fuente   : dominio 2 de persona juridica de agora_mid.
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- 1. GRUPO_INFO_COMPLEMENTARIA
-- -----------------------------------------------------------------------------
INSERT INTO terceros.grupo_info_complementaria
    (nombre, descripcion, codigo_abreviacion, activo,
     fecha_creacion, fecha_modificacion)
SELECT 'Información Proveedor Jurídico',
       'Campos de caracterización del proveedor persona jurídica que no viven en gestion_proveedores_crud.',
       'PROVEEDOR_JURIDICO',
       TRUE,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
);

-- -----------------------------------------------------------------------------
-- 2. INFO_COMPLEMENTARIA
--    Opciones propias del grupo. tipo_de_dato replica el tipo usado por el
--    formulario: string, Check o vacio para IDs/valores libres.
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
    ('Sitio web corporativo',                               'SITIO_WEB',             'string'),
    ('Actividad económica principal',                       'ACTIVIDAD_PRINCIPAL',   ''),
    ('Cargo del representante legal',                       'CARGO_REPRESENTANTE',   ''),
    ('Modalidad de conformación de la cuenta',              'TIPO_CONF_CUENTA',      'string'),
    ('Calidad de gran contribuyente DIAN',                  'CALIDAD_GRAN_CONTRIB',  'string')
) AS v(nombre, codigo_abreviacion, tipo_de_dato)
CROSS JOIN (
    SELECT id
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
) AS g
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.info_complementaria i
    WHERE i.grupo_info_complementaria_id = g.id
      AND i.codigo_abreviacion = v.codigo_abreviacion
);

COMMIT;
