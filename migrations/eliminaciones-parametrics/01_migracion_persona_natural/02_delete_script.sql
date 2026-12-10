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
-- Además: COMMIT explícito con conteo esperado de 5. Si se repite, no borra nada y avisa.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

BEGIN;

CREATE TEMP TABLE borradas (id int, codigo_abreviacion varchar, activo boolean) ON COMMIT DROP;

WITH b AS (
    DELETE FROM terceros.info_complementaria ic
    USING terceros.grupo_info_complementaria g
    WHERE g.id = ic.grupo_info_complementaria_id
      AND g.codigo_abreviacion = 'Grupo_9'
      AND (   ic.codigo_abreviacion IN ('MED_PREPAGADA', 'RESPONSABLE_IVA', 'RESIDE_FIS_COL', 'PENSION_VOL')
           OR (ic.codigo_abreviacion = 'MIGRANTE' AND NOT ic.activo))
      AND NOT EXISTS (
          SELECT 1 FROM terceros.info_complementaria_tercero r
          WHERE r.info_complementaria_id = ic.id
      )
    RETURNING ic.id, ic.codigo_abreviacion, ic.activo
)
INSERT INTO borradas SELECT * FROM b;

SELECT * FROM borradas ORDER BY id;

-- Si no se borraron exactamente 5 filas, se detiene y la transacción se revierte.
DO $$
DECLARE n int := (SELECT COUNT(*) FROM borradas);
BEGIN
    IF n <> 5 THEN
        RAISE EXCEPTION 'Se esperaban 5 filas borradas y fueron %. Se revierte.', n;
    END IF;
END $$;

COMMIT;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: falla con "violates foreign key constraint fk_info_complementaria_info_complementaria_tercero" porque intenta borrar opciones con respuestas.
-- ========================================================================
-- BEGIN;
--
-- DELETE FROM terceros.info_complementaria ic
-- USING terceros.grupo_info_complementaria g
-- WHERE g.id = ic.grupo_info_complementaria_id
-- AND g.codigo_abreviacion = 'Grupo_9'
-- AND (
-- >>> PROBLEMA D7: esta opción tiene respuestas y la usa el MID; borrarla viola la llave foránea
--     (ic.nombre = 'Migrante' AND ic.codigo_abreviacion = 'MIGRANTE')
-- >>> PROBLEMA D7: esta opción tiene respuestas y la usa el MID; borrarla viola la llave foránea
--     OR (ic.nombre = 'Víctima del conflicto' AND ic.codigo_abreviacion = 'VICTIMA_CONFLICTO')
-- >>> PROBLEMA D7: esta opción tiene respuestas y la usa el MID; borrarla viola la llave foránea
--     OR (ic.nombre = 'Persona expuesta políticamente (PEP)' AND ic.codigo_abreviacion = 'PERSONA_PEP')
--     OR (ic.nombre = 'Posee medicina prepagada actualmente' AND ic.codigo_abreviacion = 'MED_PREPAGADA')
-- >>> PROBLEMA D7: esta opción tiene respuestas y la usa el MID; borrarla viola la llave foránea
--     OR (ic.nombre = 'Posee cuenta AFC (Ahorro para el Fomento de la Construcción)' AND ic.codigo_abreviacion = 'CUENTA_AFC')
--     OR (ic.nombre = 'Es responsable del IVA' AND ic.codigo_abreviacion = 'RESPONSABLE_IVA')
--     OR (ic.nombre = 'Reside fiscalmente en Colombia' AND ic.codigo_abreviacion = 'RESIDE_FIS_COL')
--     OR (ic.nombre = 'Realiza aportes a pensión voluntaria' AND ic.codigo_abreviacion = 'PENSION_VOL')
-- )
-- RETURNING
--     ic.id,
--     ic.nombre,
--     ic.codigo_abreviacion,
--     ic.grupo_info_complementaria_id;
--
-- -- Si el proceso realizó aquellas eliminaciones deseadas, tan solo basta con retirar el comentario sobre
-- -- la línea de commit para cerrar la transacción
-- >>> PROBLEMA D7: con el COMMIT comentado, al ejecutar con psql -f el borrado se revierte sin aviso
-- -- COMMIT;
--
--
-- -- Si existe alguna anomalía sobre la eliminación, es necesario quitar las lineas de comentario del
-- -- rollback
-- -- ROLLBACK;
