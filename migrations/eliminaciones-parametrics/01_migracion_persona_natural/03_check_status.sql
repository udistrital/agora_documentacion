SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D7: borrado reducido de Grupo_9. Se borran 5 opciones y se conservan 4.
--     Se borran: MED_PREPAGADA, RESPONSABLE_IVA, RESIDE_FIS_COL, PENSION_VOL (pasan a
--     columnas de proveedor_natural) y MIGRANTE inactiva (duplicado).
--     Se conservan: MIGRANTE activa, VICTIMA_CONFLICTO, PERSONA_PEP y CUENTA_AFC, que usa el MID.
--     Decisión del líder (daily 2026-12-09). Las 9 son inserts de Ágora del 2026-10-20 (#26 c31 y c39).
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

-- Verificación posterior.
-- Resultado esperado: 0 filas en la primera consulta y 4 filas activas en la segunda.

-- 1. Opciones que debían borrarse
SELECT ic.id, ic.codigo_abreviacion, ic.activo
FROM terceros.info_complementaria ic
JOIN terceros.grupo_info_complementaria g
    ON g.id = ic.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'Grupo_9'
  AND (   ic.codigo_abreviacion IN ('MED_PREPAGADA', 'RESPONSABLE_IVA', 'RESIDE_FIS_COL', 'PENSION_VOL')
       OR (ic.codigo_abreviacion = 'MIGRANTE' AND NOT ic.activo));

-- 2. Opciones que se conservan (las usa el MID)
SELECT ic.id, ic.codigo_abreviacion, ic.activo
FROM terceros.info_complementaria ic
JOIN terceros.grupo_info_complementaria g
    ON g.id = ic.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'Grupo_9'
  AND ic.codigo_abreviacion IN ('MIGRANTE', 'VICTIMA_CONFLICTO', 'PERSONA_PEP', 'CUENTA_AFC')
  AND ic.activo
ORDER BY ic.id;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: espera 0 filas para las 8 opciones, incluidas las 4 que se conservan.
-- ========================================================================
-- SELECT
--     ic.id,
--     ic.nombre,
--     ic.codigo_abreviacion
-- FROM terceros.info_complementaria ic
-- INNER JOIN terceros.grupo_info_complementaria g
--     ON g.id = ic.grupo_info_complementaria_id
-- WHERE g.codigo_abreviacion = 'Grupo_9'
-- AND ic.codigo_abreviacion IN (
-- >>> PROBLEMA D7: esta opción se conserva
--     'MIGRANTE',
-- >>> PROBLEMA D7: esta opción se conserva
--     'VICTIMA_CONFLICTO',
-- >>> PROBLEMA D7: esta opción se conserva
--     'PERSONA_PEP',
--     'MED_PREPAGADA',
-- >>> PROBLEMA D7: esta opción se conserva
--     'CUENTA_AFC',
--     'RESPONSABLE_IVA',
--     'RESIDE_FIS_COL',
--     'PENSION_VOL'
-- );
--
-- -- La respuesta debe ser 0, tras la eliminación
