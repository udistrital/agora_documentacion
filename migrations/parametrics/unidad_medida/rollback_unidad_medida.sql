SET client_encoding TO 'UTF8';
-- =============================================================================
-- Script   : rollback_unidad_medida.sql
-- Proposito: Revertir insert_unidad_medida.sql
-- Issue #91: reversión controlada. Antes borraba los 63 códigos de U_COMERCIO y
--            el tipo sin distinguir quién los creó. Ahora solo elimina lo marcado
--            [Semilla: issue #91]; lo que no tiene marca (por ejemplo, el listado
--            cargado en pruebas por la #50) se conserva.
-- Orden    : parametro -> tipo_parametro -> area_tipo
-- Seguridad: valida duplicados y dependencias en parametros antes de borrar;
--            el tipo y el área solo se borran si tienen la marca y quedan vacíos
--            (el área UM es compartida con Longitud, Masa, Tiempo y otros).
-- ADVERTENCIA: solo revisa dependencias dentro del esquema parametros.
--   Cotizaciones guarda estos ids en det_solicitud_cotizacion.unidad_medida_id y
--   hist_det_solicitud_cotizacion.unidad_medida_id, en otra base. No ejecutar
--   donde ya haya solicitudes con estas unidades; confirmarlo antes con una
--   consulta de solo lectura en esa base.
-- =============================================================================

BEGIN;

-- 1. Validaciones.
DO $$
DECLARE
    v_tipo_id parametros.tipo_parametro.id%TYPE;
BEGIN
    IF (SELECT COUNT(*) FROM parametros.area_tipo WHERE codigo_abreviacion = 'UM') > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varias áreas UM.';
    END IF;

    IF (SELECT COUNT(*) FROM parametros.tipo_parametro t
        JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
        WHERE a.codigo_abreviacion = 'UM'
          AND (t.codigo_abreviacion = 'U_COMERCIO' OR t.nombre = 'UNIDAD DE COMERCIALIZACIÓN')) > 1 THEN
        RAISE EXCEPTION 'Rollback cancelado: hay varios tipos U_COMERCIO.';
    END IF;

    SELECT t.id INTO v_tipo_id
    FROM parametros.tipo_parametro t
    JOIN parametros.area_tipo a ON a.id = t.area_tipo_id
    WHERE a.codigo_abreviacion = 'UM'
      AND t.codigo_abreviacion = 'U_COMERCIO'
      AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN';

    IF v_tipo_id IS NULL THEN
        RAISE NOTICE 'El tipo U_COMERCIO no existe. No hay registros que revertir.';
        RETURN;
    END IF;

    IF EXISTS (
        SELECT p.codigo_abreviacion FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
        GROUP BY p.codigo_abreviacion HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay códigos repetidos en U_COMERCIO.';
    END IF;

    IF EXISTS (
        SELECT 1 FROM parametros.parametro p
        WHERE p.tipo_parametro_id = v_tipo_id
          AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
          AND (EXISTS (SELECT 1 FROM parametros.parametro_periodo pp WHERE pp.parametro_id = p.id)
               OR EXISTS (SELECT 1 FROM parametros.parametro h WHERE h.parametro_padre_id = p.id))
    ) THEN
        RAISE EXCEPTION 'Rollback cancelado: hay unidades marcadas con dependencias.';
    END IF;
END $$;

-- 2. Unidades creadas por el cargue (solo los 63 códigos del listado).
DELETE FROM parametros.parametro p
USING parametros.tipo_parametro t, parametros.area_tipo a
WHERE p.tipo_parametro_id = t.id
  AND a.id = t.area_tipo_id
  AND a.codigo_abreviacion = 'UM'
  AND t.codigo_abreviacion = 'U_COMERCIO'
  AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
  AND strpos(COALESCE(p.descripcion, ''), '[Semilla: issue #91]') > 0
  AND p.codigo_abreviacion IN (
      'UND',
      'CAJA',
      'PAQUETE',
      'PQT_UND',
      'DOCENA',
      'MEDIA_DOC',
      'PAR',
      'JUEGO',
      'KIT',
      'LOTE',
      'BOLSA',
      'BULTO',
      'SACO',
      'ESTIBA',
      'ROLLO',
      'BOBINA',
      'ENVASE',
      'BOTELLA',
      'LATA',
      'FRASCO',
      'SERVICIO',
      'HORA_SERV',
      'JORNADA',
      'DIA_SERV',
      'MES_SERV',
      'VISITA',
      'SESION',
      'CONSULTA',
      'PROCED',
      'PROYECTO',
      'CONTRATO',
      'LICENCIA',
      'SUSCRIP',
      'MEMBRESIA',
      'ACCESO',
      'ENTRADA',
      'BOLETO',
      'CUPO',
      'MATRICULA',
      'INSCRIPCION',
      'CREDITO',
      'PUNTO',
      'TRANSACCION',
      'OPERACION',
      'DOCUMENTO',
      'PAGINA',
      'COPIA',
      'IMPRESION',
      'PUBLICACION',
      'ANUNCIO',
      'REGISTRO',
      'SOLICITUD',
      'EXPEDIENTE',
      'EVENTO',
      'VIAJE',
      'ENVIO',
      'ENTREGA',
      'PALABRA',
      'CARACTER',
      'USUARIO',
      'CUENTA',
      'DISPOSITIVO',
      'PTO_SERV'
  );

-- 3. Tipo, solo si lo creó el cargue y quedó vacío.
DELETE FROM parametros.tipo_parametro t
USING parametros.area_tipo a
WHERE a.id = t.area_tipo_id
  AND a.codigo_abreviacion = 'UM'
  AND t.codigo_abreviacion = 'U_COMERCIO'
  AND t.nombre = 'UNIDAD DE COMERCIALIZACIÓN'
  AND strpos(COALESCE(t.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id);

-- 4. Área UM, solo si la creó el cargue y quedó sin tipos.
DELETE FROM parametros.area_tipo a
WHERE a.codigo_abreviacion = 'UM'
  AND strpos(COALESCE(a.descripcion, ''), '[Semilla: issue #91]') > 0
  AND NOT EXISTS (SELECT 1 FROM parametros.tipo_parametro t WHERE t.area_tipo_id = a.id);

COMMIT;
