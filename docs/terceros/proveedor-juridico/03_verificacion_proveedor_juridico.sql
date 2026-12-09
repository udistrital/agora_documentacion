-- =============================================================================
-- Script   : 03_verificacion_proveedor_juridico.sql
-- Proposito: Verificar el grupo PROVEEDOR_JURIDICO y sus 5 opciones.
-- Resultado esperado: 1 grupo, 5 opciones, 0 duplicados.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Detalle del grupo y sus opciones (esperado: 5 filas)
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
-- 2. Conteo esperado: 1 grupo / 5 opciones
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
-- 5. Verificacion de las 5 opciones esperadas (esperado: 5 filas)
-- -----------------------------------------------------------------------------
SELECT v.codigo_abreviacion,
       CASE WHEN i.id IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
FROM (VALUES
    ('SITIO_WEB'),
    ('ACTIVIDAD_PRINCIPAL'),
    ('CARGO_REPRESENTANTE'),
    ('TIPO_CONF_CUENTA'),
    ('CALIDAD_GRAN_CONTRIB')
) AS v(codigo_abreviacion)
LEFT JOIN terceros.grupo_info_complementaria g
  ON g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
LEFT JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
 AND i.codigo_abreviacion = v.codigo_abreviacion
ORDER BY v.codigo_abreviacion;
