SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D2: los códigos TIPO_CONFORMACIÓN y MED_COMUNICACIÓN pasan a TIPO_CONFORMACION y
--     MED_COMUNICACION, como están en pruebas desde el 2026-11-27 y como los usa el MID
--     (#79, comentario de RANDRESS23 del 2026-11-28). Los nombres conservan la tilde.
--     Igual con 4 opciones: FUND_ANIMO_LUCRO, INV_CIENTIFICA, SOC_ANONIMA y UNIV_PUBLICA.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

-- ELIMINACIÓN DE LAS INSERCIONES REALIZADAS EN EL ARCHIVO 01_inserts_parametrics.sql

BEGIN;

DELETE FROM parametros.parametro p
USING (
    VALUES
        ('REG_CONT', 'COMUN_ORDINARIO'),
        ('REG_CONT', 'REGIMEN_SIMPLE_RST'),
        ('REG_CONT', 'REGIMEN_TRIB_ESP'),
        ('REG_CONT', 'ENTIDAD_DER_PUBLICO'),
        ('TIPO_CONFORMACION', 'ARS'),
        ('TIPO_CONFORMACION', 'APC'),
        ('TIPO_CONFORMACION', 'ONG'),
        ('TIPO_CONFORMACION', 'ESP'),
        ('TIPO_CONFORMACION', 'EPS'),
        ('TIPO_CONFORMACION', 'ESE'),
        ('TIPO_CONFORMACION', 'EMP_UNIPERSONAL'),
        ('TIPO_CONFORMACION', 'ENT_ESTATAL'),
        ('TIPO_CONFORMACION', 'FUND_ANIMO_LUCRO'),
        ('TIPO_CONFORMACION', 'INST_ASEGURADORA'),
        ('TIPO_CONFORMACION', 'INV_CIENTIFICA'),
        ('TIPO_CONFORMACION', 'INST_FINANCIERA'),
        ('TIPO_CONFORMACION', 'IPS'),
        ('TIPO_CONFORMACION', 'ORG_MULTILATERAL'),
        ('TIPO_CONFORMACION', 'OTRAS_ECON_SOLID'),
        ('TIPO_CONFORMACION', 'OTRO'),
        ('TIPO_CONFORMACION', 'SOC_ANONIMA'),
        ('TIPO_CONFORMACION', 'SOC_COM_ACCIONES'),
        ('TIPO_CONFORMACION', 'SOC_COM_SIMPLE'),
        ('TIPO_CONFORMACION', 'SOC_LTDA'),
        ('TIPO_CONFORMACION', 'SAS'),
        ('TIPO_CONFORMACION', 'UNIV_PRIVADA'),
        ('TIPO_CONFORMACION', 'UNIV_PUBLICA'),
        ('MED_COMUNICACION', 'EMAIL'),
        ('MED_COMUNICACION', 'TEL_FIJO'),
        ('MED_COMUNICACION', 'TEL_MOVIL'),
        ('MED_COMUNICACION', 'FAX'),
        ('MED_COMUNICACION', 'CORREO_POSTAL'),
        ('MED_COMUNICACION', 'MSJ_TEXTO'),
        ('MED_COMUNICACION', 'MSJ_INSTA'),
        ('MED_COMUNICACION', 'REDES_SOC'),
        ('MED_COMUNICACION', 'TEL_INTERNET'),
        ('MED_COMUNICACION', 'CHAT_LINEA'),
        ('MED_COMUNICACION', 'FORMULARIO_WEB'),
        ('MED_COMUNICACION', 'NOTIF_ELEC'),
        ('ESTADOS', 'ACTIVO'),
        ('ESTADOS', 'INACTIVO'),
        ('ESTADOS', 'RECHAZADO')
) AS esperado(codigo_tipo, codigo_parametro),
parametros.tipo_parametro tp,
parametros.area_tipo a
WHERE p.tipo_parametro_id = tp.id
    AND tp.area_tipo_id = a.id
    AND a.codigo_abreviacion = 'IT'
    AND tp.codigo_abreviacion = esperado.codigo_tipo
    AND p.codigo_abreviacion = esperado.codigo_parametro;

DELETE FROM parametros.tipo_parametro tp
USING (
    VALUES
        ('REG_CONT'),
        ('TIPO_CONFORMACION'),
        ('MED_COMUNICACION'),
        ('ESTADOS')
) AS esperado(codigo_tipo),
parametros.area_tipo a
WHERE tp.area_tipo_id = a.id
    AND a.codigo_abreviacion = 'IT'
    AND tp.codigo_abreviacion = esperado.codigo_tipo
    AND NOT EXISTS (
        SELECT 1
        FROM parametros.parametro p
        WHERE p.tipo_parametro_id = tp.id
    );

COMMIT;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: con tilde no encuentra TIPO_CONFORMACION ni MED_COMUNICACION en pruebas, así que no los revierte.
-- ========================================================================
-- -- ELIMINACIÓN DE LAS INSERCIONES REALIZADAS EN EL ARCHIVO 01_inserts_parametrics.sql
--
-- BEGIN;
--
-- DELETE FROM parametros.parametro p
-- USING (
--     VALUES
--         ('REG_CONT', 'COMUN_ORDINARIO'),
--         ('REG_CONT', 'REGIMEN_SIMPLE_RST'),
--         ('REG_CONT', 'REGIMEN_TRIB_ESP'),
--         ('REG_CONT', 'ENTIDAD_DER_PUBLICO'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'ARS'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'APC'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'ONG'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'ESP'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'EPS'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'ESE'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'EMP_UNIPERSONAL'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'ENT_ESTATAL'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'FUND_ÁNIMO_LUCRO'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'INST_ASEGURADORA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'INV_CIENTÍFICA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'INST_FINANCIERA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'IPS'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'ORG_MULTILATERAL'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'OTRAS_ECON_SOLID'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'OTRO'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'SOC_ANÓNIMA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'SOC_COM_ACCIONES'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'SOC_COM_SIMPLE'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'SOC_LTDA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'SAS'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'UNIV_PRIVADA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN', 'UNIV_PÚBLICA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'EMAIL'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'TEL_FIJO'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'TEL_MOVIL'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'FAX'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'CORREO_POSTAL'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'MSJ_TEXTO'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'MSJ_INSTA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'REDES_SOC'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'TEL_INTERNET'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'CHAT_LINEA'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'FORMULARIO_WEB'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN', 'NOTIF_ELEC'),
--         ('ESTADOS', 'ACTIVO'),
--         ('ESTADOS', 'INACTIVO'),
--         ('ESTADOS', 'RECHAZADO')
-- ) AS esperado(codigo_tipo, codigo_parametro),
-- parametros.tipo_parametro tp,
-- parametros.area_tipo a
-- WHERE p.tipo_parametro_id = tp.id
--     AND tp.area_tipo_id = a.id
--     AND a.codigo_abreviacion = 'IT'
--     AND tp.codigo_abreviacion = esperado.codigo_tipo
--     AND p.codigo_abreviacion = esperado.codigo_parametro;
--
-- DELETE FROM parametros.tipo_parametro tp
-- USING (
--     VALUES
--         ('REG_CONT'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('TIPO_CONFORMACIÓN'),
-- >>> PROBLEMA D2: código con tilde, distinto al de pruebas
--         ('MED_COMUNICACIÓN'),
--         ('ESTADOS')
-- ) AS esperado(codigo_tipo),
-- parametros.area_tipo a
-- WHERE tp.area_tipo_id = a.id
--     AND a.codigo_abreviacion = 'IT'
--     AND tp.codigo_abreviacion = esperado.codigo_tipo
--     AND NOT EXISTS (
--         SELECT 1
--         FROM parametros.parametro p
--         WHERE p.tipo_parametro_id = tp.id
--     );
--
-- COMMIT;
