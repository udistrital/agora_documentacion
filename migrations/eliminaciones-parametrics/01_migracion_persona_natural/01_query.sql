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

-- Estado previo: las 9 opciones de Grupo_9 que agregó Ágora, qué pasa con cada una
-- y cuántas respuestas tiene. Resultado esperado: 5 filas "SE BORRA" con 0 respuestas
-- y 4 filas "SE CONSERVA".
SELECT
    ic.id,
    ic.codigo_abreviacion,
    ic.activo,
    CASE
        WHEN ic.codigo_abreviacion IN ('MED_PREPAGADA', 'RESPONSABLE_IVA', 'RESIDE_FIS_COL', 'PENSION_VOL')
          OR (ic.codigo_abreviacion = 'MIGRANTE' AND NOT ic.activo)
        THEN 'SE BORRA'
        ELSE 'SE CONSERVA'
    END AS accion,
    (SELECT COUNT(*) FROM terceros.info_complementaria_tercero r
     WHERE r.info_complementaria_id = ic.id) AS respuestas
FROM terceros.info_complementaria ic
JOIN terceros.grupo_info_complementaria g
    ON g.id = ic.grupo_info_complementaria_id
WHERE g.codigo_abreviacion = 'Grupo_9'
  AND ic.codigo_abreviacion IN ('MIGRANTE', 'VICTIMA_CONFLICTO', 'PERSONA_PEP', 'MED_PREPAGADA',
                                'CUENTA_AFC', 'RESPONSABLE_IVA', 'RESIDE_FIS_COL', 'PENSION_VOL')
ORDER BY ic.id;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: consulta las 8 opciones como si todas se fueran a borrar.
-- ========================================================================
-- SELECT
--     ic.id,
--     ic.nombre,
--     ic.codigo_abreviacion,
--     ic.grupo_info_complementaria_id,
--     g.codigo_abreviacion AS grupo
-- FROM terceros.info_complementaria ic
-- INNER JOIN terceros.grupo_info_complementaria g
--     ON g.id = ic.grupo_info_complementaria_id
-- WHERE g.codigo_abreviacion = 'Grupo_9'
-- AND (
-- >>> PROBLEMA D7: esta opción se conserva
--     (ic.nombre = 'Migrante' AND ic.codigo_abreviacion = 'MIGRANTE')
-- >>> PROBLEMA D7: esta opción se conserva
--     OR (ic.nombre = 'Víctima del conflicto' AND ic.codigo_abreviacion = 'VICTIMA_CONFLICTO')
-- >>> PROBLEMA D7: esta opción se conserva
--     OR (ic.nombre = 'Persona expuesta políticamente (PEP)' AND ic.codigo_abreviacion = 'PERSONA_PEP')
--     OR (ic.nombre = 'Posee medicina prepagada actualmente' AND ic.codigo_abreviacion = 'MED_PREPAGADA')
-- >>> PROBLEMA D7: esta opción se conserva
--     OR (ic.nombre = 'Posee cuenta AFC (Ahorro para el Fomento de la Construcción)' AND ic.codigo_abreviacion = 'CUENTA_AFC')
--     OR (ic.nombre = 'Es responsable del IVA' AND ic.codigo_abreviacion = 'RESPONSABLE_IVA')
--     OR (ic.nombre = 'Reside fiscalmente en Colombia' AND ic.codigo_abreviacion = 'RESIDE_FIS_COL')
--     OR (ic.nombre = 'Realiza aportes a pensión voluntaria' AND ic.codigo_abreviacion = 'PENSION_VOL')
-- )
-- ORDER BY ic.id;
