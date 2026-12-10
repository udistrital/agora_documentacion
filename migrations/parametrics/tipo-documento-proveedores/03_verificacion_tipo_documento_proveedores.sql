SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 03_verificacion_tipo_documento_proveedores.sql
-- Propósito: Verificar el catálogo de tipos de documento de proveedores.
-- Esperado : 1 área, 1 tipo de parámetro y 3 valores activos.
--
-- Registro real en intranet (parametros_crud, 2026-12-03):
--   area_tipo:      PROVEEDORES = 41
--   tipo_parametro: TIP_DOC_PROV = 247
--   parametro:      RUT = 8451, RUP = 8452, DECLARACION_RENTA = 8453
--
-- En otros entornos los IDs pueden cambiar; el MF debe configurarse con los
-- IDs que imprima la consulta 1 de este script.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Detalle del catálogo y IDs para las variables de entorno del MF
--    Esperado: 3 filas.
-- -----------------------------------------------------------------------------
SELECT a.id       AS area_tipo_id,
       a.nombre   AS area,
       a.codigo_abreviacion AS codigo_area,
       t.id       AS tipo_parametro_id,
       t.nombre   AS tipo_parametro,
       t.codigo_abreviacion AS codigo_tipo,
       p.id       AS parametro_id,
       p.nombre   AS parametro,
       p.codigo_abreviacion,
       p.numero_orden,
       p.activo
FROM parametros.area_tipo a
JOIN parametros.tipo_parametro t ON t.area_tipo_id = a.id
JOIN parametros.parametro p ON p.tipo_parametro_id = t.id
WHERE a.nombre = 'Gestión de Proveedores'
  AND a.codigo_abreviacion = 'PROVEEDORES'
  AND t.codigo_abreviacion = 'TIP_DOC_PROV'
ORDER BY p.numero_orden;

-- -----------------------------------------------------------------------------
-- 2. Comparación uno a uno contra los valores esperados
-- -----------------------------------------------------------------------------
WITH esperados(codigo_abreviacion, nombre, numero_orden) AS (
  VALUES
    ('RUT', 'RUT', 1),
    ('RUP', 'RUP', 2),
    ('DECLARACION_RENTA', 'Declaración de renta', 3)
)
SELECT e.codigo_abreviacion,
       e.nombre AS nombre_esperado,
       e.numero_orden AS orden_esperado,
       p.nombre AS nombre_encontrado,
       p.numero_orden AS orden_encontrado,
       p.id AS parametro_id,
       CASE WHEN p.id IS NULL THEN 'FALTA'
            WHEN p.nombre <> e.nombre THEN 'NOMBRE_DISTINTO'
            WHEN p.numero_orden <> e.numero_orden THEN 'ORDEN_DISTINTO'
            WHEN NOT p.activo THEN 'INACTIVO'
            ELSE 'OK' END AS resultado
FROM esperados e
LEFT JOIN parametros.area_tipo a
  ON a.nombre = 'Gestión de Proveedores'
 AND a.codigo_abreviacion = 'PROVEEDORES'
LEFT JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id
 AND t.codigo_abreviacion = 'TIP_DOC_PROV'
LEFT JOIN parametros.parametro p
  ON p.tipo_parametro_id = t.id
 AND p.codigo_abreviacion = e.codigo_abreviacion
ORDER BY e.numero_orden;

-- -----------------------------------------------------------------------------
-- 3. Conteo esperado: 1 área, 1 tipo, 3 parámetros
-- -----------------------------------------------------------------------------
SELECT (
           SELECT COUNT(*)
           FROM parametros.area_tipo
           WHERE nombre = 'Gestión de Proveedores'
             AND codigo_abreviacion = 'PROVEEDORES'
       ) AS areas,
       (
           SELECT COUNT(*)
           FROM parametros.tipo_parametro t
           JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
           WHERE a.codigo_abreviacion = 'PROVEEDORES'
             AND t.codigo_abreviacion = 'TIP_DOC_PROV'
       ) AS tipos,
       (
           SELECT COUNT(*)
           FROM parametros.parametro p
           JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
           JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
           WHERE a.codigo_abreviacion = 'PROVEEDORES'
             AND t.codigo_abreviacion = 'TIP_DOC_PROV'
       ) AS parametros,
       1 AS areas_esperadas,
       1 AS tipos_esperados,
       3 AS parametros_esperados;

-- -----------------------------------------------------------------------------
-- 4. Duplicados por código o nombre dentro del catálogo (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT 'CODIGO' AS criterio,
       p.codigo_abreviacion AS valor,
       COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'PROVEEDORES'
  AND t.codigo_abreviacion = 'TIP_DOC_PROV'
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1
UNION ALL
SELECT 'NOMBRE' AS criterio,
       p.nombre AS valor,
       COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'PROVEEDORES'
  AND t.codigo_abreviacion = 'TIP_DOC_PROV'
GROUP BY p.nombre
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 5. Códigos que no deben pertenecer al catálogo en este alcance
--    (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT p.codigo_abreviacion, p.nombre
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'PROVEEDORES'
  AND t.codigo_abreviacion = 'TIP_DOC_PROV'
  AND p.codigo_abreviacion NOT IN ('RUT', 'RUP', 'DECLARACION_RENTA');
