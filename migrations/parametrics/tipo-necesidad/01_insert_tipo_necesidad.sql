SET client_encoding TO 'UTF8';
-- =============================================================================
-- Versión única del catálogo (Issue #86, consolidada con la Issue #41).
-- Lógica de validación y reversión de la Issue #86 aplicada sobre la marca
-- [Semilla: issue #41], que es la que tienen los registros ya cargados.
-- Se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen (#82, D6).
-- =============================================================================

-- =============================================================================
-- Script   : 01_insert_tipo_necesidad.sql
-- Issue    : #86 - Creación de scripts SQL de los parámetros de Cotizaciones
-- Catálogo : Tipo bien/servicio
-- Fuente   : Modelo refinado de la Issue #73; catálogo TIP_NEC_COT de la Issue #41.
-- Motor    : PostgreSQL | Esquema: parametros
-- Orden    : area_tipo -> tipo_parametro -> parametro
-- Idempotente: sí; valida identidad mediante código y nombre.
-- =============================================================================
BEGIN;

-- Validación preventiva de identidad del área (issue #41).
-- Detiene la transacción si el nombre y el código apuntan a filas incompatibles o duplicadas.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.area_tipo a
        WHERE (a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion IS DISTINCT FROM 'COTIZACIONES')
           OR (a.codigo_abreviacion = 'COTIZACIONES' AND a.nombre IS DISTINCT FROM 'Gestión de Cotizaciones')
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Cotizaciones', 'COTIZACIONES';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.area_tipo a
        WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES'
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varias filas para el área %, código %; revise parametros.area_tipo.',
            'Gestión de Cotizaciones', 'COTIZACIONES';
    END IF;
END $$;


-- 1. Área dedicada. Se reutiliza si ya existe por nombre o código.
INSERT INTO parametros.area_tipo
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion)
SELECT 'Gestión de Cotizaciones',
       'Catálogos exclusivos o diferenciados del módulo de Cotizaciones. [Semilla: issue #41]',
       'COTIZACIONES',
       TRUE,
       COALESCE((SELECT MAX(numero_orden) FROM parametros.area_tipo), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.area_tipo a
    WHERE a.nombre = 'Gestión de Cotizaciones' OR a.codigo_abreviacion = 'COTIZACIONES'
);

-- Validación preventiva de identidad del tipo de parámetro (issue #41).
-- Permite que exista el tipo correcto; rechaza colisiones por nombre/código y duplicados.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (
              (t.codigo_abreviacion = 'TIP_NEC_COT' AND t.nombre IS DISTINCT FROM 'Tipo de necesidad')
              OR
              (t.nombre = 'Tipo de necesidad' AND t.codigo_abreviacion IS DISTINCT FROM 'TIP_NEC_COT')
          )
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el tipo %, código % en el área %.',
            'Tipo de necesidad', 'TIP_NEC_COT', 'Gestión de Cotizaciones';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (t.codigo_abreviacion = 'TIP_NEC_COT' OR t.nombre = 'Tipo de necesidad')
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos con el nombre % o código % en el área %.',
            'Tipo de necesidad', 'TIP_NEC_COT', 'Gestión de Cotizaciones';
    END IF;
END $$;

-- 2. Tipo de parámetro propio de este catálogo.
INSERT INTO parametros.tipo_parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT 'Tipo de necesidad',
       'Tipos de necesidad para la solicitud de cotización y sus ítems. [Semilla: issue #41]',
       'TIP_NEC_COT',
       TRUE,
       COALESCE((SELECT MAX(t.numero_orden)
                 FROM parametros.tipo_parametro t
                 WHERE t.area_tipo_id = a.id), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       a.id
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id
        AND (t.codigo_abreviacion = 'TIP_NEC_COT'
             OR t.nombre = 'Tipo de necesidad')
  );

-- 3. Validación preventiva de identidad de los valores del catálogo.
-- Rechaza colisiones parciales y registros duplicados por código o nombre.
DO $$
DECLARE
    v_tipo_id INTEGER;
    v_tipo_count INTEGER;
    v_valor RECORD;
    v_coincidencias INTEGER;
    v_coincidencias_exactas INTEGER;
BEGIN
    SELECT COUNT(*), MIN(t.id)
      INTO v_tipo_count, v_tipo_id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.codigo_abreviacion = 'TIP_NEC_COT';

    IF v_tipo_count <> 1 THEN
        RAISE EXCEPTION
            'Se esperaba exactamente un tipo TIP_NEC_COT y se encontraron %.',
            v_tipo_count;
    END IF;

    FOR v_valor IN
        SELECT *
        FROM (VALUES
            ('BIEN', 'Bien'),
            ('SERVICIO', 'Servicio'),
            ('BIENES_SERVICIOS', 'Bienes y servicios')
        ) AS esperado(codigo, nombre)
    LOOP
        SELECT COUNT(*),
               COUNT(*) FILTER (
                   WHERE p.codigo_abreviacion = v_valor.codigo
                     AND p.nombre = v_valor.nombre
               )
          INTO v_coincidencias, v_coincidencias_exactas
        FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND (
              p.codigo_abreviacion = v_valor.codigo
              OR p.nombre = v_valor.nombre
          );

        IF v_coincidencias > 1 THEN
            RAISE EXCEPTION
                'Hay varias filas coincidentes para el parámetro código % y nombre %.',
                v_valor.codigo, v_valor.nombre;
        ELSIF v_coincidencias = 1 AND v_coincidencias_exactas <> 1 THEN
            RAISE EXCEPTION
                'Conflicto de identidad para el parámetro código % y nombre %.',
                v_valor.codigo, v_valor.nombre;
        END IF;
    END LOOP;
END $$;

-- 4. Inserción de valores: solo se insertan los códigos que aún no existen en este tipo.
INSERT INTO parametros.parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
SELECT v.nombre,
       v.descripcion || ' [Semilla: issue #41]',
       v.codigo_abreviacion,
       TRUE,
       v.numero_orden,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       t.id,
       NULL
FROM (VALUES
    ('BIEN', 'Bien', 'Necesidad asociada a un bien.', 1),
    ('SERVICIO', 'Servicio', 'Necesidad asociada a un servicio.', 2),
    ('BIENES_SERVICIOS', 'Bienes y servicios', 'Necesidad que combina bienes y servicios.', 3)
) AS v(codigo_abreviacion, nombre, descripcion, numero_orden)
JOIN parametros.area_tipo a
  ON a.nombre = 'Gestión de Cotizaciones'
 AND a.codigo_abreviacion = 'COTIZACIONES'
JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id
 AND t.codigo_abreviacion = 'TIP_NEC_COT'
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.parametro p
    WHERE p.tipo_parametro_id = t.id
      AND (p.codigo_abreviacion = v.codigo_abreviacion OR p.nombre = v.nombre)
)
-- Los ids se asignan en el orden del catálogo.
ORDER BY v.numero_orden;

COMMIT;
