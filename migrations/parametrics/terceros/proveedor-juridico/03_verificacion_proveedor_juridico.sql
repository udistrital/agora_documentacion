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
-- Script   : 03_verificacion_proveedor_juridico.sql
-- Proposito: Verificar el grupo PROVEEDOR_JURIDICO y sus 6 opciones.
-- Resultado esperado: 1 grupo, 6 opciones, 0 duplicados.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Detalle del grupo y sus opciones (esperado: 6 filas)
-- -----------------------------------------------------------------------------
SELECT g.id       AS grupo_id,
       g.nombre   AS grupo,
       g.codigo_abreviacion AS codigo_grupo,
       i.id       AS info_complementaria_id,
       i.nombre   AS opcion,
       i.codigo_abreviacion,
       i.tipo_de_dato,
       i.activo
FROM terceros.grupo_info_complementaria g
JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
ORDER BY i.codigo_abreviacion;

-- -----------------------------------------------------------------------------
-- 2. Conteo esperado: 1 grupo / 6 opciones
-- -----------------------------------------------------------------------------
SELECT (
           SELECT COUNT(*)
           FROM terceros.grupo_info_complementaria
           WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
       ) AS grupo,
       (
           SELECT COUNT(*)
           FROM terceros.info_complementaria i
           JOIN terceros.grupo_info_complementaria g
             ON g.id = i.grupo_info_complementaria_id
           WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
       ) AS opciones;

-- -----------------------------------------------------------------------------
-- 3. Deteccion de grupos duplicados (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT codigo_abreviacion, COUNT(*) AS repeticiones
FROM terceros.grupo_info_complementaria
WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
GROUP BY codigo_abreviacion
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 4. Deteccion de opciones duplicadas dentro del grupo (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT g.codigo_abreviacion AS codigo_grupo,
       i.codigo_abreviacion AS codigo_opcion,
       COUNT(*) AS repeticiones
FROM terceros.info_complementaria i
JOIN terceros.grupo_info_complementaria g
  ON g.id = i.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
GROUP BY g.codigo_abreviacion, i.codigo_abreviacion
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 5. Verificacion de las 6 opciones esperadas (esperado: 6 filas)
-- -----------------------------------------------------------------------------
SELECT v.codigo_abreviacion,
       CASE WHEN i.id IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
FROM (VALUES
    ('SITIO_WEB'),
    ('ACTIVIDAD_PRINCIPAL'),
    ('CARGO_REPRESENTANTE'),
    ('TIPO_CONF_CUENTA'),
    ('CALIDAD_GRAN_CONTRIB'),
    ('APLICA_RUP')
) AS v(codigo_abreviacion)
LEFT JOIN terceros.grupo_info_complementaria g
  ON g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
LEFT JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
 AND i.codigo_abreviacion = v.codigo_abreviacion
ORDER BY v.codigo_abreviacion;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: espera 5 opciones y son 6.
-- ========================================================================
-- -- =============================================================================
-- -- Script   : 03_verificacion_proveedor_juridico.sql
-- >>> PROBLEMA D9: son 6 con APLICA_RUP
-- -- Proposito: Verificar el grupo PROVEEDOR_JURIDICO y sus 5 opciones.
-- >>> PROBLEMA D9: son 6 con APLICA_RUP
-- -- Resultado esperado: 1 grupo, 5 opciones, 0 duplicados.
-- -- =============================================================================
--
-- -- -----------------------------------------------------------------------------
-- >>> PROBLEMA D9: son 6 con APLICA_RUP
-- -- 1. Detalle del grupo y sus opciones (esperado: 5 filas)
-- -- -----------------------------------------------------------------------------
-- SELECT g.id       AS grupo_id,
--        g.nombre   AS grupo,
--        g.codigo_abreviacion AS codigo_grupo,
--        i.id       AS info_complementaria_id,
--        i.nombre   AS opcion,
--        i.codigo_abreviacion,
--        i.tipo_de_dato,
--        i.activo
-- FROM terceros.grupo_info_complementaria g
-- JOIN terceros.info_complementaria i
--   ON i.grupo_info_complementaria_id = g.id
-- WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
-- ORDER BY i.codigo_abreviacion;
--
-- -- -----------------------------------------------------------------------------
-- >>> PROBLEMA D9: son 6 con APLICA_RUP
-- -- 2. Conteo esperado: 1 grupo / 5 opciones
-- -- -----------------------------------------------------------------------------
-- SELECT (
--            SELECT COUNT(*)
--            FROM terceros.grupo_info_complementaria
--            WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
--        ) AS grupo,
--        (
--            SELECT COUNT(*)
--            FROM terceros.info_complementaria i
--            JOIN terceros.grupo_info_complementaria g
--              ON g.id = i.grupo_info_complementaria_id
--            WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
--        ) AS opciones;
--
-- -- -----------------------------------------------------------------------------
-- -- 3. Deteccion de grupos duplicados (esperado: 0 filas)
-- -- -----------------------------------------------------------------------------
-- SELECT codigo_abreviacion, COUNT(*) AS repeticiones
-- FROM terceros.grupo_info_complementaria
-- WHERE codigo_abreviacion = 'PROVEEDOR_JURIDICO'
-- GROUP BY codigo_abreviacion
-- HAVING COUNT(*) > 1;
--
-- -- -----------------------------------------------------------------------------
-- -- 4. Deteccion de opciones duplicadas dentro del grupo (esperado: 0 filas)
-- -- -----------------------------------------------------------------------------
-- SELECT g.codigo_abreviacion AS codigo_grupo,
--        i.codigo_abreviacion AS codigo_opcion,
--        COUNT(*) AS repeticiones
-- FROM terceros.info_complementaria i
-- JOIN terceros.grupo_info_complementaria g
--   ON g.id = i.grupo_info_complementaria_id
-- WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
-- GROUP BY g.codigo_abreviacion, i.codigo_abreviacion
-- HAVING COUNT(*) > 1;
--
-- -- -----------------------------------------------------------------------------
-- >>> PROBLEMA D9: son 6 con APLICA_RUP
-- -- 5. Verificacion de las 5 opciones esperadas (esperado: 5 filas)
-- -- -----------------------------------------------------------------------------
-- SELECT v.codigo_abreviacion,
--        CASE WHEN i.id IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
-- FROM (VALUES
--     ('SITIO_WEB'),
--     ('ACTIVIDAD_PRINCIPAL'),
--     ('CARGO_REPRESENTANTE'),
--     ('TIPO_CONF_CUENTA'),
-- >>> PROBLEMA D9: falta APLICA_RUP después de esta opción
--     ('CALIDAD_GRAN_CONTRIB')
-- ) AS v(codigo_abreviacion)
-- LEFT JOIN terceros.grupo_info_complementaria g
--   ON g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
-- LEFT JOIN terceros.info_complementaria i
--   ON i.grupo_info_complementaria_id = g.id
--  AND i.codigo_abreviacion = v.codigo_abreviacion
-- ORDER BY v.codigo_abreviacion;
