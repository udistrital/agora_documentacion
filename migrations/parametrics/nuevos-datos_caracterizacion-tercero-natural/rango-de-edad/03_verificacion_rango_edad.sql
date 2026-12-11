-- =============================================================================
-- Script   : 03_verificacion_rango_edad.sql
-- Proposito: Verificar el grupo RANGO_EDAD y sus cinco opciones.
-- Resultado esperado: 1 grupo, 5 opciones, 0 duplicados y 0 valores > 20.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Detalle del grupo y sus opciones (esperado: 5 filas)
-- -----------------------------------------------------------------------------
SELECT g.id       AS grupo_id,
       g.nombre   AS grupo,
       g.descripcion,
       g.codigo_abreviacion AS codigo_grupo,
       i.id       AS info_complementaria_id,
       i.nombre   AS opcion,
       i.codigo_abreviacion,
       i.tipo_de_dato,
       i.activo
FROM terceros.grupo_info_complementaria g
JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
ORDER BY i.codigo_abreviacion;

-- -----------------------------------------------------------------------------
-- 2. Conteo esperado: 1 grupo / 5 opciones
-- -----------------------------------------------------------------------------
SELECT (
           SELECT COUNT(*)
           FROM terceros.grupo_info_complementaria
           WHERE codigo_abreviacion = 'RANGO_EDAD'
       ) AS grupo,
       (
           SELECT COUNT(*)
           FROM terceros.info_complementaria i
           JOIN terceros.grupo_info_complementaria g
             ON g.id = i.grupo_info_complementaria_id
           WHERE g.codigo_abreviacion = 'RANGO_EDAD'
       ) AS opciones;

-- -----------------------------------------------------------------------------
-- 3. Deteccion de grupos duplicados (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT codigo_abreviacion, COUNT(*) AS repeticiones
FROM terceros.grupo_info_complementaria
WHERE codigo_abreviacion = 'RANGO_EDAD'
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
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
GROUP BY g.codigo_abreviacion, i.codigo_abreviacion
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 5. Verificacion de las cinco opciones esperadas (esperado: 5 filas OK)
-- -----------------------------------------------------------------------------
SELECT v.codigo_abreviacion,
       CASE WHEN i.id IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
FROM (VALUES
    ('EDAD_20_24'),
    ('EDAD_25_29'),
    ('EDAD_30_39'),
    ('EDAD_40_MAS'),
    ('EDAD_50_MAS')
) AS v(codigo_abreviacion)
LEFT JOIN terceros.grupo_info_complementaria g
  ON g.codigo_abreviacion = 'RANGO_EDAD'
LEFT JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
 AND i.codigo_abreviacion = v.codigo_abreviacion
ORDER BY v.codigo_abreviacion;

-- -----------------------------------------------------------------------------
-- 6. Validacion de mayusculas y limite de 20 caracteres (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT 'grupo.nombre' AS campo, g.nombre AS valor
FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
  AND (g.nombre <> UPPER(g.nombre)
       OR CHAR_LENGTH(g.nombre) > 20)
UNION ALL
SELECT 'grupo.descripcion', g.descripcion
FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
  AND (g.descripcion <> LOWER(g.descripcion)
       OR CHAR_LENGTH(g.descripcion) > 20)
UNION ALL
SELECT 'grupo.codigo_abreviacion', g.codigo_abreviacion
FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
  AND (g.codigo_abreviacion <> UPPER(g.codigo_abreviacion)
       OR CHAR_LENGTH(g.codigo_abreviacion) > 20)
UNION ALL
SELECT 'opcion.nombre', i.nombre
FROM terceros.info_complementaria i
JOIN terceros.grupo_info_complementaria g
  ON g.id = i.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
  AND (i.nombre <> UPPER(i.nombre)
       OR CHAR_LENGTH(i.nombre) > 20)
UNION ALL
SELECT 'opcion.codigo_abreviacion', i.codigo_abreviacion
FROM terceros.info_complementaria i
JOIN terceros.grupo_info_complementaria g
  ON g.id = i.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
  AND (i.codigo_abreviacion <> UPPER(i.codigo_abreviacion)
       OR CHAR_LENGTH(i.codigo_abreviacion) > 20);
