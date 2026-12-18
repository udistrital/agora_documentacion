SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D10: la verificación buscaba el tipo UNIDAD_MEDIDA en el área con id 4. El script de inserción
--     crea U_COMERCIO, así que siempre daba 0 filas o REVISAR. Ahora verifica U_COMERCIO y busca
--     el área por su código (UM), porque el id cambia entre ambientes.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

-- Todas las sentencias son SELECT; no modifican datos.

-- Verificación 1: conteo por tabla (esperado: 1 / 1 / 63)
SELECT
    (SELECT COUNT(*) FROM parametros.area_tipo WHERE codigo_abreviacion = 'UM') AS area_tipo,
    (SELECT COUNT(*)
     FROM parametros.tipo_parametro t
     JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
     WHERE a.codigo_abreviacion = 'UM' AND t.codigo_abreviacion = 'U_COMERCIO') AS tipo_parametro,
    (SELECT COUNT(*)
     FROM parametros.parametro p
     JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
     JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
     WHERE a.codigo_abreviacion = 'UM' AND t.codigo_abreviacion = 'U_COMERCIO') AS parametro;

-- Verificación 2: detalle del tipo (esperado: 1 fila, activo = TRUE)
SELECT t.id, t.nombre, t.codigo_abreviacion, t.activo, t.numero_orden
FROM parametros.tipo_parametro t
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'UM' AND t.codigo_abreviacion = 'U_COMERCIO';

-- Verificación 3: códigos duplicados o parámetros inactivos (esperado: 0 filas)
SELECT p.codigo_abreviacion, COUNT(*) AS repeticiones, BOOL_AND(p.activo) AS todos_activos
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'UM' AND t.codigo_abreviacion = 'U_COMERCIO'
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1 OR NOT BOOL_AND(p.activo);


-- Verificación 4 (Issue #91): identidad del tipo (esperado: 1 fila, OK)
SELECT a.id AS area_id, t.id AS tipo_id, t.nombre, t.codigo_abreviacion,
       CASE WHEN t.codigo_abreviacion = 'U_COMERCIO' AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
            THEN 'OK' ELSE 'IDENTIDAD_DISTINTA' END AS resultado
FROM parametros.area_tipo a
JOIN parametros.tipo_parametro t ON t.area_tipo_id = a.id
WHERE a.codigo_abreviacion = 'UM'
  AND (t.codigo_abreviacion = 'U_COMERCIO' OR t.nombre = 'UNIDAD DE COMERCIALIZACIÓN');

-- Verificación 5 (Issue #91): procedencia. MARCA_ISSUE_91 = creado por el cargue
-- (lo único que borra el rollback); SIN_MARCA = preexistente (se conserva).
-- Esperado: 63 MARCA_ISSUE_91 donde se creó desde cero; 63 SIN_MARCA en pruebas.
SELECT CASE WHEN strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
            THEN 'MARCA_ISSUE_91' ELSE 'SIN_MARCA' END AS procedencia,
       COUNT(*) AS unidades
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'UM' AND t.codigo_abreviacion = 'U_COMERCIO'
GROUP BY 1
ORDER BY 1;

-- Verificación 6 (Issue #91): nombres o descripciones de más de 150 caracteres
-- (esperado: 0 filas).
SELECT p.codigo_abreviacion
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'UM' AND t.codigo_abreviacion = 'U_COMERCIO'
  AND (LENGTH(p.nombre) > 150 OR LENGTH(p.descripcion) > 150);

-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: verifica un tipo que el script de inserción no crea.
-- ========================================================================
-- -- Verificación de inserción de UNIDAD_MEDIDA
-- -- Motor: PostgreSQL
-- -- Todas las sentencias son SELECT; no modifican datos.
-- -- Salida esperada:
-- --   Verificación 1: registros con nombre, código y área esperados = 1.
-- --   Verificación 2: registros con código UNIDAD_MEDIDA en el área 4 = 1.
-- --   Verificación 3: detalle con nombre/código esperados, área 4 y activo = TRUE.
-- --   Verificación 4: el orden asignado es mayor que el máximo de los otros tipos
-- --                   del área 4; se muestran también ambos máximos para revisión.
--
-- -- Verificación 1: existencia del registro esperado (esperado: 1)
-- SELECT COUNT(*) AS registros_esperados
-- FROM parametros.tipo_parametro t
-- WHERE t.nombre = 'UNIDAD DE MEDIDA'
-- >>> PROBLEMA D10: el script de inserción crea U_COMERCIO, no UNIDAD_MEDIDA
--   AND t.codigo_abreviacion = 'UNIDAD_MEDIDA'
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--   AND t.area_tipo_id = 4;
--
-- -- Verificación 2: cantidad de registros con el código en el área 4 (esperado: 1)
-- SELECT
--     COUNT(*) AS registros_con_codigo_en_area_4,
--     CASE
--         WHEN COUNT(*) = 1 THEN 'CORRECTO'
--         ELSE 'REVISAR'
--     END AS resultado
-- FROM parametros.tipo_parametro t
-- >>> PROBLEMA D10: el script de inserción crea U_COMERCIO, no UNIDAD_MEDIDA
-- WHERE t.codigo_abreviacion = 'UNIDAD_MEDIDA'
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--   AND t.area_tipo_id = 4;
--
-- -- Verificación 3: integridad y detalle del registro
-- SELECT
--     t.id,
--     t.nombre,
--     t.codigo_abreviacion,
--     t.area_tipo_id,
--     t.activo,
--     t.numero_orden,
--     CASE
--         WHEN t.nombre = 'UNIDAD DE MEDIDA'
--          AND t.codigo_abreviacion = 'UNIDAD_MEDIDA'
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--          AND t.area_tipo_id = 4
--          AND t.activo IS TRUE THEN 'CORRECTO'
--         ELSE 'REVISAR'
--     END AS resultado
-- FROM parametros.tipo_parametro t
-- WHERE t.nombre = 'UNIDAD DE MEDIDA'
-- >>> PROBLEMA D10: el script de inserción crea U_COMERCIO, no UNIDAD_MEDIDA
--    OR t.codigo_abreviacion = 'UNIDAD_MEDIDA'
-- ORDER BY t.id;
--
-- -- Verificación 4: orden dinámico respecto a los otros tipos del área 4
-- SELECT
--     t.id,
--     t.numero_orden AS numero_orden_asignado,
--     (
--         SELECT MAX(area4.numero_orden)
--         FROM parametros.tipo_parametro area4
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--         WHERE area4.area_tipo_id = 4
--     ) AS maximo_orden_area_4,
--     (
--         SELECT MAX(otro.numero_orden)
--         FROM parametros.tipo_parametro otro
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--         WHERE otro.area_tipo_id = 4
--           AND otro.id <> t.id
--     ) AS maximo_orden_otros_tipos_area_4,
--     CASE
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--         WHEN t.area_tipo_id = 4
--          AND t.numero_orden > COALESCE((
--              SELECT MAX(otro.numero_orden)
--              FROM parametros.tipo_parametro otro
-- >>> PROBLEMA D10: id fijo, cambia entre ambientes
--              WHERE otro.area_tipo_id = 4
--                AND otro.id <> t.id
--          ), 0) THEN 'CORRECTO'
--         ELSE 'REVISAR'
--     END AS resultado_orden
-- FROM parametros.tipo_parametro t
-- WHERE t.nombre = 'UNIDAD DE MEDIDA'
-- >>> PROBLEMA D10: el script de inserción crea U_COMERCIO, no UNIDAD_MEDIDA
--    OR t.codigo_abreviacion = 'UNIDAD_MEDIDA'
-- ORDER BY t.id;
