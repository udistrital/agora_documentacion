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

-- Estado previo: los 9 parámetros que se borran y sus usos.
-- Resultado esperado: 9 filas, con periodos = 0 e hijos = 0.
SELECT p.id, p.codigo_abreviacion, p.nombre, p.activo,
       (SELECT COUNT(*) FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id) AS periodos,
       (SELECT COUNT(*) FROM parametros.parametro h WHERE h.parametro_padre_id = p.id) AS hijos
FROM parametros.parametro p
JOIN parametros.tipo_parametro tp ON tp.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
WHERE a.codigo_abreviacion = 'IT'
  AND tp.codigo_abreviacion = 'TRIBUTARIA_COMP'
  AND p.codigo_abreviacion IN ('BEN_FIN_RUB', 'COTIZA_BVC', 'REV_FISCAL', 'CONTRIBUYENTE_DIAN', 'AUTO_RENTA',
                               'ICA_BOG', 'FAC_ELEC', 'MONEDA_EXT', 'RUP_VIGENTE')
ORDER BY p.id;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: no muestra si los parámetros están en uso.
-- ========================================================================
-- SELECT p.id,
--     p.nombre,
--     p.codigo_abreviacion,
--     p.tipo_parametro_id,
--     tp.codigo_abreviacion AS tipo_parametro,
--     at.codigo_abreviacion AS area_tipo
-- FROM parametros.parametro p
--     INNER JOIN parametros.tipo_parametro tp ON tp.id = p.tipo_parametro_id
--     INNER JOIN parametros.area_tipo at ON at.id = tp.area_tipo_id
-- WHERE at.codigo_abreviacion = 'IT'
--     AND tp.codigo_abreviacion = 'TRIBUTARIA_COMP'
--     AND (
--         (
--             p.nombre = 'Cuenta con beneficiarios finales reportados en el RUB'
--             AND p.codigo_abreviacion = 'BEN_FIN_RUB'
--         )
--         OR (
--             p.nombre = 'Cotiza en bolsa de valores de Colombia (BVC)'
--             AND p.codigo_abreviacion = 'COTIZA_BVC'
--         )
--         OR (
--             p.nombre = 'Obligación a contar con revisor fiscal'
--             AND p.codigo_abreviacion = 'REV_FISCAL'
--         )
--         OR (
--             p.nombre = 'Gran contribuyente DIAN'
--             AND p.codigo_abreviacion = 'CONTRIBUYENTE_DIAN'
--         )
--         OR (
--             p.nombre = 'Autorretenedor en renta'
--             AND p.codigo_abreviacion = 'AUTO_RENTA'
--         )
--         OR (
--             p.nombre = 'Aplica exención ICA Bogotá'
--             AND p.codigo_abreviacion = 'ICA_BOG'
--         )
--         OR (
--             p.nombre = 'Obligación de factura electrónica'
--             AND p.codigo_abreviacion = 'FAC_ELEC'
--         )
--         OR (
--             p.nombre = 'Operaciones en moneda extranjera'
--             AND p.codigo_abreviacion = 'MONEDA_EXT'
--         )
--         OR (
--             p.nombre = 'RUP vigente'
--             AND p.codigo_abreviacion = 'RUP_VIGENTE'
--         )
--     )
-- ORDER BY p.id;
