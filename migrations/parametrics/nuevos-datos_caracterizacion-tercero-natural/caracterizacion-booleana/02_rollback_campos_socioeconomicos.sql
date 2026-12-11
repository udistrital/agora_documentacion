-- =============================================================================
-- Script   : 02_rollback_campos_socioeconomicos.sql
-- Proposito: Revertir 01_insert_campos_socioeconomicos.sql.
-- Seguridad: elimina unicamente los tres campos indicados del grupo Grupo_9;
--            no elimina ni modifica el grupo existente.
-- =============================================================================

BEGIN;

DELETE FROM terceros.info_complementaria i
USING terceros.grupo_info_complementaria g
WHERE i.grupo_info_complementaria_id = g.id
  AND g.codigo_abreviacion = 'Grupo_9'
  AND i.codigo_abreviacion IN (
      'REINCORPORADO',
      'PRIMERA_VINCULACIÓN'
  );

COMMIT;
