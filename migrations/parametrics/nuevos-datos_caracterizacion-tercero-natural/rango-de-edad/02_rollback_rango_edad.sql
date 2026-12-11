-- =============================================================================
-- Script   : 02_rollback_rango_edad.sql
-- Proposito: Revertir 01_insert_rango_edad.sql.
-- Orden    : inverso al de insercion (info_complementaria -> grupo).
-- =============================================================================

BEGIN;

DELETE FROM terceros.info_complementaria i
USING terceros.grupo_info_complementaria g
WHERE i.grupo_info_complementaria_id = g.id
  AND g.codigo_abreviacion = 'RANGO_EDAD'
  AND i.codigo_abreviacion IN (
      'EDAD_20_24',
      'EDAD_25_29',
      'EDAD_30_39',
      'EDAD_40_MAS',
      'EDAD_50_MAS'
  );

DELETE FROM terceros.grupo_info_complementaria g
WHERE g.codigo_abreviacion = 'RANGO_EDAD'
  AND NOT EXISTS (
      SELECT 1
      FROM terceros.info_complementaria i
      WHERE i.grupo_info_complementaria_id = g.id
  );

COMMIT;
