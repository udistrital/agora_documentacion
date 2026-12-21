SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- Verificacion 1: conteo por tabla (esperado: 1 / 1 / 507)
SELECT (SELECT COUNT(*) FROM parametros.area_tipo      WHERE nombre = 'Información Tributaria') AS area_tipo,
       (SELECT COUNT(*) FROM parametros.tipo_parametro WHERE nombre = 'Actividades Económicas (CIIU)') AS tipo_parametro,
       (SELECT COUNT(*) FROM parametros.parametro p
          JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
         WHERE t.nombre = 'Actividades Económicas (CIIU)')                                              AS parametro;

-- Verificacion 2: muestra de codigos conocidos (esperado: 6 filas)
SELECT p.codigo_abreviacion, p.nombre, p.descripcion, p.numero_orden
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE t.nombre = 'Actividades Económicas (CIIU)'
  AND p.codigo_abreviacion IN ('0010', '0111', '4111', '6201', '6920', '8621')
ORDER BY p.codigo_abreviacion;

-- Verificacion 3: codigos duplicados (esperado: 0 filas)
SELECT p.codigo_abreviacion, COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE t.nombre = 'Actividades Económicas (CIIU)'
GROUP BY p.codigo_abreviacion
HAVING COUNT(*) > 1;

-- Verificacion 4: conteo por seccion CIIU (21 secciones + 'Otras clasificaciones DIAN')
SELECT split_part(replace(p.descripcion, ' [Semilla: issue #91]', ''), ' - ', 2) AS seccion, COUNT(*) AS actividades
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE t.nombre = 'Actividades Económicas (CIIU)'
GROUP BY 1
ORDER BY 1;

-- Verificacion 5: nombres o descripciones que excedan 150 caracteres, el largo
-- de la columna (esperado: 0 filas). Issue #91: antes se revisaba 100; con la
-- marca de procedencia la descripción llega a 117.
SELECT p.codigo_abreviacion
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE t.nombre = 'Actividades Económicas (CIIU)'
  AND (LENGTH(p.nombre) > 150 OR LENGTH(p.descripcion) > 150);

-- Verificacion 6 (Issue #91): identidad del tipo (esperado: 1 fila, OK)
SELECT a.id AS area_id, a.nombre AS area, t.id AS tipo_id, t.nombre, t.codigo_abreviacion,
       CASE WHEN t.codigo_abreviacion = 'CIIU' AND t.nombre = 'Actividades Económicas (CIIU)'
            THEN 'OK' ELSE 'IDENTIDAD_DISTINTA' END AS resultado
FROM parametros.area_tipo a
JOIN parametros.tipo_parametro t ON t.area_tipo_id = a.id
WHERE a.nombre = 'Información Tributaria'
  AND (t.codigo_abreviacion = 'CIIU' OR t.nombre = 'Actividades Económicas (CIIU)');

-- Verificacion 7 (Issue #91): procedencia. MARCA_ISSUE_91 = creado por este cargue
-- (lo único que borra 02_rollback); SIN_MARCA = preexistente (se conserva).
SELECT CASE WHEN strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
            THEN 'MARCA_ISSUE_91' ELSE 'SIN_MARCA' END AS procedencia,
       COUNT(*) AS parametros
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE t.nombre = 'Actividades Económicas (CIIU)'
GROUP BY 1
ORDER BY 1;
