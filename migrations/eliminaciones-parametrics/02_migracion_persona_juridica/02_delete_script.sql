SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D8: borrado de los 9 parámetros de TRIBUTARIA_COMP, con conteo esperado y COMMIT explícito.
--     Su destino propuesto, perfil_financiero, se eliminó del modelo (#58, 2026-11-09).
--     El tipo TRIBUTARIA_COMP se conserva, sin parámetros.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

BEGIN;

CREATE TEMP TABLE borrados (id int, codigo_abreviacion varchar) ON COMMIT DROP;

WITH b AS (
    DELETE FROM parametros.parametro p
    USING parametros.tipo_parametro tp, parametros.area_tipo a
    WHERE tp.id = p.tipo_parametro_id
      AND a.id = tp.area_tipo_id
      AND a.codigo_abreviacion = 'IT'
      AND tp.codigo_abreviacion = 'TRIBUTARIA_COMP'
      AND p.codigo_abreviacion IN ('BEN_FIN_RUB', 'COTIZA_BVC', 'REV_FISCAL', 'CONTRIBUYENTE_DIAN', 'AUTO_RENTA',
                               'ICA_BOG', 'FAC_ELEC', 'MONEDA_EXT', 'RUP_VIGENTE')
      -- Las llaves hacia parametro son ON DELETE SET NULL: no impiden el borrado, así que se valida aquí.
      AND NOT EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
      AND NOT EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id)
    RETURNING p.id, p.codigo_abreviacion
)
INSERT INTO borrados SELECT * FROM b;

SELECT * FROM borrados ORDER BY id;

-- Si no se borraron exactamente 9 filas, se detiene y la transacción se revierte.
DO $$
DECLARE n int := (SELECT COUNT(*) FROM borrados);
BEGIN
    IF n <> 9 THEN
        RAISE EXCEPTION 'Se esperaban 9 filas borradas y fueron %. Se revierte.', n;
    END IF;
END $$;

COMMIT;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: no confirma el borrado ni valida cuántas filas se borran.
-- ========================================================================
-- BEGIN;
--
-- DELETE FROM parametros.parametro p
-- USING parametros.tipo_parametro tp,
--       parametros.area_tipo at
-- WHERE tp.id = p.tipo_parametro_id
--   AND at.id = tp.area_tipo_id
--   AND at.codigo_abreviacion = 'IT'
--   AND tp.codigo_abreviacion = 'TRIBUTARIA_COMP'
--   AND (
--       (p.nombre = 'Cuenta con beneficiarios finales reportados en el RUB'
--        AND p.codigo_abreviacion = 'BEN_FIN_RUB')
--       OR (p.nombre = 'Cotiza en bolsa de valores de Colombia (BVC)'
--        AND p.codigo_abreviacion = 'COTIZA_BVC')
--       OR (p.nombre = 'Obligación a contar con revisor fiscal'
--        AND p.codigo_abreviacion = 'REV_FISCAL')
--       OR (p.nombre = 'Gran contribuyente DIAN'
--        AND p.codigo_abreviacion = 'CONTRIBUYENTE_DIAN')
--       OR (p.nombre = 'Autorretenedor en renta'
--        AND p.codigo_abreviacion = 'AUTO_RENTA')
--       OR (p.nombre = 'Aplica exención ICA Bogotá'
--        AND p.codigo_abreviacion = 'ICA_BOG')
--       OR (p.nombre = 'Obligación de factura electrónica'
--        AND p.codigo_abreviacion = 'FAC_ELEC')
--       OR (p.nombre = 'Operaciones en moneda extranjera'
--        AND p.codigo_abreviacion = 'MONEDA_EXT')
--       OR (p.nombre = 'RUP vigente'
--        AND p.codigo_abreviacion = 'RUP_VIGENTE')
--   )
-- RETURNING
--     p.id,
--     p.nombre,
--     p.codigo_abreviacion,
--     p.tipo_parametro_id;
--
--
-- -- Confirmar únicamente después de validar los registros afectados.
-- >>> PROBLEMA D8: con el COMMIT comentado, al ejecutar con psql -f el borrado se revierte sin aviso
-- -- COMMIT;
--
-- -- Si se identifica alguna anomalía:
-- -- ROLLBACK;
