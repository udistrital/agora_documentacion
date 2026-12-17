SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 03_verificacion_estado_solicitud_cotizacion.sql
-- Issue    : #91 - Verifica el resultado del cargue. Solo lectura.
-- Catálogo : Estado de solicitud de cotización (EST_SOL_COT)
-- Esperado : 13 estados OK. ABIERTA y CERRADA inactivos, o inexistentes si el
--            catálogo se creó desde cero.
-- =============================================================================

-- 1. Comparación de cada estado esperado. Las 13 filas deben decir OK.
WITH esperados(orden, codigo, nombre) AS (VALUES
    (1,  'BORRADOR_COT',         'Borrador'),
    (2,  'ENVIADA_PROV_COT',     'Enviada a proveedores'),
    (3,  'MODIFICANDO_SOL_COT',  'Modificando solicitud'),
    (4,  'EN_REVISION_ORD_COT',  'En revisión del ordenador'),
    (5,  'MODIF_RECHAZADA_COT',  'Modificación rechazada'),
    (6,  'ENVIADA_PROV_MOD_COT', 'Enviada a proveedores con modificaciones'),
    (7,  'EN_EVALUACION_COT',    'En evaluación'),
    (8,  'APROBACION_ORD_COT',   'Aprobación del ordenador'),
    (9,  'ADJUDICADA_COT',       'Adjudicada'),
    (10, 'OBS_ADJUDICACION_COT', 'Observaciones a la adjudicación'),
    (11, 'ADJUDICADA_CONF_COT',  'Adjudicación confirmada'),
    (12, 'DESIERTA_COT',         'Desierta'),
    (13, 'CANCELADA_COT',        'Cancelada')
), catalogo AS (
    SELECT p.* FROM parametros.parametro p
    JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'EST_SOL_COT'
)
SELECT e.orden, e.codigo, e.nombre, c.id, c.activo,
       CASE WHEN c.id IS NULL THEN 'FALTA'
            WHEN c.nombre IS DISTINCT FROM e.nombre THEN 'NOMBRE_DISTINTO'
            WHEN c.numero_orden IS DISTINCT FROM e.orden THEN 'ORDEN_DISTINTO'
            WHEN NOT c.activo THEN 'INACTIVO'
            ELSE 'OK' END AS resultado
FROM esperados e LEFT JOIN catalogo c ON c.codigo_abreviacion = e.codigo
ORDER BY e.orden;

-- 2. Contenido completo del catálogo.
SELECT p.id, p.codigo_abreviacion, p.nombre, p.numero_orden, p.activo, p.descripcion,
       p.fecha_creacion, p.fecha_modificacion
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'EST_SOL_COT'
ORDER BY p.activo DESC, p.numero_orden, p.id;

-- 3. Resumen: 13 activos, 2 inactivos (0 si se creó desde cero), 0 repetidos.
SELECT COUNT(*) FILTER (WHERE p.activo) AS activos,
       COUNT(*) FILTER (WHERE NOT p.activo) AS inactivos,
       COUNT(*) - COUNT(DISTINCT p.codigo_abreviacion) AS codigos_repetidos,
       COUNT(*) - COUNT(DISTINCT p.nombre) AS nombres_repetidos
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'EST_SOL_COT';
