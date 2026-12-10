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

-- Verificación posterior.
-- Resultado esperado: 1 fila, con parametros = 0 (el tipo se conserva vacío).
SELECT tp.id, tp.codigo_abreviacion, COUNT(p.id) AS parametros
FROM parametros.tipo_parametro tp
JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
LEFT JOIN parametros.parametro p ON p.tipo_parametro_id = tp.id
WHERE a.codigo_abreviacion = 'IT'
  AND tp.codigo_abreviacion = 'TRIBUTARIA_COMP'
GROUP BY tp.id, tp.codigo_abreviacion;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: no confirma que el tipo se conserve.
-- ========================================================================
-- SELECT
--     p.id,
--     p.nombre,
--     p.codigo_abreviacion
-- FROM parametros.parametro p
-- INNER JOIN parametros.tipo_parametro tp
--     ON tp.id = p.tipo_parametro_id
-- INNER JOIN parametros.area_tipo at
--     ON at.id = tp.area_tipo_id
-- WHERE at.codigo_abreviacion = 'IT'
--   AND tp.codigo_abreviacion = 'TRIBUTARIA_COMP'
--   AND p.codigo_abreviacion IN (
--       'BEN_FIN_RUB',
--       'COTIZA_BVC',
--       'REV_FISCAL',
--       'CONTRIBUYENTE_DIAN',
--       'AUTO_RENTA',
--       'ICA_BOG',
--       'FAC_ELEC',
--       'MONEDA_EXT',
--       'RUP_VIGENTE'
--   );
--
-- -- Resultado esperado: 0 registros.
