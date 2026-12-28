SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 03_verificacion_tarifas_iva.sql
-- Issue    : #41; ampliado en la #122. Solo lectura.
-- Catálogo : Tarifa de IVA (TARIFA_IVA_COT)
-- Esperado : 7 valores OK.
-- =============================================================================

-- 1. Comparación de cada valor esperado. Las 7 filas deben decir OK.
WITH esperados(orden, codigo, nombre) AS (VALUES
    (1, 'IVA_05', '5 %'),
    (2, 'IVA_19', '19 %'),
    (3, 'IVA_00', 'Tarifa de Cero'),
    (4, 'IVA_EXENTO', 'Exento'),
    (5, 'IVA_04', '4 %'),
    (6, 'IVA_10', '10 %'),
    (7, 'IVA_16', '16 %')
), catalogo AS (
    SELECT p.* FROM parametros.parametro p
    JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'TARIFA_IVA_COT'
)
SELECT e.orden, e.codigo, e.nombre, c.id, c.activo,
       CASE WHEN c.id IS NULL THEN 'FALTA'
            WHEN c.nombre IS DISTINCT FROM e.nombre THEN 'NOMBRE_DISTINTO'
            WHEN c.numero_orden IS DISTINCT FROM e.orden THEN 'ORDEN_DISTINTO'
            WHEN NOT c.activo THEN 'INACTIVO'
            ELSE 'OK' END AS resultado
FROM esperados e LEFT JOIN catalogo c ON c.codigo_abreviacion = e.codigo
ORDER BY e.orden;

-- 2. Contenido completo del catálogo.
SELECT p.id, p.codigo_abreviacion, p.nombre, p.numero_orden, p.activo, p.descripcion,
       p.fecha_creacion, p.fecha_modificacion
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'TARIFA_IVA_COT'
ORDER BY p.numero_orden, p.id;

-- 3. Resumen: 7 activos, 0 inactivos, 0 repetidos.
SELECT COUNT(*) FILTER (WHERE p.activo) AS activos,
       COUNT(*) FILTER (WHERE NOT p.activo) AS inactivos,
       COUNT(*) - COUNT(DISTINCT p.codigo_abreviacion) AS codigos_repetidos,
       COUNT(*) - COUNT(DISTINCT p.nombre) AS nombres_repetidos
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'TARIFA_IVA_COT';
