-- =============================================================================
-- Consulta previa de producción: catálogos de la issue #91
-- Solo lectura: no modifica nada.
-- Ejecutar justo antes de correr los scripts de la #91 en producción, para
-- confirmar que la base sigue en el estado con el que se probaron.
-- Uso: psql "<conexión a udistrital_core>" -X -f 00_consulta_previa_produccion.sql
--
-- Resultado esperado:
--   1. Solo el área Unidades de Medida.
--   2. 0 filas: no existe ninguno de los tipos que crean los scripts.
--   3. Tipos 5 a 10 en Unidades de Medida (L, M, T, C, V y S), sin U_COMERCIO.
--   4. 0 filas marcadas en las 3 tablas.
--   5. Las 3 secuencias en OK.
-- Si algo difiere, no ejecutar los scripts hasta revisarlo.
-- =============================================================================
SET default_transaction_read_only = on;
SET statement_timeout = '60s';
\pset footer on

\echo === 0. Base, versión y protección (debe decir on)
SELECT current_database() AS base,
       current_setting('server_version') AS version,
       now() AS fecha,
       current_setting('default_transaction_read_only') AS solo_lectura;

\echo === 1. Áreas que usan los scripts (se espera solo Unidades de Medida)
SELECT id, nombre, codigo_abreviacion, activo
FROM parametros.area_tipo
WHERE nombre IN ('Gestión de Cotizaciones', 'Información Tributaria', 'SNIES', 'Unidades de Medida')
   OR codigo_abreviacion IN ('COTIZACIONES', 'IT', 'SNIES', 'UM')
ORDER BY id;

\echo === 2. Tipos que crean o inactivan los scripts, en cualquier área (se esperan 0 filas)
SELECT t.id, t.codigo_abreviacion, t.nombre, a.nombre AS area, t.activo
FROM parametros.tipo_parametro t
LEFT JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE t.codigo_abreviacion IN (
        'TIP_NEC_COT', 'EST_SOL_COT', 'EST_POST_COT', 'TIP_FOR_PAG_COT', 'MED_PAG_COT', 'RES_DEC_COT',
        'UND_EJEC_COT', 'CLAS_REQ_DOC_COT', 'TIP_DOC_COT', 'CIIU', 'UND_MED_COT', 'U_COMERCIO',
        'TARIFA_IVA_COT', 'EST_ENV_NOT_COT',
        'AGRO_VET_AFINES', 'BELLAS_ARTES', 'CIENCIAS_EDUCACIÓN', 'CIENCIAS_SALUD',
        'CIENCIAS_HUMANAS', 'ECONO_ADMIN_AFINES', 'ING_ARQ_AFINES', 'MAT_NATURALES')
   OR t.nombre IN ('Actividades Económicas (CIIU)', 'UNIDAD DE COMERCIALIZACIÓN')
ORDER BY t.id;

\echo === 3. Tipos del área Unidades de Medida (se esperan los ids 5 a 10)
SELECT t.id, t.codigo_abreviacion, t.nombre, t.activo
FROM parametros.tipo_parametro t
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Unidades de Medida'
ORDER BY t.id;

\echo === 4. Filas con marcas de las reversas (se esperan 0; las reversas solo borran lo marcado)
SELECT 'area_tipo' AS tabla, COUNT(*) AS filas FROM parametros.area_tipo
 WHERE descripcion ~ '\[(Semilla|Inactivado): issue #[0-9]+\]'
UNION ALL
SELECT 'tipo_parametro', COUNT(*) FROM parametros.tipo_parametro
 WHERE descripcion ~ '\[(Semilla|Inactivado): issue #[0-9]+\]'
UNION ALL
SELECT 'parametro', COUNT(*) FROM parametros.parametro
 WHERE descripcion ~ '\[(Semilla|Inactivado): issue #[0-9]+\]';

\echo === 5. Secuencias por encima del id máximo (resultado OK en las 3)
SELECT s.tabla, s.ultimo_valor, s.id_max,
       CASE WHEN COALESCE(s.ultimo_valor, 0) >= COALESCE(s.id_max, 0) THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM (
  SELECT 'area_tipo' AS tabla,
         (SELECT last_value FROM parametros.area_tipo_id_seq) AS ultimo_valor,
         (SELECT MAX(id) FROM parametros.area_tipo) AS id_max
  UNION ALL
  SELECT 'tipo_parametro',
         (SELECT last_value FROM parametros.tipo_parametro_id_seq),
         (SELECT MAX(id) FROM parametros.tipo_parametro)
  UNION ALL
  SELECT 'parametro',
         (SELECT last_value FROM parametros.parametro_id_seq),
         (SELECT MAX(id) FROM parametros.parametro)
) s;
