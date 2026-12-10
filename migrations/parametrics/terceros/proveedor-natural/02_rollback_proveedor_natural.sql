SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 02_rollback_proveedor_natural.sql
-- Proposito: Revertir 01_insert_proveedor_natural.sql
-- Orden    : inverso al de insercion (info_complementaria -> grupo)
-- Seguridad: solo elimina las opciones creadas por este script y el grupo si
--            queda sin opciones. No toca otros grupos de terceros_crud.
-- =============================================================================

BEGIN;

DELETE FROM terceros.info_complementaria i
USING terceros.grupo_info_complementaria g
WHERE i.grupo_info_complementaria_id = g.id
  AND g.codigo_abreviacion = 'PROVEEDOR_NATURAL'
  AND i.codigo_abreviacion IN (
      'SITIO_WEB',
      'AUTORIZACION_GIRO',
      'APLICA_RUP',
      'ACTIVIDAD_PRINCIPAL',
      'AFP',
      'CCF',
      'PAIS_EXPEDICION',
      'DEPTO_EXPEDICION'
  );

DELETE FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'PROVEEDOR_NATURAL'
  AND NOT EXISTS (
      SELECT 1
      FROM terceros.info_complementaria i
      WHERE i.grupo_info_complementaria_id = g.id
  );

COMMIT;
