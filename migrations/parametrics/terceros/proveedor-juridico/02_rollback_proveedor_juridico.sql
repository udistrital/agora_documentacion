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
      'CALIDAD_GRAN_CONTRIB'
  );

DELETE FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'PROVEEDOR_JURIDICO'
  AND NOT EXISTS (
      SELECT 1
      FROM terceros.info_complementaria i
      WHERE i.grupo_info_complementaria_id = g.id
  );

COMMIT;
