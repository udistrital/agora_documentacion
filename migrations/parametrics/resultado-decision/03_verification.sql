SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script    : 03_verification.sql
-- Issue     : #91
-- Catalogo  : Resultado de la decisión (RES_DEC_COT)
-- Objetivo  : Verificar identidad, valores, procedencia y duplicados.
-- Estado    : lista pendiente de confirmación; ajustar con 01 y 02.
-- Motor     : PostgreSQL
-- Tipo      : Solo lectura
-- =============================================================================


-- =============================================================================
-- 1. IDENTIDAD DEL AREA Y DEL TIPO
-- Busca el tipo por codigo o por nombre para detectar diferencias de identidad.
-- =============================================================================

SELECT
    a.id AS area_id,
    a.nombre AS area_nombre,
    a.codigo_abreviacion AS area_codigo,
    a.activo AS area_activa,
    t.id AS tipo_parametro_id,
    t.nombre AS tipo_nombre,
    t.codigo_abreviacion AS tipo_codigo,
    t.activo AS tipo_activo,
    CASE
        WHEN t.id IS NULL THEN 'TIPO_NO_ENCONTRADO'
        WHEN t.codigo_abreviacion = 'RES_DEC_COT'
         AND t.nombre = 'Resultado de la decisión'
            THEN 'OK'
        ELSE 'TIPO_IDENTIDAD_DISTINTA'
    END AS resultado
FROM parametros.area_tipo a
LEFT JOIN parametros.tipo_parametro t
    ON t.area_tipo_id = a.id
   AND (
       t.codigo_abreviacion = 'RES_DEC_COT'
       OR t.nombre = 'Resultado de la decisión'
   )
WHERE a.codigo_abreviacion = 'COTIZACIONES'
   OR a.nombre = 'Gestión de Cotizaciones'
ORDER BY a.id, t.id;


-- =============================================================================
-- 2. IDENTIDAD Y EXISTENCIA DE LOS PARAMETROS ESPERADOS
-- Detecta ausencia, identidad diferente, inactividad y coincidencias multiples.
-- =============================================================================

WITH area_objetivo AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.codigo_abreviacion = 'COTIZACIONES'
      AND a.nombre = 'Gestión de Cotizaciones'
),
tipos_candidatos AS (
    SELECT t.id, t.codigo_abreviacion, t.nombre
    FROM parametros.tipo_parametro t
    INNER JOIN area_objetivo a
        ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
       OR t.nombre = 'Resultado de la decisión'
),
tipo_exacto AS (
    SELECT t.id
    FROM tipos_candidatos t
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
      AND t.nombre = 'Resultado de la decisión'
),
esperados(codigo_esperado, nombre_esperado, orden_esperado) AS (
    VALUES
        ('APROBADO', 'Aprobado', 1),
        ('RECHAZADO', 'Rechazado', 2)
)
SELECT
    e.codigo_esperado,
    e.nombre_esperado,
    e.orden_esperado,
    p.codigo_abreviacion AS codigo_encontrado,
    p.nombre AS nombre_encontrado,
    p.numero_orden AS orden_encontrado,
    p.activo,
    COALESCE(p.coincidencias, 0) AS coincidencias,
    CASE
        WHEN NOT EXISTS (SELECT 1 FROM area_objetivo)
            THEN 'AREA_NO_ENCONTRADA'
        WHEN NOT EXISTS (SELECT 1 FROM tipos_candidatos)
            THEN 'TIPO_NO_ENCONTRADO'
        WHEN NOT EXISTS (SELECT 1 FROM tipo_exacto)
            THEN 'TIPO_IDENTIDAD_DISTINTA'
        WHEN p.id IS NULL
            THEN 'PARAMETRO_NO_ENCONTRADO'
        WHEN p.coincidencias > 1
            THEN 'COINCIDENCIA_MULTIPLE'
        WHEN p.codigo_abreviacion IS DISTINCT FROM e.codigo_esperado
            THEN 'CODIGO_DISTINTO'
        WHEN p.nombre IS DISTINCT FROM e.nombre_esperado
            THEN 'NOMBRE_DISTINTO'
        WHEN p.numero_orden IS DISTINCT FROM e.orden_esperado
            THEN 'ORDEN_DISTINTO'
        WHEN p.activo IS DISTINCT FROM TRUE
            THEN 'INACTIVO'
        ELSE 'OK'
    END AS resultado
FROM esperados e
LEFT JOIN LATERAL (
    SELECT
        p.id,
        p.codigo_abreviacion,
        p.nombre,
        p.numero_orden,
        p.activo,
        COUNT(*) OVER () AS coincidencias
    FROM parametros.parametro p
    INNER JOIN tipos_candidatos t
        ON t.id = p.tipo_parametro_id
    WHERE p.codigo_abreviacion = e.codigo_esperado
       OR p.nombre = e.nombre_esperado
    ORDER BY p.id
) p ON TRUE
ORDER BY e.orden_esperado, p.id;


-- =============================================================================
-- 3. PARAMETROS ADICIONALES
-- Detecta valores inesperados, incluidos codigo o nombre NULL.
-- =============================================================================

WITH area_objetivo AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.codigo_abreviacion = 'COTIZACIONES'
      AND a.nombre = 'Gestión de Cotizaciones'
),
tipo_exacto AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    INNER JOIN area_objetivo a
        ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
      AND t.nombre = 'Resultado de la decisión'
)
SELECT
    p.id AS parametro_id,
    p.codigo_abreviacion,
    p.nombre,
    p.numero_orden,
    p.activo
FROM parametros.parametro p
INNER JOIN tipo_exacto t
    ON t.id = p.tipo_parametro_id
WHERE p.codigo_abreviacion IS DISTINCT FROM 'APROBADO'
  AND p.codigo_abreviacion IS DISTINCT FROM 'RECHAZADO'
  AND p.nombre IS DISTINCT FROM 'Aprobado'
  AND p.nombre IS DISTINCT FROM 'Rechazado'
ORDER BY p.numero_orden, p.id;


-- =============================================================================
-- 4. DUPLICADOS POR CODIGO
-- Excluye codigos NULL porque no representan un codigo identificable.
-- =============================================================================

WITH area_objetivo AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.codigo_abreviacion = 'COTIZACIONES'
      AND a.nombre = 'Gestión de Cotizaciones'
),
tipo_exacto AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    INNER JOIN area_objetivo a
        ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
      AND t.nombre = 'Resultado de la decisión'
)
SELECT
    p.codigo_abreviacion,
    COUNT(*) AS cantidad
FROM parametros.parametro p
INNER JOIN tipo_exacto t
    ON t.id = p.tipo_parametro_id
WHERE p.codigo_abreviacion IS NOT NULL
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1
ORDER BY p.codigo_abreviacion;


-- =============================================================================
-- 5. DUPLICADOS POR NOMBRE
-- =============================================================================

WITH area_objetivo AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.codigo_abreviacion = 'COTIZACIONES'
      AND a.nombre = 'Gestión de Cotizaciones'
),
tipo_exacto AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    INNER JOIN area_objetivo a
        ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
      AND t.nombre = 'Resultado de la decisión'
)
SELECT
    p.nombre,
    COUNT(*) AS cantidad
FROM parametros.parametro p
INNER JOIN tipo_exacto t
    ON t.id = p.tipo_parametro_id
GROUP BY p.nombre
HAVING COUNT(*) > 1
ORDER BY p.nombre;


-- =============================================================================
-- 6. CONTEO DE VALORES ESPERADOS Y ADICIONALES
-- =============================================================================

WITH area_objetivo AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.codigo_abreviacion = 'COTIZACIONES'
      AND a.nombre = 'Gestión de Cotizaciones'
),
tipo_exacto AS (
    SELECT t.id
    FROM parametros.tipo_parametro t
    INNER JOIN area_objetivo a
        ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
      AND t.nombre = 'Resultado de la decisión'
)
SELECT
    COUNT(*) FILTER (
        WHERE p.codigo_abreviacion = 'APROBADO'
    ) AS cantidad_aprobado,
    COUNT(*) FILTER (
        WHERE p.codigo_abreviacion = 'RECHAZADO'
    ) AS cantidad_rechazado,
    COUNT(*) FILTER (
        WHERE p.codigo_abreviacion IN (
            'APROBADO',
            'RECHAZADO'
        )
    ) AS total_esperado_encontrado,
    COUNT(*) FILTER (
        WHERE p.codigo_abreviacion NOT IN (
            'APROBADO',
            'RECHAZADO'
        )
           OR p.codigo_abreviacion IS NULL
    ) AS total_adicional
FROM parametros.parametro p
INNER JOIN tipo_exacto t
    ON t.id = p.tipo_parametro_id;


-- =============================================================================
-- 7. DUPLICADOS DEL TIPO DE PARAMETRO
-- Verifica duplicados por codigo y por nombre de forma independiente.
-- =============================================================================

WITH area_objetivo AS (
    SELECT a.id
    FROM parametros.area_tipo a
    WHERE a.codigo_abreviacion = 'COTIZACIONES'
      AND a.nombre = 'Gestión de Cotizaciones'
),
tipos_candidatos AS (
    SELECT
        t.id,
        t.codigo_abreviacion,
        t.nombre
    FROM parametros.tipo_parametro t
    INNER JOIN area_objetivo a
        ON a.id = t.area_tipo_id
    WHERE t.codigo_abreviacion = 'RES_DEC_COT'
       OR t.nombre = 'Resultado de la decisión'
),
duplicados AS (
    SELECT
        'CODIGO' AS criterio,
        codigo_abreviacion AS valor,
        COUNT(*) AS cantidad
    FROM tipos_candidatos
    WHERE codigo_abreviacion = 'RES_DEC_COT'
    GROUP BY codigo_abreviacion
    HAVING COUNT(*) > 1

    UNION ALL

    SELECT
        'NOMBRE' AS criterio,
        nombre AS valor,
        COUNT(*) AS cantidad
    FROM tipos_candidatos
    WHERE nombre = 'Resultado de la decisión'
    GROUP BY nombre
    HAVING COUNT(*) > 1
)
SELECT criterio, valor, cantidad
FROM duplicados
ORDER BY criterio;


-- =============================================================================
-- 8. PROCEDENCIA
-- Los registros cargados por la Issue #91 llevan la marca [Semilla: issue #91].
-- =============================================================================

SELECT
    p.id AS parametro_id,
    p.codigo_abreviacion,
    p.nombre,
    CASE
        WHEN strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
            THEN 'MARCA_ISSUE_91'
        ELSE 'SIN_MARCA_ISSUE_91'
    END AS procedencia
FROM parametros.parametro p
INNER JOIN parametros.tipo_parametro t
    ON t.id = p.tipo_parametro_id
INNER JOIN parametros.area_tipo a
    ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'COTIZACIONES'
  AND a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'RES_DEC_COT'
ORDER BY p.numero_orden, p.id;
