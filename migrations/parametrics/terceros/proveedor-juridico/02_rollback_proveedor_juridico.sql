SET client_encoding TO 'UTF8';

-- ========================================================================
-- DEPURACIÓN #82 (2026-12-09)
-- D9: se agrega la opción APLICA_RUP al grupo PROVEEDOR_JURIDICO. Se creó en pruebas el 2026-12-04
--     (#88, comentario del 2026-12-07) y los scripts no se habían actualizado: tenían 5 opciones y son 6.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
--
-- La versión corregida va primero y es la que se ejecuta.
-- La versión anterior queda comentada al final del archivo.
-- ========================================================================

-- =============================================================================
-- Script   : 02_rollback_proveedor_juridico.sql
-- Proposito: Revertir 01_insert_proveedor_juridico.sql
-- Orden    : inverso al de insercion (info_complementaria -> grupo)
-- Seguridad: solo elimina las opciones creadas por este script y el grupo si
--            queda sin opciones. No toca otros grupos de terceros_crud.
-- =============================================================================

BEGIN;

DELETE FROM terceros.info_complementaria i
USING terceros.grupo_info_complementaria g
WHERE i.grupo_info_complementaria_id = g.id
  AND g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
  AND i.codigo_abreviacion IN (
      'SITIO_WEB',
      'ACTIVIDAD_PRINCIPAL',
      'CARGO_REPRESENTANTE',
      'TIPO_CONF_CUENTA',
      'CALIDAD_GRAN_CONTRIB',
      'APLICA_RUP'
  );

DELETE FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
  AND NOT EXISTS (
      SELECT 1
      FROM terceros.info_complementaria i
      WHERE i.grupo_info_complementaria_id = g.id
  );

COMMIT;


-- ========================================================================
-- VERSIÓN ANTERIOR (comentada en la depuración del #82, 2026-12-09)
-- Problema: no elimina APLICA_RUP, y por eso tampoco elimina el grupo.
-- ========================================================================
-- -- =============================================================================
-- -- Script   : 02_rollback_proveedor_juridico.sql
-- -- Proposito: Revertir 01_insert_proveedor_juridico.sql
-- -- Orden    : inverso al de insercion (info_complementaria -> grupo)
-- -- Seguridad: solo elimina las opciones creadas por este script y el grupo si
-- --            queda sin opciones. No toca otros grupos de terceros_crud.
-- -- =============================================================================
--
-- BEGIN;
--
-- DELETE FROM terceros.info_complementaria i
-- USING terceros.grupo_info_complementaria g
-- WHERE i.grupo_info_complementaria_id = g.id
--   AND g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
--   AND i.codigo_abreviacion IN (
--       'SITIO_WEB',
--       'ACTIVIDAD_PRINCIPAL',
--       'CARGO_REPRESENTANTE',
--       'TIPO_CONF_CUENTA',
-- >>> PROBLEMA D9: falta APLICA_RUP después de esta opción
--       'CALIDAD_GRAN_CONTRIB'
--   );
--
-- DELETE FROM terceros.grupo_info_complementaria g
-- WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
--   AND NOT EXISTS (
--       SELECT 1
--       FROM terceros.info_complementaria i
--       WHERE i.grupo_info_complementaria_id = g.id
--   );
--
-- COMMIT;
