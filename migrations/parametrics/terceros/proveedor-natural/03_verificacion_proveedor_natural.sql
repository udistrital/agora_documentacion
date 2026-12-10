SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 03_verificacion_proveedor_natural.sql
-- Proposito: Verificar el grupo PROVEEDOR_NATURAL y sus 8 opciones.
-- Resultado esperado: 1 grupo, 8 opciones, 0 duplicados.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Detalle del grupo y sus opciones (esperado: 8 filas)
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
WHERE g.codigo_abreviacion = 'PROVEEDOR_NATURAL'
ORDER BY i.codigo_abreviacion;

-- -----------------------------------------------------------------------------
-- 2. Conteo esperado: 1 grupo / 8 opciones
-- -----------------------------------------------------------------------------
SELECT (
           SELECT COUNT(*)
           FROM terceros.grupo_info_complementaria
           WHERE codigo_abreviacion = 'PROVEEDOR_NATURAL'
       ) AS grupo,
       (
           SELECT COUNT(*)
           FROM terceros.info_complementaria i
           JOIN terceros.grupo_info_complementaria g
             ON g.id = i.grupo_info_complementaria_id
           WHERE g.codigo_abreviacion = 'PROVEEDOR_NATURAL'
       ) AS opciones;

-- -----------------------------------------------------------------------------
-- 3. Deteccion de grupos duplicados (esperado: 0 filas)
-- -----------------------------------------------------------------------------
SELECT codigo_abreviacion, COUNT(*) AS repeticiones
FROM terceros.grupo_info_complementaria
WHERE codigo_abreviacion = 'PROVEEDOR_NATURAL'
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
WHERE g.codigo_abreviacion = 'PROVEEDOR_NATURAL'
GROUP BY g.codigo_abreviacion, i.codigo_abreviacion
HAVING COUNT(*) > 1;

-- -----------------------------------------------------------------------------
-- 5. Verificacion de las 8 opciones esperadas (esperado: 8 filas)
-- -----------------------------------------------------------------------------
SELECT v.codigo_abreviacion,
       CASE WHEN i.id IS NULL THEN 'FALTA' ELSE 'OK' END AS estado
FROM (VALUES
    ('SITIO_WEB'),
    ('AUTORIZACION_GIRO'),
    ('APLICA_RUP'),
    ('ACTIVIDAD_PRINCIPAL'),
    ('AFP'),
    ('CCF'),
    ('PAIS_EXPEDICION'),
    ('DEPTO_EXPEDICION')
) AS v(codigo_abreviacion)
LEFT JOIN terceros.grupo_info_complementaria g
  ON g.codigo_abreviacion = 'PROVEEDOR_NATURAL'
LEFT JOIN terceros.info_complementaria i
  ON i.grupo_info_complementaria_id = g.id
 AND i.codigo_abreviacion = v.codigo_abreviacion
ORDER BY v.codigo_abreviacion;
