SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 01_insert_proveedor_natural.sql
-- Proposito: Crear el grupo PROVEEDOR_NATURAL y las opciones de informacion
--            complementaria usadas por el dominio 2 de persona natural.
-- Esquema  : terceros
-- Tablas   : grupo_info_complementaria -> info_complementaria (orden por FK)
-- Motor    : PostgreSQL
-- Idempotente: SI. Se puede ejecutar varias veces sin duplicar registros.
-- Nota     : no se hardcodean Ids; el grupo y las opciones se resuelven por
--            codigo_abreviacion. En pruebasapi el grupo quedo con Id 1648 y las
--            filas 484-490 y 492; esos Ids no forman parte del contrato.
-- Fuente   : dominio 2 de persona natural de agora_mid.
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- 1. GRUPO_INFO_COMPLEMENTARIA
-- -----------------------------------------------------------------------------
INSERT INTO terceros.grupo_info_complementaria
    (nombre, descripcion, codigo_abreviacion, activo,
     fecha_creacion, fecha_modificacion)
SELECT 'Información Proveedor Natural',
       'Campos de caracterización del proveedor persona natural que no viven en gestion_proveedores_crud.',
       'PROVEEDOR_NATURAL',
       TRUE,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'PROVEEDOR_NATURAL'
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
    ('Sitio web o portafolio',                              'SITIO_WEB',          'string'),
    ('Autorización de giro',                                'AUTORIZACION_GIRO',  'Check'),
    ('Aplica RUP',                                          'APLICA_RUP',         'Check'),
    ('Actividad económica principal',                       'ACTIVIDAD_PRINCIPAL', ''),
    ('Administradora de fondos de pensiones',               'AFP',                ''),
    ('Caja de compensación familiar',                       'CCF',                ''),
    ('País de expedición',                                  'PAIS_EXPEDICION',    ''),
    ('Departamento de expedición',                          'DEPTO_EXPEDICION',   '')
) AS v(nombre, codigo_abreviacion, tipo_de_dato)
CROSS JOIN (
    SELECT id
    FROM terceros.grupo_info_complementaria
    WHERE codigo_abreviacion = 'PROVEEDOR_NATURAL'
) AS g
WHERE NOT EXISTS (
    SELECT 1
    FROM terceros.info_complementaria i
    WHERE i.grupo_info_complementaria_id = g.id
      AND i.codigo_abreviacion = v.codigo_abreviacion
);

COMMIT;
