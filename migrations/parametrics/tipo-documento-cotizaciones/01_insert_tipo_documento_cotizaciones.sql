SET client_encoding TO 'UTF8';
-- ========================================================================
-- Depuración #82 (2026-12-09). Solo se agregaron líneas; el contenido original queda intacto.
-- D6: se fija la codificación del cliente en UTF8 para que tildes y Ñ no fallen según la terminal.
-- ========================================================================

-- =============================================================================
-- Script   : 01_insert_tipo_documento_cotizaciones.sql
-- Issue    : #41 - Creación de scripts SQL de los parámetros de Cotizaciones
-- Catálogo : Tipo de documento de Cotizaciones
-- Fuente   : Issue #32, propuesta V2; documentos de la etapa de solicitud/publicación: estudios previos, anexo técnico y CDP.
-- Motor    : PostgreSQL | Esquema: parametros
-- Orden    : area_tipo -> tipo_parametro -> parametro
-- Idempotente: sí; identifica registros mediante códigos de abreviación.
-- Issue #91: el catálogo queda con los dos tipos dinámicos acordados el
--            10 de diciembre (#90): DOC_INFOR para los anexos de la solicitud,
--            y DOC_REQ y DOC_COMP para los documentos exigidos al oferente,
--            según sean obligatorios o complementarios.
--            - Crea solo DOC_INFOR, DOC_REQ y DOC_COMP, en el orden del listado.
--            - Inactiva (no borra) ESTUDIOS_PREVIOS, ANEXO_TECNICO y CDP si
--              existen, marcándolos [Inactivado: issue #91]: ningún cliente
--              ni servicio de V2 los usa.
--            - Al final comprueba que queden exactamente los 3 tipos vigentes
--              activos; si no, cancela todo el cargue.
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
              (t.codigo_abreviacion = 'TIP_DOC_COT' AND t.nombre IS DISTINCT FROM 'Tipo de documento de Cotizaciones')
              OR
              (t.nombre = 'Tipo de documento de Cotizaciones' AND t.codigo_abreviacion IS DISTINCT FROM 'TIP_DOC_COT')
          )
    ) THEN
        RAISE EXCEPTION 'Conflicto de identidad para el tipo %, código % en el área %.',
            'Tipo de documento de Cotizaciones', 'TIP_DOC_COT', 'Gestión de Cotizaciones';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.nombre = 'Gestión de Cotizaciones'
          AND a.codigo_abreviacion = 'COTIZACIONES'
          AND (t.codigo_abreviacion = 'TIP_DOC_COT' OR t.nombre = 'Tipo de documento de Cotizaciones')
    ) > 1 THEN
        RAISE EXCEPTION 'Hay varios tipos con el nombre % o código % en el área %.',
            'Tipo de documento de Cotizaciones', 'TIP_DOC_COT', 'Gestión de Cotizaciones';
    END IF;
END $$;

-- 2. Tipo de parámetro propio de este catálogo.
INSERT INTO parametros.tipo_parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT 'Tipo de documento de Cotizaciones',
       'Documentos de Cotizaciones separados del catálogo de personas. [Semilla: issue #41]',
       'TIP_DOC_COT',
       TRUE,
       COALESCE((SELECT MAX(t.numero_orden)
                 FROM parametros.tipo_parametro t
                 WHERE t.area_tipo_id = a.id), 0) + 1,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP,
       a.id
FROM parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND NOT EXISTS (
      SELECT 1 FROM parametros.tipo_parametro t
      WHERE t.area_tipo_id = a.id
        AND (t.codigo_abreviacion = 'TIP_DOC_COT'
             OR t.nombre = 'Tipo de documento de Cotizaciones')
  );

-- 3. Valores: solo se insertan los códigos que aún no existen en este tipo.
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
    -- Issue #91: ESTUDIOS_PREVIOS (1), ANEXO_TECNICO (2) y CDP (3) ya no se crean.
    ('DOC_INFOR', 'Documentación informativa', 'Documentación informativa asociada a la cotización.', 4),
    ('DOC_REQ', 'Documentación requerida', 'Documentación requerida para la cotización.', 5),
    ('DOC_COMP', 'Documentación complementaria', 'Documentación complementaria asociada a la cotización.', 6)
) AS v(codigo_abreviacion, nombre, descripcion, numero_orden)
JOIN parametros.area_tipo a ON a.nombre = 'Gestión de Cotizaciones'
JOIN parametros.tipo_parametro t
  ON t.area_tipo_id = a.id
 AND t.codigo_abreviacion = 'TIP_DOC_COT'
WHERE NOT EXISTS (
    SELECT 1 FROM parametros.parametro p
    WHERE p.tipo_parametro_id = t.id
      AND (p.codigo_abreviacion = v.codigo_abreviacion OR p.nombre = v.nombre)
)
ORDER BY v.numero_orden;

-- 4. Issue #91: inactiva los tres tipos fijos de la primera versión, si existen
--    (pruebas). No se borran, para no romper ids que ya se hayan usado.
UPDATE parametros.parametro p
SET activo = FALSE,
    descripcion = COALESCE(p.descripcion, '') || ' [Inactivado: issue #91]',
    fecha_modificacion = CURRENT_TIMESTAMP
FROM (VALUES
    ('ESTUDIOS_PREVIOS', 'Estudios previos'),
    ('ANEXO_TECNICO', 'Anexo técnico'),
    ('CDP', 'Certificado de disponibilidad presupuestal (CDP)')
) AS v(codigo_abreviacion, nombre),
     parametros.tipo_parametro t, parametros.area_tipo a
WHERE a.nombre = 'Gestión de Cotizaciones'
  AND a.codigo_abreviacion = 'COTIZACIONES'
  AND t.area_tipo_id = a.id
  AND t.codigo_abreviacion = 'TIP_DOC_COT'
  AND p.tipo_parametro_id = t.id
  AND p.codigo_abreviacion = v.codigo_abreviacion
  AND p.nombre = v.nombre
  AND p.activo
  AND strpos(COALESCE(p.descripcion, ''), '[Inactivado: issue #91]') = 0;

-- 5. Issue #91: comprobación final. TIP_DOC_COT debe quedar activo y con
--    exactamente DOC_INFOR, DOC_REQ y DOC_COMP activos (código y nombre).
--    Si no, se cancela todo el cargue (nada queda aplicado).
DO $$
DECLARE
    v_tipo      integer;
    v_activos   integer;
    v_esperados integer;
BEGIN
    SELECT COUNT(*) INTO v_tipo
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.codigo_abreviacion = 'TIP_DOC_COT'
      AND t.activo;

    SELECT COUNT(*) INTO v_activos
    FROM parametros.parametro p
    JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.nombre = 'Gestión de Cotizaciones'
      AND a.codigo_abreviacion = 'COTIZACIONES'
      AND t.codigo_abreviacion = 'TIP_DOC_COT'
      AND p.activo;

    SELECT COUNT(*) INTO v_esperados
    FROM (VALUES
        ('DOC_INFOR', 'Documentación informativa'),
        ('DOC_REQ', 'Documentación requerida'),
        ('DOC_COMP', 'Documentación complementaria')
    ) AS v(codigo_abreviacion, nombre)
    JOIN parametros.area_tipo a
      ON a.nombre = 'Gestión de Cotizaciones' AND a.codigo_abreviacion = 'COTIZACIONES'
    JOIN parametros.tipo_parametro t
      ON t.area_tipo_id = a.id AND t.codigo_abreviacion = 'TIP_DOC_COT'
    JOIN parametros.parametro p
      ON p.tipo_parametro_id = t.id
     AND p.codigo_abreviacion = v.codigo_abreviacion
     AND p.nombre = v.nombre
     AND p.activo;

    IF v_tipo <> 1 OR v_activos <> 3 OR v_esperados <> 3 THEN
        RAISE EXCEPTION 'Cargue cancelado: quedarían % tipos TIP_DOC_COT activos y % valores activos, de ellos % vigentes (se esperan 1, 3 y 3). No se aplicó ningún cambio.',
            v_tipo, v_activos, v_esperados;
    END IF;
    RAISE NOTICE 'Comprobación final OK: TIP_DOC_COT con DOC_INFOR, DOC_REQ y DOC_COMP activos.';
END $$;

COMMIT;
