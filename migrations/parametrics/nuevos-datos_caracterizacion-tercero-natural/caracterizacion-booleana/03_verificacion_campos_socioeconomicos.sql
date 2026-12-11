-- =============================================================================
-- Script   : 03_verificacion_campos_socioeconomicos.sql
-- Proposito: Verificar los tres campos agregados al grupo existente Grupo_9.
-- Resultado esperado: 3 campos encontrados, 0 duplicados.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Detalle de los campos del grupo (esperado: 3 filas)
-- -----------------------------------------------------------------------------
SELECT g.id       AS grupo_id,
       g.nombre   AS grupo,
       g.codigo_abreviacion AS codigo_grupo,
       i.id       AS info_complementaria_id,
       i.nombre   AS campo,
       i.codigo_abreviacion,
       i.tipo_de_dato,
       i.activo
FROM terceros.grupo_info_complementaria g
JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
WHERE g.codigo_abreviacion = 'Grupo_9'
  AND i.codigo_abreviacion IN (
      'REINCORPORADO',
      'PRIMERA_VINCULACIÓN'
  )
ORDER BY i.codigo_abreviacion;

-- -----------------------------------------------------------------------------
-- 2. Conteo esperado: 3 campos
-- -----------------------------------------------------------------------------
SELECT COUNT(*) AS campos
FROM terceros.info_complementaria i
JOIN terceros.grupo_info_complementaria g
  ON g.id = i.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'Grupo_9'
  AND i.codigo_abreviacion IN (
      'REINCORPORADO',
      'PRIMERA_VINCULACIÓN'
  );

-- -----------------------------------------------------------------------------
-- 3. Deteccion de opciones duplicadas dentro del grupo (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT g.codigo_abreviacion AS codigo_grupo,
       i.codigo_abreviacion AS codigo_opcion,
       COUNT(*) AS repeticiones
FROM terceros.info_complementaria i
JOIN terceros.grupo_info_complementaria g
  ON g.id = i.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'Grupo_9'
  AND i.codigo_abreviacion IN (
      'REINCORPORADO',
      'PRIMERA_VINCULACIÓN'
  )
GROUP BY g.codigo_abreviacion, i.codigo_abreviacion
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 4. Verificacion de los tres campos esperados (esperado: 2 filas con OK)
-- -----------------------------------------------------------------------------
SELECT v.codigo_abreviacion,
       CASE WHEN i.id IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
FROM (VALUES
    ('REINCORPORADO'),
    ('PRIMERA_VINCULACIÓN')
) AS v(codigo_abreviacion)
LEFT JOIN terceros.grupo_info_complementaria g
  ON g.codigo_abreviacion = 'Grupo_9'
LEFT JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
 AND i.codigo_abreviacion = v.codigo_abreviacion
ORDER BY v.codigo_abreviacion;
