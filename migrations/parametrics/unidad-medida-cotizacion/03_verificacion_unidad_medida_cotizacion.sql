SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 03_verificacion_unidad_medida_cotizacion.sql
-- Issue    : #91. Solo lectura.
-- Esperado : UND_MED_COT activo en el área de Cotizaciones con las 43 unidades
--            activas, en el orden de V1. U_COMERCIO (área UM) inactivo con sus
--            valores donde existía (pruebas), o ausente (producción).
-- =============================================================================

-- 1. Unidades encontradas, orden, código y estado activo.
SELECT p.id AS parametro_id,
       p.numero_orden,
       p.codigo_abreviacion,
       p.nombre,
       p.activo
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'UND_MED_COT'
ORDER BY p.numero_orden, p.id;

-- 2. Comparación uno a uno con las 43 unidades (esperado: 43 filas OK).
WITH esperados(codigo_abreviacion, nombre, numero_orden) AS (
  VALUES
      ('NO_APLICA', 'NO APLICA', 1),
      ('METRO', 'METRO', 2),
      ('KILOMETRO', 'KILOMETRO', 3),
      ('CENTIMETRO', 'CENTIMETRO', 4),
      ('KILOGRAMO', 'KILOGRAMO', 5),
      ('GRAMO', 'GRAMO', 6),
      ('DIAS', 'DIAS', 7),
      ('MESES', 'MESES', 8),
      ('ANIOS', 'AÑOS', 9),
      ('SEGUNDOS', 'SEGUNDOS', 10),
      ('MINUTOS', 'MINUTOS', 11),
      ('HORAS', 'HORAS', 12),
      ('LITRO', 'LITRO', 13),
      ('UNIDAD', 'UNIDAD', 14),
      ('CENTILITRO', 'CENTILITRO', 15),
      ('MILILITRO', 'MILILITRO', 16),
      ('KILOMETRO_CUADRADO', 'KILÓMETRO CUADRADO', 17),
      ('HECTOMETRO_CUADRADO', 'HECTÓMETRO CUADRADO', 18),
      ('DECAMETRO_CUADRADO', 'DECÁMETRO CUADRADO', 19),
      ('METRO_CUADRADO', 'METRO CUADRADO', 20),
      ('DECIMETRO_CUADRADO', 'DECÍMETRO CUADRADO', 21),
      ('CENTIMETRO_CUADRADO', 'CENTÍMETRO CUADRADO', 22),
      ('MILIMETRO_CUADRADO', 'MILÍMETRO CUADRADO', 23),
      ('KILOMETRO_CUBICO', 'KILÓMETRO CÚBICO', 24),
      ('HECTOMETRO_CUBICO', 'HECTÓMETRO CÚBICO', 25),
      ('DECAMETRO_CUBICO', 'DECÁMETRO CÚBICO', 26),
      ('METRO_CUBICO', 'METRO CÚBICO', 27),
      ('DECIMETRO_CUBICO', 'DECÍMETRO CÚBICO', 28),
      ('CENTIMETRO_CUBICO', 'CENTÍMETRO CÚBICO', 29),
      ('MILIMETRO_CUBICO', 'MILÍMETRO CÚBICO', 30),
      ('HECTOMETRO', 'HECTÓMETRO', 31),
      ('DECAMETRO', 'DECÁMETRO', 32),
      ('DECIMETRO', 'DECÍMETRO', 33),
      ('MILIMETRO', 'MILÍMETRO', 34),
      ('HECTOGRAMO', 'HECTOGRAMO', 35),
      ('DECAGRAMO', 'DECAGRAMO', 36),
      ('DECIGRAMO', 'DECIGRAMO', 37),
      ('CENTIGRAMO', 'CENTIGRAMO', 38),
      ('MILIGRAMO', 'MILIGRAMO', 39),
      ('KILOLITRO', 'KILOLITRO', 40),
      ('HECTOLITRO', 'HECTOLITRO', 41),
      ('DECALITRO', 'DECALITRO', 42),
      ('DECILITRO', 'DECILITRO', 43)
)
SELECT e.numero_orden,
       e.codigo_abreviacion,
       e.nombre AS nombre_esperado,
       p.nombre AS nombre_encontrado,
       CASE WHEN p.id IS NULL THEN 'FALTA'
            WHEN p.nombre <> e.nombre THEN 'NOMBRE_DISTINTO'
            WHEN p.numero_orden <> e.numero_orden THEN 'ORDEN_DISTINTO'
            WHEN NOT p.activo THEN 'INACTIVO'
            ELSE 'OK' END AS resultado
FROM esperados e
LEFT JOIN parametros.area_tipo a ON a.nombre = 'Gestión de Cotizaciones'
LEFT JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id AND t.codigo_abreviacion = 'UND_MED_COT'
LEFT JOIN parametros.parametro p
  ON p.tipo_parametro_id = t.id AND p.codigo_abreviacion = e.codigo_abreviacion
ORDER BY e.numero_orden;

-- 3. Conteo de unidades activas y estado del tipo (esperado: 43 y activo, OK).
SELECT t.activo AS tipo_activo,
       COUNT(p.id) FILTER (WHERE p.activo) AS activas,
       43 AS esperadas,
       CASE WHEN t.activo AND COUNT(p.id) FILTER (WHERE p.activo) = 43
            THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM parametros.tipo_parametro t
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
LEFT JOIN parametros.parametro p ON p.tipo_parametro_id = t.id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'UND_MED_COT'
GROUP BY t.activo;

-- 4. U_COMERCIO en el área UM: inactivo y marcado, o inexistente
--    (esperado: 1 fila OK).
SELECT COALESCE(MAX(t.id)::text, '-') AS tipo_id,
       COUNT(p.id) AS valores,
       COUNT(p.id) FILTER (WHERE p.activo) AS valores_activos,
       CASE WHEN COUNT(t.id) = 0 THEN 'OK (no existe)'
            WHEN bool_or(t.activo) OR COUNT(p.id) FILTER (WHERE p.activo) > 0 THEN 'REVISAR'
            WHEN bool_and(strpos(COALESCE(t.descripcion, ''), '[Inactivado: issue #91]') > 0)
                 THEN 'OK (inactivo)'
            ELSE 'REVISAR' END AS resultado
FROM parametros.area_tipo a
JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id AND t.codigo_abreviacion = 'U_COMERCIO'
LEFT JOIN parametros.parametro p ON p.tipo_parametro_id = t.id
WHERE a.codigo_abreviacion = 'UM';

-- 5. Duplicados por código o por nombre dentro del tipo (esperado: 0 filas).
SELECT 'CODIGO' AS criterio, p.codigo_abreviacion AS valor, COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'UND_MED_COT'
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1
UNION ALL
SELECT 'NOMBRE' AS criterio, p.nombre AS valor, COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'UND_MED_COT'
GROUP BY p.nombre
HAVING COUNT(*) > 1;
