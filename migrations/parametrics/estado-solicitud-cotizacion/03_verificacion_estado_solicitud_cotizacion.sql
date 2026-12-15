SET client_encoding TO 'UTF8';
-- =============================================================================
-- Versión única del catálogo (Issue #86, consolidada con la Issue #41).
-- Lógica de validación y reversión de la Issue #86 aplicada sobre la marca
-- [Semilla: issue #41], que es la que tienen los registros ya cargados.
-- Se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen (#82, D6).
-- =============================================================================

-- =============================================================================
-- Script   : 03_verificacion_estado_solicitud_cotizacion.sql
-- Issue    : #86 - Verificación de estados de solicitud.
-- Catálogo : Estado de solicitud de cotización (EST_SOL_COT)
-- Estado   : Valores propuestos, pendientes de aprobación funcional.
-- Esperado : 9 valores propuestos.
-- =============================================================================

-- 1. Identidad y unicidad del área y del tipo.
SELECT
    'AREA' AS elemento,
    COUNT(*) AS coincidencias,
    COUNT(*) FILTER (
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
    ) AS coincidencias_exactas,
    CASE
        WHEN COUNT(*) = 1
         AND COUNT(*) FILTER (
             WHERE a.nombre = 'Gestión de Cotizaciones'
               AND a.codigo_abreviacion = 'COTIZACIONES'
         ) = 1
        THEN 'OK'
        ELSE 'REVISAR'
    END AS resultado
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
   OR a.codigo_abreviacion = 'COTIZACIONES'

UNION ALL

SELECT
    'TIPO_EST_SOL_COT',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE t.nombre = 'Estado de solicitud de cotización'
          AND t.codigo_abreviacion = 'EST_SOL_COT'
    ),
    CASE
        WHEN COUNT(*) = 1
         AND COUNT(*) FILTER (
             WHERE t.nombre = 'Estado de solicitud de cotización'
               AND t.codigo_abreviacion = 'EST_SOL_COT'
         ) = 1
        THEN 'OK'
        ELSE 'REVISAR'
    END
FROM parametros.tipo_parametro t
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND (
      t.nombre = 'Estado de solicitud de cotización'
      OR t.codigo_abreviacion = 'EST_SOL_COT'
  );

-- 2. Todos los parámetros encontrados en el catálogo.
-- Permite identificar también valores adicionales no contemplados.
SELECT
    a.nombre AS area,
    a.codigo_abreviacion AS codigo_area,
    t.nombre AS tipo_parametro,
    t.codigo_abreviacion AS codigo_tipo,
    p.id AS parametro_id,
    p.nombre AS parametro,
    p.codigo_abreviacion,
    p.numero_orden,
    p.activo,
    CASE
        WHEN strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #41]') > 0
        THEN 'MARCA_ISSUE_41'
        ELSE 'SIN_MARCA_ISSUE_41'
    END AS marca
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Estado de solicitud de cotización'
  AND t.codigo_abreviacion = 'EST_SOL_COT'
ORDER BY p.numero_orden, p.codigo_abreviacion;

-- 3. Comparación individual de los nueve valores esperados.
-- Distingue parámetros creados por issue #41 de parámetros preexistentes.
WITH esperados(codigo_abreviacion, nombre, numero_orden) AS (
    VALUES
        ('BORRADOR', 'Borrador', 1),
        ('PUBLICADA', 'Publicada', 2),
        ('ABIERTA', 'Abierta', 3),
        ('CERRADA', 'Cerrada', 4),
        ('EN_EVALUACION', 'En evaluación', 5),
        ('SELECCIONADA', 'Seleccionada', 6),
        ('VALIDADA', 'Validada', 7),
        ('DESIERTA', 'Desierta', 8),
        ('CANCELADA', 'Cancelada', 9)
)
SELECT
    e.codigo_abreviacion AS codigo_esperado,
    e.nombre AS nombre_esperado,
    e.numero_orden AS orden_esperado,
    p.codigo_abreviacion AS codigo_encontrado,
    p.nombre AS nombre_encontrado,
    p.numero_orden AS orden_encontrado,
    p.activo,
    CASE
        WHEN t.id IS NULL THEN 'TIPO_NO_EXISTE'
        WHEN p.id IS NULL THEN 'FALTA'
        WHEN p.codigo_abreviacion IS DISTINCT FROM e.codigo_abreviacion
          OR p.nombre IS DISTINCT FROM e.nombre
            THEN 'IDENTIDAD_DISTINTA'
        WHEN p.numero_orden IS DISTINCT FROM e.numero_orden
            THEN 'ORDEN_DISTINTO'
        WHEN p.activo IS DISTINCT FROM TRUE
            THEN 'INACTIVO'
        WHEN strpos(
            COALESCE(p.descripcion, ''),
            '[Semilla: issue #41]'
        ) > 0 THEN 'OK_SEMILLA'
        ELSE 'OK_PREEXISTENTE'
    END AS resultado
FROM esperados e
LEFT JOIN parametros.area_tipo a
    ON a.nombre = 'Gestión de Cotizaciones'
   AND a.codigo_abreviacion = 'COTIZACIONES'
LEFT JOIN parametros.tipo_parametro t
    ON t.area_tipo_id = a.id
   AND t.nombre = 'Estado de solicitud de cotización'
   AND t.codigo_abreviacion = 'EST_SOL_COT'
LEFT JOIN parametros.parametro p
    ON p.tipo_parametro_id = t.id
   AND (
       p.codigo_abreviacion = e.codigo_abreviacion
       OR p.nombre = e.nombre
   )
ORDER BY e.numero_orden;

-- 4. Cantidad total de parámetros del catálogo.
-- Debe ser 9; un valor superior puede indicar parámetros adicionales.
SELECT
    COUNT(*) AS cantidad_encontrada,
    9 AS cantidad_esperada,
    CASE
        WHEN COUNT(*) = 9 THEN 'OK'
        ELSE 'REVISAR'
    END AS resultado
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Estado de solicitud de cotización'
  AND t.codigo_abreviacion = 'EST_SOL_COT';

-- 5. Parámetros adicionales no contemplados en los nueve esperados.
SELECT
    p.id,
    p.nombre,
    p.codigo_abreviacion,
    p.numero_orden
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Estado de solicitud de cotización'
  AND t.codigo_abreviacion = 'EST_SOL_COT'
  AND NOT (
      COALESCE(p.codigo_abreviacion IN (
          'BORRADOR', 'PUBLICADA', 'ABIERTA', 'CERRADA',
          'EN_EVALUACION', 'SELECCIONADA', 'VALIDADA',
          'DESIERTA', 'CANCELADA'
      ), FALSE)
      OR
      COALESCE(p.nombre IN (
          'Borrador', 'Publicada', 'Abierta', 'Cerrada',
          'En evaluación', 'Seleccionada', 'Validada',
          'Desierta', 'Cancelada'
      ), FALSE)
  );

-- 6. Duplicados por código o nombre dentro del tipo.
-- El resultado esperado es cero filas.

SELECT
    'CODIGO' AS criterio,
    p.codigo_abreviacion AS valor,
    COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Estado de solicitud de cotización'
  AND t.codigo_abreviacion = 'EST_SOL_COT'
  AND p.codigo_abreviacion IS NOT NULL
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1

UNION ALL

SELECT
    'NOMBRE',
    p.nombre,
    COUNT(*)
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.nombre = 'Estado de solicitud de cotización'
  AND t.codigo_abreviacion = 'EST_SOL_COT'
GROUP BY p.nombre
HAVING COUNT(*) > 1;
