SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : 03_verificacion_estado_postulacion_cotizacion.sql
-- Issue    : #122 - Verifica el resultado del cargue. Solo lectura.
-- Catálogo : Estado de postulación del proveedor (EST_POST_COT)
-- Esperado : 10 estados OK. INVITADO, SIN_RESPUESTA, PARTICIPA y DECLINA
--            inactivos, o inexistentes si el catálogo se creó desde cero.
-- =============================================================================

-- 1. Comparación de cada estado esperado. Las 10 filas deben decir OK.
WITH esperados(orden, codigo, nombre) AS (VALUES
    (1, 'APLICANDO_POST', 'Aplicando'),
    (2, 'OFERTA_ENVIADA_POST', 'Oferta enviada'),
    (3, 'PEND_AJUSTE_POST', 'Pendiente de ajuste'),
    (4, 'AJUSTE_CONF_POST', 'Ajuste confirmado'),
    (5, 'EN_EVALUACION_POST', 'En evaluación'),
    (6, 'ADJUDICADA_POST', 'Adjudicada'),
    (7, 'NO_ADJUDICADA_POST', 'No adjudicada'),
    (8, 'ADJUDICADA_CONF_POST', 'Adjudicación confirmada'),
    (9, 'NO_ADJUDIC_CONF_POST', 'No adjudicación confirmada'),
    (10, 'VENCIDA_POST', 'Vencida')
), catalogo AS (
    SELECT p.* FROM parametros.parametro p
    JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'EST_POST_COT'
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
WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'EST_POST_COT'
ORDER BY p.activo DESC, p.numero_orden, p.id;

-- 3. Resumen: 10 activos, 4 inactivos (0 si se creó desde cero), 0 repetidos.
SELECT COUNT(*) FILTER (WHERE p.activo) AS activos,
       COUNT(*) FILTER (WHERE NOT p.activo) AS inactivos,
       COUNT(*) - COUNT(DISTINCT p.codigo_abreviacion) AS codigos_repetidos,
       COUNT(*) - COUNT(DISTINCT p.nombre) AS nombres_repetidos
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'COTIZACIONES' AND t.codigo_abreviacion = 'EST_POST_COT';
