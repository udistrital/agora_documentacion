SET client_encoding TO 'UTF8';
-- =============================================================================
-- Versión única del catálogo (Issue #86, consolidada con la Issue #41).
-- Lógica de validación y reversión de la Issue #86 aplicada sobre la marca
-- [Semilla: issue #41], que es la que tienen los registros ya cargados.
-- Se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen (#82, D6).
-- =============================================================================

-- =============================================================================
-- Script   : 03_verificacion_tipo_necesidad.sql
-- Issue    : #86 - Verificación del catálogo tipo bien/servicio.
-- Catálogo : Tipo de necesidad (TIP_NEC_COT)
-- Esperado : BIEN, SERVICIO y BIENES_SERVICIOS.
-- Motor    : PostgreSQL
-- =============================================================================

-- 1. Identidad y unicidad del área.
SELECT
    COUNT(*) AS coincidencias_area,
    COUNT(*) FILTER (
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
    ) AS coincidencias_exactas,
    CASE
        WHEN COUNT(*) = 0 THEN 'FALTA'
        WHEN COUNT(*) > 1 THEN 'DUPLICADO'
        WHEN COUNT(*) FILTER (
            WHERE a.nombre = 'Gestión de Cotizaciones'
              AND a.codigo_abreviacion = 'COTIZACIONES'
        ) = 1 THEN 'OK'
        ELSE 'IDENTIDAD_INCOMPATIBLE'
    END AS resultado
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
   OR a.codigo_abreviacion = 'COTIZACIONES';

-- 2. Identidad y unicidad del tipo de parámetro.
WITH area AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
),
coincidencias AS (
    SELECT t.*
    FROM parametros.tipo_parametro t
    JOIN area a ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'TIP_NEC_COT'
       OR t.nombre = 'Tipo de necesidad'
)
SELECT
    COUNT(*) AS coincidencias_tipo,
    COUNT(*) FILTER (
        WHERE t.codigo_abreviacion = 'TIP_NEC_COT'
          AND t.nombre = 'Tipo de necesidad'
    ) AS coincidencias_exactas,
    CASE
        WHEN COUNT(*) = 0 THEN 'FALTA'
        WHEN COUNT(*) > 1 THEN 'DUPLICADO'
        WHEN COUNT(*) FILTER (
            WHERE t.codigo_abreviacion = 'TIP_NEC_COT'
              AND t.nombre = 'Tipo de necesidad'
        ) = 1 THEN 'OK'
        ELSE 'IDENTIDAD_INCOMPATIBLE'
    END AS resultado
FROM coincidencias t;

-- 3. Validación individual de los parámetros esperados.
WITH esperados(codigo, nombre, numero_orden) AS (
    VALUES
        ('BIEN', 'Bien', 1),
        ('SERVICIO', 'Servicio', 2),
        ('BIENES_SERVICIOS', 'Bienes y servicios', 3)
),
area AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
),
catalogo AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    JOIN area a ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'TIP_NEC_COT'
      AND t.nombre = 'Tipo de necesidad'
)
SELECT
    e.codigo,
    e.nombre AS nombre_esperado,
    e.numero_orden AS orden_esperado,
    COUNT(p.id) AS coincidencias,
    COUNT(p.id) FILTER (
        WHERE p.codigo_abreviacion = e.codigo
          AND p.nombre = e.nombre
    ) AS coincidencias_exactas,
    MAX(p.nombre) AS nombre_encontrado,
    MAX(p.numero_orden) AS orden_encontrado,
    CASE
        WHEN COUNT(p.id) = 0 THEN 'FALTA'
        WHEN COUNT(p.id) > 1 THEN 'DUPLICADO'
        WHEN COUNT(p.id) FILTER (
            WHERE p.codigo_abreviacion = e.codigo
              AND p.nombre = e.nombre
        ) <> 1 THEN 'IDENTIDAD_INCOMPATIBLE'
        WHEN MAX(p.numero_orden) IS DISTINCT FROM e.numero_orden
            THEN 'ORDEN_DISTINTO'
        WHEN BOOL_OR(p.activo IS DISTINCT FROM TRUE)
            THEN 'INACTIVO'
        WHEN BOOL_OR(
            strpos(
                COALESCE(p.descripcion, ''),
                '[Semilla: issue #41]'
            ) > 0
        ) THEN 'ISSUE_41'
        ELSE 'SIN_MARCA_ISSUE_41'
    END AS resultado
FROM esperados e
LEFT JOIN catalogo c ON TRUE
LEFT JOIN parametros.parametro p
    ON p.tipo_parametro_id = c.id
   AND (
       p.codigo_abreviacion = e.codigo
       OR p.nombre = e.nombre
   )
GROUP BY e.codigo, e.nombre, e.numero_orden
ORDER BY e.numero_orden;

-- 4. Conteo total de parámetros en el catálogo.
WITH area AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
),
catalogo AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    JOIN area a ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'TIP_NEC_COT'
      AND t.nombre = 'Tipo de necesidad'
)
SELECT
    COUNT(p.id) AS cantidad_encontrada,
    3 AS cantidad_esperada,
    CASE
        WHEN COUNT(p.id) = 3 THEN 'OK'
        ELSE 'REVISAR'
    END AS resultado
FROM catalogo c
LEFT JOIN parametros.parametro p
    ON p.tipo_parametro_id = c.id;

-- 5. Duplicados por código o nombre dentro del catálogo.
WITH area AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
),
catalogo AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    JOIN area a ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'TIP_NEC_COT'
      AND t.nombre = 'Tipo de necesidad'
)
SELECT
    'CODIGO' AS criterio,
    p.codigo_abreviacion AS valor,
    COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN catalogo c ON c.id = p.tipo_parametro_id
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1

UNION ALL

SELECT
    'NOMBRE' AS criterio,
    p.nombre AS valor,
    COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN catalogo c ON c.id = p.tipo_parametro_id
GROUP BY p.nombre
HAVING COUNT(*) > 1;
