SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D3: catálogos de Terceros para persona jurídica (Procedencia, Tipo de organización,
--     Tamaño de empresa y Tipo de capital).
--     - Se quita la línea 1 (signos "=" sin "--"), que rompía el script desde su primer commit.
--     - Los grupos y las opciones se insertan solo si no existen (antes se duplicaban los grupos
--       y luego fallaba "more than one row returned by a subquery").
--     - Las opciones buscan su grupo por código y no por nombre.
--     - 6 códigos se cambian por los de pruebas: 5 pasaban de 20 caracteres y CAP_PRIVADO_NACIONAL
--       en pruebas es CAP_PRIV_NAL. Fuente: terceros.info_complementaria en pruebas (2026-10-20).
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

BEGIN;

-- 1. Grupos de información complementaria (no se duplican si ya existen)
INSERT INTO terceros.grupo_info_complementaria
    (nombre, descripcion, codigo_abreviacion, activo, fecha_creacion, fecha_modificacion)
SELECT v.nombre, v.descripcion, v.codigo_abreviacion, TRUE, NOW(), NOW()
FROM (VALUES
    (1, 'Procedencia',          'Procedencia de la organización o entidad',  'PROCEDENCIA'),
    (2, 'Tipo de organizacion', 'Tipo de organización de la empresa',        'TIPO_ORG'),
    (3, 'Tamaño de empresa',    'Tamaño de la empresa',                      'TAMAÑO_EMPRESA'),
    (4, 'Tipo de capital',      'Tipo de capital gestionado por la empresa', 'TIPO_CAPITAL')
) AS v(orden, nombre, descripcion, codigo_abreviacion)
WHERE NOT EXISTS (
    SELECT 1 FROM terceros.grupo_info_complementaria g
    WHERE g.codigo_abreviacion = v.codigo_abreviacion
)
ORDER BY v.orden;

-- 2. Opciones de cada grupo (códigos de pruebas; no se duplican si ya existen)
INSERT INTO terceros.info_complementaria
    (nombre, grupo_info_complementaria_id, activo, fecha_creacion, fecha_modificacion, codigo_abreviacion)
SELECT v.nombre, g.id, TRUE, NOW(), NOW(), v.codigo_abreviacion
FROM (VALUES
    (1, 'PROCEDENCIA',    'Nacional (Constituida en Colombia)',                    'NACIONAL'),
    (2, 'PROCEDENCIA',    'Extranjera con Sucursal en Colombia',                   'EX_CON_SUCURSAL'),
    (3, 'PROCEDENCIA',    'Extranjera sin Domicilio en el País',                   'EX_SIN_DOM'),
    (4, 'TIPO_ORG',       'Sociedad por Acciones Simplificada - S.A.S.',           'SAS'),
    (5, 'TIPO_ORG',       'Sociedad Anónima - S.A.',                               'SA'),
    (6, 'TIPO_ORG',       'Sociedad de Responsabilidad Limitada - Ltda.',          'LTDA'),
    (7, 'TIPO_ORG',       'Entidad Sin Ánimo de Lucro - ESAL',                     'ESAL'),
    (8, 'TIPO_ORG',       'Sucursal de Sociedad Extranjera',                       'SUCURSAL_EXTRANJERA'),
    (9, 'TAMAÑO_EMPRESA', 'Microempresa (Hasta 23.563 UVT Servicios)',             'MICRO'),
    (10, 'TAMAÑO_EMPRESA', 'Pequeña Empresa (Hasta 204.653 UVT Servicios)',         'PEQUEÑA'),
    (11, 'TAMAÑO_EMPRESA', 'Mediana Empresa (Hasta 483.034 UVT Servicios)',         'MEDIANA'),
    (12, 'TAMAÑO_EMPRESA', 'Gran Empresa (Mayor a 483.034 UVT)',                    'GRAN'),
    (13, 'TIPO_CAPITAL',   'Capital Privado Nacional (100%)',                       'CAP_PRIV_NAL'),
    (14, 'TIPO_CAPITAL',   'Economía Mixta con aporte estatal',                     'ECO_MIX_AP_EST'),
    (15, 'TIPO_CAPITAL',   'Capital Privado con Inversión Extranjera',              'CAP_PRIV_INV_EX'),
    (16, 'TIPO_CAPITAL',   'Entidad Sin Ánimo de Lucro (Patrimonio Institucional)', 'ESAL_PI')
) AS v(orden, grupo, nombre, codigo_abreviacion)
JOIN terceros.grupo_info_complementaria g
    ON g.codigo_abreviacion = v.grupo
WHERE NOT EXISTS (
    SELECT 1 FROM terceros.info_complementaria i
    WHERE i.grupo_info_complementaria_id = g.id
      AND i.codigo_abreviacion = v.codigo_abreviacion
)
ORDER BY v.orden;

COMMIT;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: falla en la línea 1 con "syntax error at or near '='". Sin esa línea, duplica los grupos, falla por códigos de más de 20 caracteres y por subconsultas con más de una fila.
-- ========================================================================
-- >>> PROBLEMA D3: línea sin "--", error de sintaxis
-- = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = = -- CATÁLOGOS PARAMÉTRICOS - TERCEROS CRUD
-- -- ============================================================
-- BEGIN;
-- -- ============================================================
-- -- GRUPOS DE INFORMACIÓN COMPLEMENTARIA
-- -- ============================================================
-- >>> PROBLEMA D3: sin NOT EXISTS, duplica los grupos
-- INSERT INTO terceros.grupo_info_complementaria (
--         nombre,
--         descripcion,
--         codigo_abreviacion,
--         activo,
--         fecha_creacion,
--         fecha_modificacion
--     )
-- VALUES (
--         'Procedencia',
--         'Procedencia de la organización o entidad',
--         'PROCEDENCIA',
--         TRUE,
--         NOW (),
--         NOW ()
--     ),
--     (
--         'Tipo de organizacion',
--         'Tipo de organización de la empresa',
--         'TIPO_ORG',
--         TRUE,
--         NOW (),
--         NOW ()
--     ),
--     (
--         'Tamaño de empresa',
--         'Tamaño de la empresa',
--         'TAMAÑO_EMPRESA',
--         TRUE,
--         NOW (),
--         NOW ()
--     ),
--     (
--         'Tipo de capital',
--         'Tipo de capital gestionado por la empresa',
--         'TIPO_CAPITAL',
--         TRUE,
--         NOW (),
--         NOW ()
--     );
-- -- ============================================================
-- -- PROCEDENCIA
-- -- ============================================================
-- INSERT INTO terceros.info_complementaria (
--         nombre,
--         grupo_info_complementaria_id,
--         activo,
--         fecha_creacion,
--         fecha_modificacion,
--         codigo_abreviacion
--     )
-- VALUES (
--         'Nacional (Constituida en Colombia)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Procedencia'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'NACIONAL'
--     ),
--     (
--         'Extranjera con Sucursal en Colombia',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Procedencia'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
-- >>> PROBLEMA D3: código distinto al de pruebas (los de más de 20 caracteres hacen fallar el script)
--         'EXTRANJERA_CON_SUCURSAL'
--     ),
--     (
--         'Extranjera sin Domicilio en el País',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Procedencia'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
-- >>> PROBLEMA D3: código distinto al de pruebas (los de más de 20 caracteres hacen fallar el script)
--         'EXTRANJERA_SIN_DOMICILIO'
--     );
-- -- ============================================================
-- -- TIPO DE ORGANIZACIÓN
-- -- ============================================================
-- INSERT INTO terceros.info_complementaria (
--         nombre,
--         grupo_info_complementaria_id,
--         activo,
--         fecha_creacion,
--         fecha_modificacion,
--         codigo_abreviacion
--     )
-- VALUES (
--         'Sociedad por Acciones Simplificada - S.A.S.',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de organizacion'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'SAS'
--     ),
--     (
--         'Sociedad Anónima - S.A.',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de organizacion'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'SA'
--     ),
--     (
--         'Sociedad de Responsabilidad Limitada - Ltda.',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de organizacion'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'LTDA'
--     ),
--     (
--         'Entidad Sin Ánimo de Lucro - ESAL',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de organizacion'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'ESAL'
--     ),
--     (
--         'Sucursal de Sociedad Extranjera',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de organizacion'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'SUCURSAL_EXTRANJERA'
--     );
-- -- ============================================================
-- -- TAMAÑO EMPRESARIAL
-- -- ============================================================
-- INSERT INTO terceros.info_complementaria (
--         nombre,
--         grupo_info_complementaria_id,
--         activo,
--         fecha_creacion,
--         fecha_modificacion,
--         codigo_abreviacion
--     )
-- VALUES (
--         'Microempresa (Hasta 23.563 UVT Servicios)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tamaño de empresa'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'MICRO'
--     ),
--     (
--         'Pequeña Empresa (Hasta 204.653 UVT Servicios)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tamaño de empresa'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'PEQUEÑA'
--     ),
--     (
--         'Mediana Empresa (Hasta 483.034 UVT Servicios)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tamaño de empresa'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'MEDIANA'
--     ),
--     (
--         'Gran Empresa (Mayor a 483.034 UVT)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tamaño de empresa'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
--         'GRAN'
--     );
-- -- ============================================================
-- -- TIPO DE CAPITAL
-- -- ============================================================
-- INSERT INTO terceros.info_complementaria (
--         nombre,
--         grupo_info_complementaria_id,
--         activo,
--         fecha_creacion,
--         fecha_modificacion,
--         codigo_abreviacion
--     )
-- VALUES (
--         'Capital Privado Nacional (100%)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de capital'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
-- >>> PROBLEMA D3: código distinto al de pruebas (los de más de 20 caracteres hacen fallar el script)
--         'CAP_PRIVADO_NACIONAL'
--     ),
--     (
--         'Economía Mixta con aporte estatal',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de capital'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
-- >>> PROBLEMA D3: código distinto al de pruebas (los de más de 20 caracteres hacen fallar el script)
--         'ECO_MIXSTA_APORTE_ESTATAL'
--     ),
--     (
--         'Capital Privado con Inversión Extranjera',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de capital'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
-- >>> PROBLEMA D3: código distinto al de pruebas (los de más de 20 caracteres hacen fallar el script)
--         'CAP_PRIVADO_INVERSION_EXTRANJERA'
--     ),
--     (
--         'Entidad Sin Ánimo de Lucro (Patrimonio Institucional)',
--         (
--             SELECT id
--             FROM terceros.grupo_info_complementaria
--             WHERE nombre = 'Tipo de capital'
--         ),
--         TRUE,
--         NOW (),
--         NOW (),
-- >>> PROBLEMA D3: código distinto al de pruebas (los de más de 20 caracteres hacen fallar el script)
--         'ENTIDAD_SIN_ANIMO_LUCRO'
--     );
-- COMMIT;
