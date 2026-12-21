SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 03_verificacion_tipo_documento_cotizaciones.sql
-- Esperado : DOC_INFOR, DOC_REQ y DOC_COMP activos (issue #91). ESTUDIOS_PREVIOS,
--            ANEXO_TECNICO y CDP inactivos donde existían (pruebas) o ausentes
--            donde el catálogo se crea desde cero (producción).
-- =============================================================================

-- 1. Valores encontrados, orden, código y estado activo.
SELECT a.nombre AS area,
       t.nombre AS tipo_parametro,
       p.id AS parametro_id,
       p.nombre AS parametro,
       p.codigo_abreviacion,
       p.numero_orden,
       p.activo
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
ORDER BY p.numero_orden;

-- 2. Tipos vigentes: comparación uno a uno (esperado: 3 filas OK).
WITH esperados(codigo_abreviacion, nombre, numero_orden) AS (
  VALUES
    ('DOC_INFOR', 'Documentación informativa', 4),
    ('DOC_REQ', 'Documentación requerida', 5),
    ('DOC_COMP', 'Documentación complementaria', 6)
)
SELECT e.codigo_abreviacion,
       e.nombre AS nombre_esperado,
       e.numero_orden AS orden_esperado,
       p.nombre AS nombre_encontrado,
       p.numero_orden AS orden_encontrado,
       CASE WHEN p.id IS NULL THEN 'FALTA'
            WHEN p.nombre <> e.nombre THEN 'NOMBRE_DISTINTO'
            WHEN p.numero_orden <> e.numero_orden THEN 'ORDEN_DISTINTO'
            WHEN NOT p.activo THEN 'INACTIVO'
            ELSE 'OK' END AS resultado
FROM esperados e
LEFT JOIN parametros.area_tipo a ON a.nombre = 'Gestión de Cotizaciones'
LEFT JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id AND t.codigo_abreviacion = 'TIP_DOC_COT'
LEFT JOIN parametros.parametro p
  ON p.tipo_parametro_id = t.id AND p.codigo_abreviacion = e.codigo_abreviacion
ORDER BY e.numero_orden;

-- 3. Tipos fijos de la primera versión (issue #91): deben estar inactivos y
--    marcados, o no existir (esperado: 3 filas OK).
WITH retirados(codigo_abreviacion, nombre) AS (
  VALUES
    ('ESTUDIOS_PREVIOS', 'Estudios previos'),
    ('ANEXO_TECNICO', 'Anexo técnico'),
    ('CDP', 'Certificado de disponibilidad presupuestal (CDP)')
)
SELECT r.codigo_abreviacion,
       p.id,
       p.activo,
       CASE WHEN p.id IS NULL THEN 'OK (no existe)'
            WHEN NOT p.activo
                 AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') > 0
                 THEN 'OK (inactivo)'
            ELSE 'REVISAR' END AS resultado
FROM retirados r
LEFT JOIN parametros.area_tipo a ON a.nombre = 'Gestión de Cotizaciones'
LEFT JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id AND t.codigo_abreviacion = 'TIP_DOC_COT'
LEFT JOIN parametros.parametro p
  ON p.tipo_parametro_id = t.id AND p.codigo_abreviacion = r.codigo_abreviacion
ORDER BY r.codigo_abreviacion;

-- 3b. Conteo de activos (esperado: 3, OK).
SELECT COUNT(*) AS activos,
       3 AS esperados,
       CASE WHEN COUNT(*) = 3 THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
  AND p.activo;

-- 4. Documentos de etapas posteriores: no deben cargarse en este catálogo en este alcance.
SELECT p.codigo_abreviacion, p.nombre
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
  AND p.codigo_abreviacion IN (
      'COTIZACION_OFERENTE', 'CERTIFICACION_BANCARIA',
      'CATALOGO_TECNICO_FABRICANTE', 'CERTIFICACION_EXPERIENCIA'
  );
-- Resultado esperado: 0 filas.

-- 5. Duplicados por código o por nombre dentro del tipo (esperado: 0 filas).
SELECT 'CODIGO' AS criterio, p.codigo_abreviacion AS valor, COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1
UNION ALL
SELECT 'NOMBRE' AS criterio, p.nombre AS valor, COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
GROUP BY p.nombre
HAVING COUNT(*) > 1;
