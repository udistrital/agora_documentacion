SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D9: se agrega la opción APLICA_RUP al grupo PROVEEDOR_JURIDICO. Se creó en pruebas el 2026-12-04
--     (#88, comentario del 2026-12-07) y los scripts no se habían actualizado: tenían 5 opciones y son 6.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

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
--            filas 493-498; esos Ids no forman parte del contrato.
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
    ('Calidad de gran contribuyente DIAN',                  'CALIDAD_GRAN_CONTRIB',  'string'),
    ('Aplica RUP',                                          'APLICA_RUP',            'Check')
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


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: no crea la opción APLICA_RUP.
-- ========================================================================
-- -- =============================================================================
-- -- Script   : 01_insert_proveedor_juridico.sql
-- -- Proposito: Crear el grupo PROVEEDOR_JURIDICO y las opciones de informacion
-- --            complementaria usadas por el dominio 2 de persona juridica.
-- -- Esquema  : terceros
-- -- Tablas   : grupo_info_complementaria -> info_complementaria (orden por FK)
-- -- Motor    : PostgreSQL
-- -- Idempotente: SI. Se puede ejecutar varias veces sin duplicar registros.
-- -- Nota     : no se hardcodean Ids; el grupo y las opciones se resuelven por
-- --            codigo_abreviacion. En pruebasapi el grupo quedo con Id 1649 y las
-- --            filas 493-497; esos Ids no forman parte del contrato.
-- -- Fuente   : dominio 2 de persona juridica de agora_mid.
-- -- =============================================================================
--
-- BEGIN;
--
-- -- -----------------------------------------------------------------------------
-- -- 1. GRUPO_INFO_COMPLEMENTARIA
-- -- -----------------------------------------------------------------------------
-- INSERT INTO terceros.grupo_info_complementaria
--     (nombre, descripcion, codigo_abreviacion, activo,
--      fecha_creacion, fecha_modificacion)
-- SELECT 'Información Proveedor Jurídico',
--        'Campos de caracterización del proveedor persona jurídica que no viven en gestion_proveedores_crud.',
--        'PROVEEDOR_JURIDICO',
--        TRUE,
--        CURRENT_TIMESTAMP,
--        CURRENT_TIMESTAMP
-- WHERE NOT EXISTS (
--     SELECT 1
--     FROM terceros.grupo_info_complementaria
--     WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
-- );
--
-- -- -----------------------------------------------------------------------------
-- -- 2. INFO_COMPLEMENTARIA
-- --    Opciones propias del grupo. tipo_de_dato replica el tipo usado por el
-- --    formulario: string, Check o vacio para IDs/valores libres.
-- -- -----------------------------------------------------------------------------
-- INSERT INTO terceros.info_complementaria
--     (nombre, codigo_abreviacion, activo, tipo_de_dato,
--      grupo_info_complementaria_id, fecha_creacion, fecha_modificacion)
-- SELECT v.nombre,
--        v.codigo_abreviacion,
--        TRUE,
--        v.tipo_de_dato,
--        g.id,
--        CURRENT_TIMESTAMP,
--        CURRENT_TIMESTAMP
-- FROM (VALUES
--     ('Sitio web corporativo',                               'SITIO_WEB',             'string'),
--     ('Actividad económica principal',                       'ACTIVIDAD_PRINCIPAL',   ''),
--     ('Cargo del representante legal',                       'CARGO_REPRESENTANTE',   ''),
--     ('Modalidad de conformación de la cuenta',              'TIPO_CONF_CUENTA',      'string'),
-- >>> PROBLEMA D9: falta APLICA_RUP después de esta opción
--     ('Calidad de gran contribuyente DIAN',                  'CALIDAD_GRAN_CONTRIB',  'string')
-- ) AS v(nombre, codigo_abreviacion, tipo_de_dato)
-- CROSS JOIN (
--     SELECT id
--     FROM terceros.grupo_info_complementaria
--     WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
-- ) AS g
-- WHERE NOT EXISTS (
--     SELECT 1
--     FROM terceros.info_complementaria i
--     WHERE i.grupo_info_complementaria_id = g.id
--       AND i.codigo_abreviacion = v.codigo_abreviacion
-- );
--
-- COMMIT;
