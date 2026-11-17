-- Issue #66: consultas de verificación de persistencia.
-- Solo lectura. Ejecutar en la base issue66_gestion.

SELECT COUNT(*) AS total_proveedores
FROM proveedores.proveedor;

SELECT id, tipo_proveedor, tercero_id, activo, fecha_creacion
FROM proveedores.proveedor
ORDER BY id;

SELECT id
FROM proveedores.proveedor
WHERE tercero_id IS NOT NULL
GROUP BY id
HAVING COUNT(*) > 1;

-- Issue #66: ejecutar en la base issue66_terceros.
-- SELECT COUNT(*) AS total_terceros FROM terceros.tercero;
