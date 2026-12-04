--
-- PostgreSQL database dump
--

\restrict Yo2sl3aNwitA69vNeKzf6bW61A5zpI1bHlbF7x8Q9Qf0fEGnIgMviYfW9RJeyKg

-- Dumped from database version 15.17
-- Dumped by pg_dump version 15.17

-- Started on 2026-10-29 18:35:54 UTC

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 10 (class 2615 OID 2362307)
-- Name: agora; Type: SCHEMA; Schema: -; Owner: agora_admin
--

CREATE SCHEMA agora;


ALTER SCHEMA agora OWNER TO agora_admin;

--
-- TOC entry 5291 (class 0 OID 0)
-- Dependencies: 10
-- Name: SCHEMA agora; Type: COMMENT; Schema: -; Owner: agora_admin
--

COMMENT ON SCHEMA agora IS 'Informacion proveedores AGORA e informacion de procesos de cotizacion, almacena informacion de supervisores y ordenadores del gasto ';


--
-- TOC entry 230 (class 1259 OID 2362325)
-- Name: param_codigo_validacion_id_codigo_validacion_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.param_codigo_validacion_id_codigo_validacion_seq OWNER TO agora_admin;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 231 (class 1259 OID 2362326)
-- Name: codigo_validacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.codigo_validacion (
    id_codigo_validacion integer DEFAULT nextval('agora.param_codigo_validacion_id_codigo_validacion_seq'::regclass) NOT NULL,
    id_tabla integer NOT NULL,
    tipo_certificacion numeric(2,0) NOT NULL,
    fecha timestamp without time zone NOT NULL
);


ALTER TABLE agora.codigo_validacion OWNER TO agora_admin;

--
-- TOC entry 5294 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN codigo_validacion.tipo_certificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.codigo_validacion.tipo_certificacion IS '1: Evaluacion 2: Objeto';


--
-- TOC entry 232 (class 1259 OID 2362330)
-- Name: prov_contrato_id_contrato_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_contrato_id_contrato_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_contrato_id_contrato_seq OWNER TO agora_admin;

--
-- TOC entry 233 (class 1259 OID 2362331)
-- Name: contrato_evaluacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.contrato_evaluacion (
    id_contrato integer DEFAULT nextval('agora.prov_contrato_id_contrato_seq'::regclass) NOT NULL,
    numero_contrato numeric(10,0) NOT NULL,
    vigencia numeric(4,0) NOT NULL,
    documento_evaluador character varying(25) NOT NULL,
    fecha_registro date NOT NULL,
    numero_necesidad numeric(14,0) NOT NULL,
    estado character varying(12),
    unidad_ejecutora numeric(2,0) DEFAULT 1 NOT NULL,
    CONSTRAINT ckc_estado_cont CHECK (((estado)::text = ANY (ARRAY[('RELACIONADO'::character varying)::text, ('EVALUADO'::character varying)::text])))
);


ALTER TABLE agora.contrato_evaluacion OWNER TO agora_admin;

--
-- TOC entry 5297 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN contrato_evaluacion.vigencia; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.contrato_evaluacion.vigencia IS 'Vigencia del Contrato';


--
-- TOC entry 5298 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN contrato_evaluacion.documento_evaluador; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.contrato_evaluacion.documento_evaluador IS 'Número de Documento de la Persona que Evalua el Contrato, puede ser un INTERVENTOR o un SUPERVISOR';


--
-- TOC entry 5299 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN contrato_evaluacion.numero_necesidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.contrato_evaluacion.numero_necesidad IS 'Número de la Necesidad Asociada al Contrato';


--
-- TOC entry 234 (class 1259 OID 2362337)
-- Name: prov_contrato_id_relacion_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_contrato_id_relacion_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_contrato_id_relacion_seq OWNER TO agora_admin;

--
-- TOC entry 235 (class 1259 OID 2362338)
-- Name: contrato_proveedor; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.contrato_proveedor (
    id_relacion integer DEFAULT nextval('agora.prov_contrato_id_relacion_seq'::regclass) NOT NULL,
    id_contrato integer NOT NULL,
    id_proveedor integer NOT NULL,
    vigencia numeric(4,0) NOT NULL
);


ALTER TABLE agora.contrato_proveedor OWNER TO agora_admin;

--
-- TOC entry 5302 (class 0 OID 0)
-- Dependencies: 235
-- Name: COLUMN contrato_proveedor.vigencia; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.contrato_proveedor.vigencia IS 'Año actual en que se registra el contrato';


--
-- TOC entry 236 (class 1259 OID 2362342)
-- Name: estado_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.estado_cotizacion (
    id integer NOT NULL,
    nombre character varying(20) NOT NULL,
    estado boolean NOT NULL,
    descripcion character varying(250)
);


ALTER TABLE agora.estado_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5304 (class 0 OID 0)
-- Dependencies: 236
-- Name: TABLE estado_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.estado_cotizacion IS 'tabla que parametriza los estados de una cotizacion(Elaborada, Abierta, En Estudio y Cerrada)';


--
-- TOC entry 5305 (class 0 OID 0)
-- Dependencies: 236
-- Name: COLUMN estado_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_cotizacion.id IS 'identificador unico de la tabla';


--
-- TOC entry 5306 (class 0 OID 0)
-- Dependencies: 236
-- Name: COLUMN estado_cotizacion.nombre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_cotizacion.nombre IS 'nombre del estadon de la cotizacion';


--
-- TOC entry 5307 (class 0 OID 0)
-- Dependencies: 236
-- Name: COLUMN estado_cotizacion.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_cotizacion.estado IS 'estado del registro';


--
-- TOC entry 5308 (class 0 OID 0)
-- Dependencies: 236
-- Name: COLUMN estado_cotizacion.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_cotizacion.descripcion IS 'descripcion adicional del parametro';


--
-- TOC entry 237 (class 1259 OID 2362345)
-- Name: estado_solicitud_modificacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.estado_solicitud_modificacion (
    id integer NOT NULL,
    nombre character varying(50) NOT NULL,
    descripcion character varying(250),
    codigo_abreviacion character varying(20),
    activo smallint NOT NULL,
    numero_orden numeric(5,2)
);


ALTER TABLE agora.estado_solicitud_modificacion OWNER TO agora_admin;

--
-- TOC entry 5310 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE estado_solicitud_modificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.estado_solicitud_modificacion IS 'Tabla que almacena los estados de las solicitud de modificacion de una cotizacion.';


--
-- TOC entry 5311 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN estado_solicitud_modificacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_solicitud_modificacion.id IS 'Identificador primario de la tabla';


--
-- TOC entry 5312 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN estado_solicitud_modificacion.nombre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_solicitud_modificacion.nombre IS 'Nombre del parametro estado solicitud de modificacion.';


--
-- TOC entry 5313 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN estado_solicitud_modificacion.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_solicitud_modificacion.descripcion IS 'Descripción opcional del parámetro.';


--
-- TOC entry 5314 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN estado_solicitud_modificacion.codigo_abreviacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_solicitud_modificacion.codigo_abreviacion IS 'Código de abreviación, sigla, acrónimo u otra representación corta del registro si se requiere.';


--
-- TOC entry 5315 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN estado_solicitud_modificacion.activo; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_solicitud_modificacion.activo IS 'Indica si el parametro esta activo';


--
-- TOC entry 5316 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN estado_solicitud_modificacion.numero_orden; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.estado_solicitud_modificacion.numero_orden IS 'En dado caso que se necesite establecer un orden a los registros que no se encuentre definido por aplicación ni por BD. Allí se almacena permitiendo realizar subitems mediante la precisión.';


--
-- TOC entry 238 (class 1259 OID 2362348)
-- Name: estado_solicitud_modificacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.estado_solicitud_modificacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.estado_solicitud_modificacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 5318 (class 0 OID 0)
-- Dependencies: 238
-- Name: estado_solicitud_modificacion_id_seq; Type: SEQUENCE OWNED BY; Schema: agora; Owner: agora_admin
--

ALTER SEQUENCE agora.estado_solicitud_modificacion_id_seq OWNED BY agora.estado_solicitud_modificacion.id;


--
-- TOC entry 239 (class 1259 OID 2362349)
-- Name: prov_evaluacion_id_evaluacion_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_evaluacion_id_evaluacion_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_evaluacion_id_evaluacion_seq OWNER TO agora_admin;

--
-- TOC entry 240 (class 1259 OID 2362350)
-- Name: evaluacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.evaluacion (
    id_evaluacion integer DEFAULT nextval('agora.prov_evaluacion_id_evaluacion_seq'::regclass) NOT NULL,
    id_contrato integer NOT NULL,
    fecha_registro date NOT NULL,
    tiemo_entrega character varying(2) NOT NULL,
    cantidades character varying(2) NOT NULL,
    conformidad character varying(2) NOT NULL,
    funcionalidad_adicional character varying(2) NOT NULL,
    reclamaciones character varying(2) NOT NULL,
    reclamacion_solucion character varying(2) DEFAULT 0 NOT NULL,
    servicio_venta character varying(2) NOT NULL,
    procedimientos character varying(2) NOT NULL,
    garantia character varying(2) NOT NULL,
    garantia_satisfaccion character varying(2) DEFAULT 0 NOT NULL,
    puntaje_total numeric(3,0) DEFAULT 0 NOT NULL,
    clasificacion character varying DEFAULT 0 NOT NULL
);


ALTER TABLE agora.evaluacion OWNER TO agora_admin;

--
-- TOC entry 5321 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.id_contrato; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.id_contrato IS 'ID del contrato';


--
-- TOC entry 5322 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.fecha_registro; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.fecha_registro IS 'Fecha en que se registro la evaluación';


--
-- TOC entry 5323 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.tiemo_entrega; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.tiemo_entrega IS '12: si; 0: no';


--
-- TOC entry 5324 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.cantidades; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.cantidades IS '12: si; 0: no';


--
-- TOC entry 5325 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.conformidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.conformidad IS '20: si; 0: no';


--
-- TOC entry 5326 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.funcionalidad_adicional; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.funcionalidad_adicional IS '10: si; 0: no';


--
-- TOC entry 5327 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.reclamaciones; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.reclamaciones IS '0: si; 12: no';


--
-- TOC entry 5328 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.reclamacion_solucion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.reclamacion_solucion IS '12: si; 0: no';


--
-- TOC entry 5329 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.servicio_venta; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.servicio_venta IS '10: si; 0: no';


--
-- TOC entry 5330 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.procedimientos; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.procedimientos IS '9: excelente; 6: bueno; 3: regular; 0: malo';


--
-- TOC entry 5331 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.garantia; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.garantia IS '0: si; 15: no';


--
-- TOC entry 5332 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.garantia_satisfaccion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.garantia_satisfaccion IS '15: si; 0: no';


--
-- TOC entry 5333 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.puntaje_total; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.puntaje_total IS 'Puntaje total de la evaluación';


--
-- TOC entry 5334 (class 0 OID 0)
-- Dependencies: 240
-- Name: COLUMN evaluacion.clasificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.evaluacion.clasificacion IS 'Clasificacion:
A: mayor o igual a 100 puntos.
B: entre 45 y 79 puntos.
C: Menor o igual a 44 puntos.';


--
-- TOC entry 241 (class 1259 OID 2362360)
-- Name: forma_pago_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.forma_pago_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.forma_pago_id_seq OWNER TO agora_admin;

--
-- TOC entry 242 (class 1259 OID 2362361)
-- Name: forma_pago; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.forma_pago (
    id integer DEFAULT nextval('agora.forma_pago_id_seq'::regclass) NOT NULL,
    tipo_condicion integer NOT NULL,
    valor_condicion character varying(1000) NOT NULL,
    porcentaje_pago numeric(14,4) NOT NULL
);


ALTER TABLE agora.forma_pago OWNER TO agora_admin;

--
-- TOC entry 5337 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE forma_pago; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.forma_pago IS 'tabla que almacena la forma de pago de la cotizacion ';


--
-- TOC entry 5338 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN forma_pago.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_pago.id IS 'identificador unico de la tabla';


--
-- TOC entry 5339 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN forma_pago.tipo_condicion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_pago.tipo_condicion IS 'referencia al tipo de condicion que se impondra al paso puede ser tiempo o porcentaje';


--
-- TOC entry 5340 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN forma_pago.valor_condicion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_pago.valor_condicion IS 'corresponder al valor del porcentaje o del tiempo de la condicion';


--
-- TOC entry 5341 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN forma_pago.porcentaje_pago; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_pago.porcentaje_pago IS 'indica el porcentaje del pago que se desembolsara una vez cumplida la condicion ';


--
-- TOC entry 243 (class 1259 OID 2362367)
-- Name: forma_seleccion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.forma_seleccion (
    id integer NOT NULL,
    nombre character varying(20) NOT NULL,
    estado boolean NOT NULL,
    descripcion character varying(500)
);


ALTER TABLE agora.forma_seleccion OWNER TO agora_admin;

--
-- TOC entry 5343 (class 0 OID 0)
-- Dependencies: 243
-- Name: TABLE forma_seleccion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.forma_seleccion IS 'almacena las formas de selcción posibles para una cotizacion';


--
-- TOC entry 5344 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN forma_seleccion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_seleccion.id IS 'identificador unico de la tabla';


--
-- TOC entry 5345 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN forma_seleccion.nombre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_seleccion.nombre IS 'nombre de forma selección de la cotizacion';


--
-- TOC entry 5346 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN forma_seleccion.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_seleccion.estado IS 'estado del registro';


--
-- TOC entry 5347 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN forma_seleccion.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.forma_seleccion.descripcion IS 'descripcion adicional del parametro';


--
-- TOC entry 244 (class 1259 OID 2362372)
-- Name: informacion_interventor; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_interventor (
    id_interventor integer NOT NULL,
    id_proveedor numeric(10,0),
    id_dependencia integer,
    estado character varying(12),
    CONSTRAINT ckc_estado_int CHECK (((estado)::text = ANY (ARRAY[('ACTIVO'::character varying)::text, ('INACTIVO'::character varying)::text])))
);


ALTER TABLE agora.informacion_interventor OWNER TO agora_admin;

--
-- TOC entry 5349 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE informacion_interventor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.informacion_interventor IS 'tabla que se encarga de almacenar la informacion referente a los interventores de los contratos y que se vinculan a traves del banco de proveedores';


--
-- TOC entry 5350 (class 0 OID 0)
-- Dependencies: 244
-- Name: COLUMN informacion_interventor.id_interventor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_interventor.id_interventor IS 'identificador unico de la tabla';


--
-- TOC entry 5351 (class 0 OID 0)
-- Dependencies: 244
-- Name: COLUMN informacion_interventor.id_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_interventor.id_proveedor IS 'numero de documento del intervendor, es llave foranea de la tabla informacion_proveedor';


--
-- TOC entry 245 (class 1259 OID 2362376)
-- Name: informacion_interventor_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.informacion_interventor_id_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.informacion_interventor_id_seq OWNER TO agora_admin;

--
-- TOC entry 5353 (class 0 OID 0)
-- Dependencies: 245
-- Name: informacion_interventor_id_seq; Type: SEQUENCE OWNED BY; Schema: agora; Owner: agora_admin
--

ALTER SEQUENCE agora.informacion_interventor_id_seq OWNED BY agora.informacion_interventor.id_interventor;


--
-- TOC entry 246 (class 1259 OID 2362377)
-- Name: informacion_persona_juridica; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_persona_juridica (
    num_nit_empresa character varying(25) NOT NULL,
    digito_verificacion numeric(2,0),
    procedencia_empresa character varying(20) NOT NULL,
    id_ciudad_origen numeric(10,0),
    codigo_pais_dian numeric(5,0),
    codigo_postal numeric(20,0),
    tipo_identificacion_extranjera character varying(50),
    num_cedula_extranjeria character varying(25),
    num_pasaporte character varying(25),
    id_tipo_conformacion numeric(5,0) NOT NULL,
    monto_capital_autorizado numeric(16,2) NOT NULL,
    exclusividad_producto boolean NOT NULL,
    regimen_contributivo character varying(12) NOT NULL,
    pyme boolean NOT NULL,
    registro_mercantil boolean NOT NULL,
    sujeto_retencion boolean NOT NULL,
    agente_retenedor boolean NOT NULL,
    "responsable_ICA" boolean NOT NULL,
    "responsable_IVA" boolean NOT NULL,
    genero character varying(20) NOT NULL,
    nom_proveedor character varying(150) NOT NULL,
    CONSTRAINT ckc_genero CHECK (((genero)::text = ANY (ARRAY[('MASCULINO'::character varying)::text, ('FEMENINO'::character varying)::text, ('NO APLICA'::character varying)::text]))),
    CONSTRAINT ckc_procedencia_empresa CHECK (((procedencia_empresa)::text = ANY (ARRAY[('NACIONAL'::character varying)::text, ('EXTRANJERO'::character varying)::text]))),
    CONSTRAINT ckc_regimen CHECK (((regimen_contributivo)::text = ANY (ARRAY[('COMUN'::character varying)::text, ('SIMPLIFICADO'::character varying)::text]))),
    CONSTRAINT ckc_tipo_doc_extranjero CHECK (((tipo_identificacion_extranjera)::text = ANY (ARRAY[('CEDULA DE EXTRANJERIA'::character varying)::text, ('PASAPORTE'::character varying)::text])))
);


ALTER TABLE agora.informacion_persona_juridica OWNER TO agora_admin;

--
-- TOC entry 247 (class 1259 OID 2362384)
-- Name: informacion_persona_juridica_tipo_entidad; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_persona_juridica_tipo_entidad (
    id integer NOT NULL,
    nombre_perfil_entidad character varying(50),
    tipo_entidad_id integer NOT NULL,
    informacion_persona_juridica_id character varying(25) NOT NULL,
    estado integer NOT NULL
);


ALTER TABLE agora.informacion_persona_juridica_tipo_entidad OWNER TO agora_admin;

--
-- TOC entry 5356 (class 0 OID 0)
-- Dependencies: 247
-- Name: TABLE informacion_persona_juridica_tipo_entidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.informacion_persona_juridica_tipo_entidad IS 'Tabla para definir la relación de entidad Persona Juridica y tipo (Banco, Aseguradora, EPS.. etc)';


--
-- TOC entry 5357 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN informacion_persona_juridica_tipo_entidad.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_juridica_tipo_entidad.id IS 'Identificador único de la tabla de rompimiento de la relación';


--
-- TOC entry 5358 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN informacion_persona_juridica_tipo_entidad.nombre_perfil_entidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_juridica_tipo_entidad.nombre_perfil_entidad IS 'Nombre de identificación de la relación de la entidad y tipo Sí aplica - (Ejemplo: Diferenciar CAJA de EPS)';


--
-- TOC entry 5359 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN informacion_persona_juridica_tipo_entidad.tipo_entidad_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_juridica_tipo_entidad.tipo_entidad_id IS 'Identificador del tipo de relación de la entidad';


--
-- TOC entry 5360 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN informacion_persona_juridica_tipo_entidad.informacion_persona_juridica_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_juridica_tipo_entidad.informacion_persona_juridica_id IS 'Identificador de la entidad NIT';


--
-- TOC entry 5361 (class 0 OID 0)
-- Dependencies: 247
-- Name: COLUMN informacion_persona_juridica_tipo_entidad.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_juridica_tipo_entidad.estado IS 'Estado del parámetro tipo de la relación';


--
-- TOC entry 248 (class 1259 OID 2362387)
-- Name: informacion_persona_juridica_tipo_entidad_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.informacion_persona_juridica_tipo_entidad_id_seq OWNER TO agora_admin;

--
-- TOC entry 5363 (class 0 OID 0)
-- Dependencies: 248
-- Name: informacion_persona_juridica_tipo_entidad_id_seq; Type: SEQUENCE OWNED BY; Schema: agora; Owner: agora_admin
--

ALTER SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq OWNED BY agora.informacion_persona_juridica_tipo_entidad.id;


--
-- TOC entry 249 (class 1259 OID 2362388)
-- Name: informacion_persona_natural; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_persona_natural (
    tipo_documento numeric(5,0) NOT NULL,
    num_documento_persona character varying(25) NOT NULL,
    digito_verificacion numeric(2,0),
    primer_apellido character varying(50) NOT NULL,
    segundo_apellido character varying(50),
    primer_nombre character varying(50) NOT NULL,
    segundo_nombre character varying(50),
    cargo character varying(150),
    id_pais_nacimiento numeric(5,0) NOT NULL,
    perfil numeric(5,0) NOT NULL,
    profesion character varying(150),
    especialidad character varying(100),
    monto_capital_autorizado numeric(16,2),
    genero character varying(20),
    grupo_etnico character varying(20),
    comunidad_lgbt boolean DEFAULT false,
    cabeza_familia boolean DEFAULT false NOT NULL,
    personas_a_cargo boolean DEFAULT false NOT NULL,
    numero_personas_a_cargo numeric(10,0),
    estado_civil character varying(20) DEFAULT 'SOLTERO'::character varying NOT NULL,
    discapacitado boolean DEFAULT false NOT NULL,
    tipo_discapacidad character varying(20),
    declarante_renta boolean DEFAULT false NOT NULL,
    medicina_prepagada boolean DEFAULT false NOT NULL,
    valor_uvt_prepagada numeric(10,4),
    cuenta_ahorro_afc boolean DEFAULT false NOT NULL,
    num_cuenta_bancaria_afc character varying(15),
    id_entidad_bancaria_afc numeric(5,0),
    interes_vivienda_afc numeric(10,4),
    dependiente_hijo_menor_edad boolean DEFAULT false NOT NULL,
    dependiente_hijo_menos23_estudiando boolean DEFAULT false NOT NULL,
    dependiente_hijo_mas23_discapacitado boolean DEFAULT false NOT NULL,
    dependiente_conyuge boolean DEFAULT false NOT NULL,
    dependiente_padre_o_hermano boolean DEFAULT false NOT NULL,
    id_nucleo_basico numeric(10,0),
    id_arl integer,
    id_eps integer,
    id_fondo_pension integer,
    id_caja_compensacion integer,
    fecha_expedicion_documento date NOT NULL,
    id_ciudad_expedicion_documento numeric(5,0) NOT NULL,
    hijos boolean NOT NULL,
    numero_hijos numeric(4,0),
    pensionado boolean NOT NULL,
    anexohijos character varying(255),
    anexodeclaracion character varying(255),
    fecha_nacimiento date,
    valor_afc numeric(14,4),
    responsable_iva boolean,
    recide_colombia boolean,
    pension_voluntaria boolean,
    valor_pension_voluntaria numeric(10,4),
    migrante boolean,
    victima_conflicto boolean,
    identidad_genero character varying(50),
    orientacion_sexual character varying(50),
    persona_expuesta boolean,
    experiencia_laboral numeric(3,0),
    experiencia_profesional numeric(3,0),
    CONSTRAINT ckc_estado_civil CHECK (((estado_civil)::text = ANY (ARRAY[('SOLTERO'::character varying)::text, ('CASADO'::character varying)::text, ('UNION LIBRE'::character varying)::text, ('VIUDO'::character varying)::text, ('DIVORCIADO'::character varying)::text]))),
    CONSTRAINT ckc_etnia CHECK (((grupo_etnico)::text = ANY (ARRAY[('AFRODESCENDIENTES'::character varying)::text, ('INDIGENAS'::character varying)::text, ('RAIZALES'::character varying)::text, ('ROM'::character varying)::text, ('NO APLICA'::character varying)::text, ('PALENQUEROS'::character varying)::text]))),
    CONSTRAINT ckc_genero CHECK (((genero)::text = ANY (ARRAY[('MASCULINO'::character varying)::text, ('FEMENINO'::character varying)::text, ('NO APLICA'::character varying)::text])))
);


ALTER TABLE agora.informacion_persona_natural OWNER TO agora_admin;

--
-- TOC entry 5365 (class 0 OID 0)
-- Dependencies: 249
-- Name: COLUMN informacion_persona_natural.hijos; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_natural.hijos IS 'Es el valor para determinar si tiene hijos o no la persona';


--
-- TOC entry 5366 (class 0 OID 0)
-- Dependencies: 249
-- Name: COLUMN informacion_persona_natural.numero_hijos; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_natural.numero_hijos IS 'Número de hijos que tiene la persona';


--
-- TOC entry 5367 (class 0 OID 0)
-- Dependencies: 249
-- Name: COLUMN informacion_persona_natural.pensionado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_natural.pensionado IS 'Es el valor para determinar si la persona es pensionada o no';


--
-- TOC entry 5368 (class 0 OID 0)
-- Dependencies: 249
-- Name: COLUMN informacion_persona_natural.anexohijos; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_natural.anexohijos IS 'Archivo anexo documento soporte número de hijos';


--
-- TOC entry 5369 (class 0 OID 0)
-- Dependencies: 249
-- Name: COLUMN informacion_persona_natural.anexodeclaracion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_natural.anexodeclaracion IS 'Archivo anexo documento soporte declaración de renta';


--
-- TOC entry 5370 (class 0 OID 0)
-- Dependencies: 249
-- Name: COLUMN informacion_persona_natural.fecha_nacimiento; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_persona_natural.fecha_nacimiento IS 'Es el campo date para registrar la fecha de nacimiento de la persona';


--
-- TOC entry 250 (class 1259 OID 2362409)
-- Name: prov_proveedor_info_id_proveedor_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_proveedor_info_id_proveedor_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_proveedor_info_id_proveedor_seq OWNER TO agora_admin;

--
-- TOC entry 251 (class 1259 OID 2362410)
-- Name: informacion_proveedor; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_proveedor (
    id_proveedor numeric(10,0) DEFAULT nextval('agora.prov_proveedor_info_id_proveedor_seq'::regclass) NOT NULL,
    tipopersona character varying NOT NULL,
    num_documento character varying(25) NOT NULL,
    id_ciudad_contacto numeric(10,0) NOT NULL,
    direccion character varying(255) NOT NULL,
    correo character varying(320) NOT NULL,
    web character varying(255),
    nom_asesor character varying(255),
    tel_asesor character varying(50),
    descripcion character varying,
    puntaje_evaluacion numeric(3,0),
    clasificacion_evaluacion character varying,
    estado numeric(10,0) NOT NULL,
    tipo_cuenta_bancaria character varying(50) NOT NULL,
    num_cuenta_bancaria character varying(20) NOT NULL,
    id_entidad_bancaria numeric(5,0) NOT NULL,
    fecha_registro character varying(50) NOT NULL,
    fecha_ultima_modificacion character varying(50) NOT NULL,
    nom_proveedor character varying(150),
    anexorut character varying(255) NOT NULL,
    anexorup character varying(255),
    regimen_contributivo character varying(20),
    consentimiento boolean DEFAULT true,
    correo_pago character varying(320),
    CONSTRAINT ckc_regimen CHECK (((regimen_contributivo)::text = ANY (ARRAY[('COMUN'::character varying)::text, ('SIMPLIFICADO'::character varying)::text]))),
    CONSTRAINT ckc_tipo_cuenta CHECK (((tipo_cuenta_bancaria)::text = ANY (ARRAY[('AHORROS'::character varying)::text, ('CORRIENTE'::character varying)::text, ('EXTRANJERA'::character varying)::text, ('NO APLICA'::character varying)::text]))),
    CONSTRAINT ckc_tipo_persona CHECK (((tipopersona)::text = ANY (ARRAY[('NATURAL'::character varying)::text, ('JURIDICA'::character varying)::text, ('CONSORCIO'::character varying)::text, ('UNION TEMPORAL'::character varying)::text, ('EXTRANJERA'::character varying)::text])))
);


ALTER TABLE agora.informacion_proveedor OWNER TO agora_admin;

--
-- TOC entry 5373 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.id_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.id_proveedor IS 'id del proveedor - secuencia de proveedores';


--
-- TOC entry 5374 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.tipopersona; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.tipopersona IS 'Tipo de persona. N: Natural ; J: Juridica';


--
-- TOC entry 5375 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.num_documento; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.num_documento IS 'Nit o Cedula del proveedor';


--
-- TOC entry 5376 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.direccion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.direccion IS 'Municipio';


--
-- TOC entry 5377 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.correo; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.correo IS 'Correo';


--
-- TOC entry 5378 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.web; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.web IS 'Pagina web';


--
-- TOC entry 5379 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.puntaje_evaluacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.puntaje_evaluacion IS 'Puntaje total de las evaluaciones realizadas al proveedor';


--
-- TOC entry 5380 (class 0 OID 0)
-- Dependencies: 251
-- Name: COLUMN informacion_proveedor.clasificacion_evaluacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_proveedor.clasificacion_evaluacion IS 'Tipo de clasificacion del proveedor de acuerdo al puntaje total';


--
-- TOC entry 252 (class 1259 OID 2362420)
-- Name: sociedad_id_participante_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.sociedad_id_participante_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.sociedad_id_participante_seq OWNER TO agora_admin;

--
-- TOC entry 253 (class 1259 OID 2362421)
-- Name: informacion_sociedad_participante; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_sociedad_participante (
    id_participante numeric(10,0) DEFAULT nextval('agora.sociedad_id_participante_seq'::regclass) NOT NULL,
    id_proveedor_sociedad numeric(14,0),
    id_contratista numeric(14,0),
    porcentaje_participacion numeric(5,3),
    estado boolean DEFAULT true
);


ALTER TABLE agora.informacion_sociedad_participante OWNER TO agora_admin;

--
-- TOC entry 5383 (class 0 OID 0)
-- Dependencies: 253
-- Name: TABLE informacion_sociedad_participante; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.informacion_sociedad_participante IS 'tabla que almacena la relacion entre los contratistas y las sociedades';


--
-- TOC entry 5384 (class 0 OID 0)
-- Dependencies: 253
-- Name: COLUMN informacion_sociedad_participante.id_participante; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_participante.id_participante IS 'identificador unico de cada registro';


--
-- TOC entry 5385 (class 0 OID 0)
-- Dependencies: 253
-- Name: COLUMN informacion_sociedad_participante.id_proveedor_sociedad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_participante.id_proveedor_sociedad IS 'Identificación id_proveedor FK de la Tabla información_proveedor';


--
-- TOC entry 5386 (class 0 OID 0)
-- Dependencies: 253
-- Name: COLUMN informacion_sociedad_participante.id_contratista; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_participante.id_contratista IS 'numero de documento del contratista';


--
-- TOC entry 5387 (class 0 OID 0)
-- Dependencies: 253
-- Name: COLUMN informacion_sociedad_participante.porcentaje_participacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_participante.porcentaje_participacion IS 'porcentaje de participacion';


--
-- TOC entry 5388 (class 0 OID 0)
-- Dependencies: 253
-- Name: COLUMN informacion_sociedad_participante.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_participante.estado IS 'estado del registro';


--
-- TOC entry 254 (class 1259 OID 2362426)
-- Name: sociedad_id_sociedad_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.sociedad_id_sociedad_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.sociedad_id_sociedad_seq OWNER TO agora_admin;

--
-- TOC entry 255 (class 1259 OID 2362427)
-- Name: informacion_sociedad_temporal; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_sociedad_temporal (
    id_sociedad numeric(14,0) DEFAULT nextval('agora.sociedad_id_sociedad_seq'::regclass) NOT NULL,
    id_proveedor_sociedad numeric(14,0),
    digito_verificacion integer,
    representante numeric(14,0),
    representante_suplente numeric(14,0),
    estado boolean DEFAULT true
);


ALTER TABLE agora.informacion_sociedad_temporal OWNER TO agora_admin;

--
-- TOC entry 5391 (class 0 OID 0)
-- Dependencies: 255
-- Name: TABLE informacion_sociedad_temporal; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.informacion_sociedad_temporal IS 'tabla donde se almacena la informacion de las sociedades temporales como consorcios o uniones temporales';


--
-- TOC entry 5392 (class 0 OID 0)
-- Dependencies: 255
-- Name: COLUMN informacion_sociedad_temporal.id_sociedad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_temporal.id_sociedad IS 'identificador unico llave primaria de la tabla';


--
-- TOC entry 5393 (class 0 OID 0)
-- Dependencies: 255
-- Name: COLUMN informacion_sociedad_temporal.id_proveedor_sociedad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_temporal.id_proveedor_sociedad IS 'Identificación id_proveedor FK de la Tabla información_proveedor';


--
-- TOC entry 5394 (class 0 OID 0)
-- Dependencies: 255
-- Name: COLUMN informacion_sociedad_temporal.digito_verificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_temporal.digito_verificacion IS 'digito de verificacion de la sociedad temporal';


--
-- TOC entry 5395 (class 0 OID 0)
-- Dependencies: 255
-- Name: COLUMN informacion_sociedad_temporal.representante; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_temporal.representante IS 'documento del representante legal de la sociedad temporal ';


--
-- TOC entry 5396 (class 0 OID 0)
-- Dependencies: 255
-- Name: COLUMN informacion_sociedad_temporal.representante_suplente; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_temporal.representante_suplente IS 'documento del representante legal suplente de la sociedad temporal ';


--
-- TOC entry 5397 (class 0 OID 0)
-- Dependencies: 255
-- Name: COLUMN informacion_sociedad_temporal.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.informacion_sociedad_temporal.estado IS 'estado del registro';


--
-- TOC entry 256 (class 1259 OID 2362432)
-- Name: param_supervisor_id_supervisor_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.param_supervisor_id_supervisor_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.param_supervisor_id_supervisor_seq OWNER TO agora_admin;

--
-- TOC entry 257 (class 1259 OID 2362433)
-- Name: informacion_supervisor; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.informacion_supervisor (
    id_supervisor numeric(10,0) DEFAULT nextval('agora.param_supervisor_id_supervisor_seq'::regclass) NOT NULL,
    id_proveedor numeric(10,0) NOT NULL,
    id_dependencia integer NOT NULL,
    estado character varying(12),
    CONSTRAINT ckc_estado_sup CHECK (((estado)::text = ANY (ARRAY[('ACTIVO'::character varying)::text, ('INACTIVO'::character varying)::text])))
);


ALTER TABLE agora.informacion_supervisor OWNER TO agora_admin;

--
-- TOC entry 258 (class 1259 OID 2362438)
-- Name: prov_inhabilidad_id_inhabilidad_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_inhabilidad_id_inhabilidad_seq OWNER TO agora_admin;

--
-- TOC entry 259 (class 1259 OID 2362439)
-- Name: inhabilidad; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.inhabilidad (
    id_inhabilidad numeric(10,0) DEFAULT nextval('agora.prov_inhabilidad_id_inhabilidad_seq'::regclass) NOT NULL,
    id_proveedor numeric(10,0) NOT NULL,
    tipo_inhabilidad character varying(255) NOT NULL,
    tiempo_inhabilidad character varying(255) NOT NULL,
    fecha_inhabilidad date NOT NULL,
    descripcion character varying(255) NOT NULL,
    anexo_soporte character varying(150)
);


ALTER TABLE agora.inhabilidad OWNER TO agora_admin;

--
-- TOC entry 5402 (class 0 OID 0)
-- Dependencies: 259
-- Name: COLUMN inhabilidad.anexo_soporte; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.inhabilidad.anexo_soporte IS 'Campo para Alamacenar Dirrección Fisica de Documento Adjunto de Soporte';


--
-- TOC entry 260 (class 1259 OID 2362445)
-- Name: item_cotizacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.item_cotizacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.item_cotizacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 261 (class 1259 OID 2362446)
-- Name: item_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.item_cotizacion (
    id integer DEFAULT nextval('agora.item_cotizacion_id_seq'::regclass) NOT NULL,
    respuesta_cotizacion_proveedor integer NOT NULL,
    item_cotizacion_padre_id integer NOT NULL,
    valor_unitario numeric(18,2) NOT NULL,
    iva numeric(15,0),
    ficha_tecnica character varying(2000) NOT NULL
);


ALTER TABLE agora.item_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5405 (class 0 OID 0)
-- Dependencies: 261
-- Name: TABLE item_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.item_cotizacion IS 'tabla que almacena el detalle de los productos de la cotizacion';


--
-- TOC entry 5406 (class 0 OID 0)
-- Dependencies: 261
-- Name: COLUMN item_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion.id IS 'identificador primario de la tabla ';


--
-- TOC entry 5407 (class 0 OID 0)
-- Dependencies: 261
-- Name: COLUMN item_cotizacion.respuesta_cotizacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion.respuesta_cotizacion_proveedor IS 'referencia foranea a la tabla solicitud_cotizacion';


--
-- TOC entry 5408 (class 0 OID 0)
-- Dependencies: 261
-- Name: COLUMN item_cotizacion.item_cotizacion_padre_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion.item_cotizacion_padre_id IS 'Es el identificador del item Padre valores registrados por Solicitante';


--
-- TOC entry 5409 (class 0 OID 0)
-- Dependencies: 261
-- Name: COLUMN item_cotizacion.valor_unitario; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion.valor_unitario IS 'valor unitario del producto';


--
-- TOC entry 5410 (class 0 OID 0)
-- Dependencies: 261
-- Name: COLUMN item_cotizacion.iva; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion.iva IS 'Columna que almacena la relación de información del IVA del producto individual, % y existencia o exento';


--
-- TOC entry 5411 (class 0 OID 0)
-- Dependencies: 261
-- Name: COLUMN item_cotizacion.ficha_tecnica; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion.ficha_tecnica IS 'ficha tecnica del producto o servicio';


--
-- TOC entry 262 (class 1259 OID 2362452)
-- Name: item_cotizacion_padre_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.item_cotizacion_padre_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.item_cotizacion_padre_id_seq OWNER TO agora_admin;

--
-- TOC entry 263 (class 1259 OID 2362453)
-- Name: item_cotizacion_padre; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.item_cotizacion_padre (
    id integer DEFAULT nextval('agora.item_cotizacion_padre_id_seq'::regclass) NOT NULL,
    objeto_cotizacion_id integer NOT NULL,
    nombre character varying(300) NOT NULL,
    descripcion character varying(5000) NOT NULL,
    tipo_necesidad integer NOT NULL,
    unidad integer,
    tiempo_ejecucion numeric(4,0),
    cantidad numeric(10,2) NOT NULL
);


ALTER TABLE agora.item_cotizacion_padre OWNER TO agora_admin;

--
-- TOC entry 5414 (class 0 OID 0)
-- Dependencies: 263
-- Name: TABLE item_cotizacion_padre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.item_cotizacion_padre IS 'tabla que almacena el detalle de los productos de la cotizacion registrados por solicitante y estaticos para el proveedor';


--
-- TOC entry 5415 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.id IS 'identificador primario de la tabla ';


--
-- TOC entry 5416 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.objeto_cotizacion_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.objeto_cotizacion_id IS 'referencia foranea a la tabla objeto_cotizacion';


--
-- TOC entry 5417 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.nombre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.nombre IS 'nombre del producto';


--
-- TOC entry 5418 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.descripcion IS 'descripcion de o los productos';


--
-- TOC entry 5419 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.tipo_necesidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.tipo_necesidad IS 'refieren al tipo de item que se esta registrando (BIEN o SERVICIO)';


--
-- TOC entry 5420 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.unidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.unidad IS 'referencia foranea a la tabla de unidad de medida del producto en cuestion ';


--
-- TOC entry 5421 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.tiempo_ejecucion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.tiempo_ejecucion IS 'coorresponde al tiempo de ejecucion en caso de ser un servicio';


--
-- TOC entry 5422 (class 0 OID 0)
-- Dependencies: 263
-- Name: COLUMN item_cotizacion_padre.cantidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.item_cotizacion_padre.cantidad IS 'cantidad del producto';


--
-- TOC entry 264 (class 1259 OID 2362459)
-- Name: modificacion_item; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.modificacion_item (
    id integer DEFAULT nextval('agora.item_cotizacion_padre_id_seq'::regclass) NOT NULL,
    registro_anterior json NOT NULL,
    item_cotizacion_padre integer,
    fecha timestamp without time zone NOT NULL,
    solicitud_modificacion_cotizacion integer,
    base boolean DEFAULT false NOT NULL,
    registro_nuevo json DEFAULT '[{}]'::json NOT NULL
);


ALTER TABLE agora.modificacion_item OWNER TO agora_admin;

--
-- TOC entry 5424 (class 0 OID 0)
-- Dependencies: 264
-- Name: TABLE modificacion_item; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.modificacion_item IS 'almacena la trazabilidad de modificacion de un item de cotización';


--
-- TOC entry 5425 (class 0 OID 0)
-- Dependencies: 264
-- Name: COLUMN modificacion_item.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item.id IS 'identificador primario de la tabla ';


--
-- TOC entry 5426 (class 0 OID 0)
-- Dependencies: 264
-- Name: COLUMN modificacion_item.registro_anterior; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item.registro_anterior IS 'almacena toda la informacion del registro anterior';


--
-- TOC entry 5427 (class 0 OID 0)
-- Dependencies: 264
-- Name: COLUMN modificacion_item.item_cotizacion_padre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item.item_cotizacion_padre IS 'identificador foraneo que referencia al item modificado';


--
-- TOC entry 5428 (class 0 OID 0)
-- Dependencies: 264
-- Name: COLUMN modificacion_item.fecha; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item.fecha IS 'fecha de modificacion del item';


--
-- TOC entry 5429 (class 0 OID 0)
-- Dependencies: 264
-- Name: COLUMN modificacion_item.solicitud_modificacion_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item.solicitud_modificacion_cotizacion IS 'Referencia Foranera a la tabla solicitud_modificacion_cotizacion';


--
-- TOC entry 5430 (class 0 OID 0)
-- Dependencies: 264
-- Name: COLUMN modificacion_item.base; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item.base IS 'Campo para controlar base original del Cambio Cotización, solicitado y estado inicial de todo el registro general';


--
-- TOC entry 265 (class 1259 OID 2362467)
-- Name: modificacion_item_cotizacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.modificacion_item_cotizacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.modificacion_item_cotizacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 266 (class 1259 OID 2362468)
-- Name: modificacion_item_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.modificacion_item_cotizacion (
    id integer DEFAULT nextval('agora.modificacion_item_cotizacion_id_seq'::regclass) NOT NULL,
    registro_anterior json,
    item_cotizacion integer,
    fecha timestamp without time zone NOT NULL,
    registro_nuevo json NOT NULL,
    modificacion_respuesta_cotizacion_proveedor integer,
    base boolean DEFAULT false NOT NULL
);


ALTER TABLE agora.modificacion_item_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5433 (class 0 OID 0)
-- Dependencies: 266
-- Name: TABLE modificacion_item_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.modificacion_item_cotizacion IS 'almacena la trazabilidad de modificacion reespuesta para items de cotización por parte del proveedor';


--
-- TOC entry 5434 (class 0 OID 0)
-- Dependencies: 266
-- Name: COLUMN modificacion_item_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item_cotizacion.id IS 'identificador primario de la tabla';


--
-- TOC entry 5435 (class 0 OID 0)
-- Dependencies: 266
-- Name: COLUMN modificacion_item_cotizacion.registro_anterior; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item_cotizacion.registro_anterior IS 'almacena toda la informacion del registro anterior';


--
-- TOC entry 5436 (class 0 OID 0)
-- Dependencies: 266
-- Name: COLUMN modificacion_item_cotizacion.item_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item_cotizacion.item_cotizacion IS 'campo foraneo para item cotizacion informacion de items para respuesta de proveedor';


--
-- TOC entry 5437 (class 0 OID 0)
-- Dependencies: 266
-- Name: COLUMN modificacion_item_cotizacion.fecha; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item_cotizacion.fecha IS 'fecha de modificacion del item para respuesta proveedor
';


--
-- TOC entry 5438 (class 0 OID 0)
-- Dependencies: 266
-- Name: COLUMN modificacion_item_cotizacion.modificacion_respuesta_cotizacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item_cotizacion.modificacion_respuesta_cotizacion_proveedor IS 'campo foraneo para infroamcion general de modifiacion respuesta proveedor
';


--
-- TOC entry 5439 (class 0 OID 0)
-- Dependencies: 266
-- Name: COLUMN modificacion_item_cotizacion.base; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_item_cotizacion.base IS 'Campo para controlar base original del Cambio Cotización, solicitado y estado inicial de todo el registro general';


--
-- TOC entry 267 (class 1259 OID 2362475)
-- Name: modificacion_respuesta_cotizacion_proveedor_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.modificacion_respuesta_cotizacion_proveedor_id_seq OWNER TO agora_admin;

--
-- TOC entry 268 (class 1259 OID 2362476)
-- Name: modificacion_respuesta_cotizacion_proveedor; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.modificacion_respuesta_cotizacion_proveedor (
    id integer DEFAULT nextval('agora.modificacion_respuesta_cotizacion_proveedor_id_seq'::regclass) NOT NULL,
    registro_anterior json NOT NULL,
    respuesta_cotizacion_proveedor integer NOT NULL,
    fecha timestamp without time zone NOT NULL,
    registro_nuevo json NOT NULL,
    base boolean DEFAULT false NOT NULL
);


ALTER TABLE agora.modificacion_respuesta_cotizacion_proveedor OWNER TO agora_admin;

--
-- TOC entry 5442 (class 0 OID 0)
-- Dependencies: 268
-- Name: TABLE modificacion_respuesta_cotizacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor IS 'almacena la trazabilidad de modificacion de la información de  reespuesta  por parte del proveedor';


--
-- TOC entry 5443 (class 0 OID 0)
-- Dependencies: 268
-- Name: COLUMN modificacion_respuesta_cotizacion_proveedor.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_respuesta_cotizacion_proveedor.id IS 'identificador primario de la tabla';


--
-- TOC entry 5444 (class 0 OID 0)
-- Dependencies: 268
-- Name: COLUMN modificacion_respuesta_cotizacion_proveedor.registro_anterior; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_respuesta_cotizacion_proveedor.registro_anterior IS 'almacena toda la informacion del registro anterior';


--
-- TOC entry 5445 (class 0 OID 0)
-- Dependencies: 268
-- Name: COLUMN modificacion_respuesta_cotizacion_proveedor.fecha; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_respuesta_cotizacion_proveedor.fecha IS 'fecha de modificacion de información para respuesta proveedor';


--
-- TOC entry 5446 (class 0 OID 0)
-- Dependencies: 268
-- Name: COLUMN modificacion_respuesta_cotizacion_proveedor.registro_nuevo; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_respuesta_cotizacion_proveedor.registro_nuevo IS 'almacena toda la informacion del registro nuevo';


--
-- TOC entry 5447 (class 0 OID 0)
-- Dependencies: 268
-- Name: COLUMN modificacion_respuesta_cotizacion_proveedor.base; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.modificacion_respuesta_cotizacion_proveedor.base IS 'Campo para controlar base original del Cambio Cotización, solicitado y estado inicial de todo el registro general';


--
-- TOC entry 269 (class 1259 OID 2362483)
-- Name: prov_objeto_contratar_id_objeto_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_objeto_contratar_id_objeto_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_objeto_contratar_id_objeto_seq OWNER TO agora_admin;

--
-- TOC entry 270 (class 1259 OID 2362484)
-- Name: objeto_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.objeto_cotizacion (
    id integer DEFAULT nextval('agora.prov_objeto_contratar_id_objeto_seq'::regclass) NOT NULL,
    numero_solicitud character varying(14),
    vigencia numeric(4,0) NOT NULL,
    consecutivo numeric(25,0),
    fecha_registro date NOT NULL,
    fecha_solicitud_cotizacion date,
    estado_cotizacion integer,
    unidad_ejecutora integer DEFAULT 1 NOT NULL,
    tipo_necesidad integer NOT NULL,
    titulo_cotizacion character varying NOT NULL,
    fecha_apertura date NOT NULL,
    fecha_cierre date NOT NULL,
    objetivo character varying NOT NULL,
    requisitos character varying NOT NULL,
    observaciones character varying,
    ordenador_gasto integer NOT NULL,
    jefe_dependencia integer NOT NULL,
    justificacion_seleccion character varying,
    anexo_cotizacion character varying(150),
    informacion_proveedor numeric(6,0),
    medio_pago integer NOT NULL,
    plan_accion integer NOT NULL,
    usuario_creo character varying(25) NOT NULL,
    forma_seleccion_id integer,
    numero_necesidad numeric(15,0),
    jefe_dependencia_destino integer NOT NULL,
    tipo_contrato integer NOT NULL,
    criterio_seleccion character varying NOT NULL,
    plazo_ejecucion character varying NOT NULL
);


ALTER TABLE agora.objeto_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5450 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.id IS 'ID objeto a contratar';


--
-- TOC entry 5451 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.numero_solicitud; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.numero_solicitud IS 'Número de la Solicitud de Necesidad';


--
-- TOC entry 5452 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.vigencia; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.vigencia IS 'Número de la Vigencia de la Solicitud de Necesidad';


--
-- TOC entry 5453 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.fecha_registro; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.fecha_registro IS 'fecha en que se realizo el registro del objeto';


--
-- TOC entry 5454 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.fecha_solicitud_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.fecha_solicitud_cotizacion IS 'Fecha en que se realizo la solicitud de la cotizacion';


--
-- TOC entry 5455 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.estado_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.estado_cotizacion IS 'referencia foranea al estado de la cotizacion';


--
-- TOC entry 5456 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.titulo_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.titulo_cotizacion IS 'Es el título que el usuario registra para la Cotización';


--
-- TOC entry 5457 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.fecha_apertura; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.fecha_apertura IS 'Es la Fecha de Apertura de la Solicitud de Cotización';


--
-- TOC entry 5458 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.fecha_cierre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.fecha_cierre IS 'Es la Fecha de Cierre de la Solicitud de Cotización';


--
-- TOC entry 5459 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.objetivo; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.objetivo IS 'Es el Tema/Objetivos de la Solicitud de Cotización';


--
-- TOC entry 5460 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.requisitos; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.requisitos IS 'Son los Requisitos de la Solicitud de Cotización';


--
-- TOC entry 5461 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.observaciones; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.observaciones IS 'Son Observaciones Adicionales sobre la Solicitud de Cotización';


--
-- TOC entry 5462 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.ordenador_gasto; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.ordenador_gasto IS 'Es el identificador (framework) del Responsable de la Solicitud de Cotización';


--
-- TOC entry 5463 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.jefe_dependencia; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.jefe_dependencia IS 'Es el identificador del Solicitante Cargo Supervisor de la Solicitud de Cotización';


--
-- TOC entry 5464 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.justificacion_seleccion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.justificacion_seleccion IS 'Es la jutificción dela selección de una cotizción por sobre otras';


--
-- TOC entry 5465 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.anexo_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.anexo_cotizacion IS 'Se almacena el enlace del archivo que detalla la cotización relacionada';


--
-- TOC entry 5466 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.informacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.informacion_proveedor IS 'identificador que  relaciona la informacion del usuario que elaboro la cotizacion';


--
-- TOC entry 5467 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.medio_pago; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.medio_pago IS 'referencia a la tabla parametrica medio de pago ';


--
-- TOC entry 5468 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.plan_accion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.plan_accion IS 'referencia al plan de accion en caso de tenerno al cual la cotizacion busca contemplar';


--
-- TOC entry 5469 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.forma_seleccion_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.forma_seleccion_id IS 'Columna que almacena la relación de información de la forma de selección aplicada en la cotización';


--
-- TOC entry 5470 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.numero_necesidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.numero_necesidad IS 'Columna que almacena el número de la necesidad información de presupuesto de la cotización';


--
-- TOC entry 5471 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.jefe_dependencia_destino; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.jefe_dependencia_destino IS 'Es el identificador del Destino Cargo Jefe de la Solicitud de Cotización';


--
-- TOC entry 5472 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.tipo_contrato; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.tipo_contrato IS 'Relaciona el id de tipo_contrato para la cotización con la tipologia de ARGO';


--
-- TOC entry 5473 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.criterio_seleccion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.criterio_seleccion IS 'Relaciona la información de los criterios de seleccion del proveedor';


--
-- TOC entry 5474 (class 0 OID 0)
-- Dependencies: 270
-- Name: COLUMN objeto_cotizacion.plazo_ejecucion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion.plazo_ejecucion IS 'Relaciona la información del plazo de ejecución de la necesidad';


--
-- TOC entry 271 (class 1259 OID 2362491)
-- Name: objeto_cotizacion_actividad_ciiu_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.objeto_cotizacion_actividad_ciiu_id_seq OWNER TO agora_admin;

--
-- TOC entry 272 (class 1259 OID 2362492)
-- Name: objeto_cotizacion_actividad_ciiu; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.objeto_cotizacion_actividad_ciiu (
    id integer DEFAULT nextval('agora.objeto_cotizacion_actividad_ciiu_id_seq'::regclass) NOT NULL,
    objeto integer NOT NULL,
    subclase character varying(4) NOT NULL
);


ALTER TABLE agora.objeto_cotizacion_actividad_ciiu OWNER TO agora_admin;

--
-- TOC entry 5477 (class 0 OID 0)
-- Dependencies: 272
-- Name: COLUMN objeto_cotizacion_actividad_ciiu.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_actividad_ciiu.id IS 'llave primeria de la tabla';


--
-- TOC entry 273 (class 1259 OID 2362496)
-- Name: objeto_cotizacion_especificacion_tecnica; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.objeto_cotizacion_especificacion_tecnica (
    id integer NOT NULL,
    objeto integer NOT NULL,
    anexo_tecnico character varying NOT NULL
);


ALTER TABLE agora.objeto_cotizacion_especificacion_tecnica OWNER TO agora_admin;

--
-- TOC entry 5479 (class 0 OID 0)
-- Dependencies: 273
-- Name: COLUMN objeto_cotizacion_especificacion_tecnica.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_especificacion_tecnica.id IS 'Llave primaria de la tabla';


--
-- TOC entry 5480 (class 0 OID 0)
-- Dependencies: 273
-- Name: COLUMN objeto_cotizacion_especificacion_tecnica.objeto; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_especificacion_tecnica.objeto IS 'Llave foranea de la tabla objeto cotización';


--
-- TOC entry 5481 (class 0 OID 0)
-- Dependencies: 273
-- Name: COLUMN objeto_cotizacion_especificacion_tecnica.anexo_tecnico; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_especificacion_tecnica.anexo_tecnico IS 'Ruta archivo anexo técnico cotización';


--
-- TOC entry 274 (class 1259 OID 2362501)
-- Name: objeto_cotizacion_especificacion_tecnica_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.objeto_cotizacion_especificacion_tecnica_id_seq OWNER TO agora_admin;

--
-- TOC entry 5483 (class 0 OID 0)
-- Dependencies: 274
-- Name: objeto_cotizacion_especificacion_tecnica_id_seq; Type: SEQUENCE OWNED BY; Schema: agora; Owner: agora_admin
--

ALTER SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq OWNED BY agora.objeto_cotizacion_especificacion_tecnica.id;


--
-- TOC entry 275 (class 1259 OID 2362502)
-- Name: objeto_cotizacion_forma_pago; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.objeto_cotizacion_forma_pago (
    objeto_cotizacion_id integer,
    forma_pago_id integer
);


ALTER TABLE agora.objeto_cotizacion_forma_pago OWNER TO agora_admin;

--
-- TOC entry 5485 (class 0 OID 0)
-- Dependencies: 275
-- Name: TABLE objeto_cotizacion_forma_pago; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.objeto_cotizacion_forma_pago IS 'Tabla de rompimiento para la relacion del Objeto de Cotizacion con muchas Formas de Pago';


--
-- TOC entry 5486 (class 0 OID 0)
-- Dependencies: 275
-- Name: COLUMN objeto_cotizacion_forma_pago.objeto_cotizacion_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_forma_pago.objeto_cotizacion_id IS 'relaciona el objeto de cotizacion para la forma de pago';


--
-- TOC entry 5487 (class 0 OID 0)
-- Dependencies: 275
-- Name: COLUMN objeto_cotizacion_forma_pago.forma_pago_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_forma_pago.forma_pago_id IS 'relaciona la Forma de Pago relacionada al Objeto de Cotizacion';


--
-- TOC entry 276 (class 1259 OID 2362505)
-- Name: objeto_cotizacion_nucleo_basico_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.objeto_cotizacion_nucleo_basico_id_seq OWNER TO agora_admin;

--
-- TOC entry 277 (class 1259 OID 2362506)
-- Name: objeto_cotizacion_nucleo_basico; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.objeto_cotizacion_nucleo_basico (
    id integer DEFAULT nextval('agora.objeto_cotizacion_nucleo_basico_id_seq'::regclass) NOT NULL,
    objeto integer NOT NULL,
    nucleo numeric(10,0) NOT NULL
);


ALTER TABLE agora.objeto_cotizacion_nucleo_basico OWNER TO agora_admin;

--
-- TOC entry 5490 (class 0 OID 0)
-- Dependencies: 277
-- Name: COLUMN objeto_cotizacion_nucleo_basico.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.objeto_cotizacion_nucleo_basico.id IS 'llave primera de la tabla';


--
-- TOC entry 278 (class 1259 OID 2362510)
-- Name: observacion_solicitud_cotizacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.observacion_solicitud_cotizacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.observacion_solicitud_cotizacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 279 (class 1259 OID 2362511)
-- Name: observacion_solicitud_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.observacion_solicitud_cotizacion (
    id integer DEFAULT nextval('agora.observacion_solicitud_cotizacion_id_seq'::regclass) NOT NULL,
    observacion character varying(10000) NOT NULL,
    fecha_observacion timestamp without time zone NOT NULL,
    solicitud_cotizacion integer,
    visto boolean NOT NULL
);


ALTER TABLE agora.observacion_solicitud_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5493 (class 0 OID 0)
-- Dependencies: 279
-- Name: TABLE observacion_solicitud_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.observacion_solicitud_cotizacion IS 'Tabla que almacena las observaciones que un proveedor registra a la cotizacion';


--
-- TOC entry 5494 (class 0 OID 0)
-- Dependencies: 279
-- Name: COLUMN observacion_solicitud_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.observacion_solicitud_cotizacion.id IS 'Identificador primario de la tabla';


--
-- TOC entry 5495 (class 0 OID 0)
-- Dependencies: 279
-- Name: COLUMN observacion_solicitud_cotizacion.observacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.observacion_solicitud_cotizacion.observacion IS 'Observacion que el proveedor realiza';


--
-- TOC entry 5496 (class 0 OID 0)
-- Dependencies: 279
-- Name: COLUMN observacion_solicitud_cotizacion.fecha_observacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.observacion_solicitud_cotizacion.fecha_observacion IS 'fecha de registro de la observacion';


--
-- TOC entry 5497 (class 0 OID 0)
-- Dependencies: 279
-- Name: COLUMN observacion_solicitud_cotizacion.solicitud_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.observacion_solicitud_cotizacion.solicitud_cotizacion IS 'Referencia foranea a la tabla solicitud de cotización';


--
-- TOC entry 5498 (class 0 OID 0)
-- Dependencies: 279
-- Name: COLUMN observacion_solicitud_cotizacion.visto; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.observacion_solicitud_cotizacion.visto IS 'Campo para controlar estado de visto de la observación por parte del solicitante';


--
-- TOC entry 280 (class 1259 OID 2362517)
-- Name: param_ordenador_gasto_id_ordenador_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.param_ordenador_gasto_id_ordenador_seq OWNER TO agora_admin;

--
-- TOC entry 281 (class 1259 OID 2362518)
-- Name: param_unidades_id_unidad_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.param_unidades_id_unidad_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.param_unidades_id_unidad_seq OWNER TO agora_admin;

--
-- TOC entry 282 (class 1259 OID 2362519)
-- Name: parametro_estandar; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.parametro_estandar (
    id_parametro numeric(10,0) NOT NULL,
    clase_parametro character varying(30),
    valor_parametro character varying(80) NOT NULL,
    descripcion_parametro character varying(50),
    abreviatura character varying(10)
);


ALTER TABLE agora.parametro_estandar OWNER TO agora_admin;

--
-- TOC entry 283 (class 1259 OID 2362522)
-- Name: parametro_nomenclatura_dian; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.parametro_nomenclatura_dian (
    id_nomenclatura numeric(10,0) NOT NULL,
    nomenclatura character varying(150),
    abreviatura character varying(150),
    descripcion character varying(150),
    estado character varying(20),
    tipo integer,
    CONSTRAINT ckc_estado_nom CHECK (((estado)::text = ANY (ARRAY[('ACTIVO'::character varying)::text, ('INACTIVO'::character varying)::text])))
);


ALTER TABLE agora.parametro_nomenclatura_dian OWNER TO agora_admin;

--
-- TOC entry 5503 (class 0 OID 0)
-- Dependencies: 283
-- Name: TABLE parametro_nomenclatura_dian; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.parametro_nomenclatura_dian IS 'Lista de Parametros de todas las Nomenclaturas disponibles en la DIAN para permitir el armado de las Direcciones con Formato de la DIAN';


--
-- TOC entry 284 (class 1259 OID 2362526)
-- Name: parametro_tipo_conformacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.parametro_tipo_conformacion (
    id_conformacion numeric(6,0) NOT NULL,
    nombre character varying(150),
    descripcion character varying(100),
    estado character varying(10)
);


ALTER TABLE agora.parametro_tipo_conformacion OWNER TO agora_admin;

--
-- TOC entry 5505 (class 0 OID 0)
-- Dependencies: 284
-- Name: TABLE parametro_tipo_conformacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.parametro_tipo_conformacion IS 'Lista de Parametros de los Posibles Tipos de Conformación de una Persona Juridica';


--
-- TOC entry 285 (class 1259 OID 2362529)
-- Name: prov_proveedor_telefono; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_proveedor_telefono
    START WITH 7
    INCREMENT BY 1
    MINVALUE 0
    MAXVALUE 99999999999999999
    CACHE 1;


ALTER TABLE agora.prov_proveedor_telefono OWNER TO agora_admin;

--
-- TOC entry 286 (class 1259 OID 2362530)
-- Name: prov_respuesta_cotizacion_id_respuesta_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_respuesta_cotizacion_id_respuesta_seq OWNER TO agora_admin;

--
-- TOC entry 287 (class 1259 OID 2362531)
-- Name: prov_respuesta_ordenador_id_respuesta_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_respuesta_ordenador_id_respuesta_seq OWNER TO agora_admin;

--
-- TOC entry 288 (class 1259 OID 2362532)
-- Name: prov_solicitud_cotizacion_id_soliciutd_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq
    START WITH 1
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.prov_solicitud_cotizacion_id_soliciutd_seq OWNER TO agora_admin;

--
-- TOC entry 289 (class 1259 OID 2362533)
-- Name: proveedor_actividad_ciiu; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.proveedor_actividad_ciiu (
    id_subclase character varying(4) NOT NULL,
    informacion_proveedor_id numeric(10,0) DEFAULT 2 NOT NULL
);


ALTER TABLE agora.proveedor_actividad_ciiu OWNER TO agora_admin;

--
-- TOC entry 5511 (class 0 OID 0)
-- Dependencies: 289
-- Name: COLUMN proveedor_actividad_ciiu.informacion_proveedor_id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.proveedor_actividad_ciiu.informacion_proveedor_id IS 'Es el identificador del Proveedor al que hacen relación las Actividades Economicas';


--
-- TOC entry 290 (class 1259 OID 2362537)
-- Name: proveedor_representante_legal; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.proveedor_representante_legal (
    id_proveedor numeric(10,0) NOT NULL,
    id_representante character varying(25) NOT NULL
);


ALTER TABLE agora.proveedor_representante_legal OWNER TO agora_admin;

--
-- TOC entry 291 (class 1259 OID 2362540)
-- Name: proveedor_telefono; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.proveedor_telefono (
    id_proveedor numeric(10,0) NOT NULL,
    id_telefono numeric(10,0) NOT NULL
);


ALTER TABLE agora.proveedor_telefono OWNER TO agora_admin;

--
-- TOC entry 292 (class 1259 OID 2362543)
-- Name: relacion_estado_solicitud_modificacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.relacion_estado_solicitud_modificacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 293 (class 1259 OID 2362544)
-- Name: relacion_estado_solicitud_modificacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.relacion_estado_solicitud_modificacion (
    id integer DEFAULT nextval('agora.relacion_estado_solicitud_modificacion_id_seq'::regclass) NOT NULL,
    responsable character varying(25) NOT NULL,
    fecha_estado timestamp without time zone NOT NULL,
    justificacion character varying NOT NULL,
    estado_solicitud integer NOT NULL,
    solicitud_modificacion_cotizacion integer
);


ALTER TABLE agora.relacion_estado_solicitud_modificacion OWNER TO agora_admin;

--
-- TOC entry 5516 (class 0 OID 0)
-- Dependencies: 293
-- Name: TABLE relacion_estado_solicitud_modificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.relacion_estado_solicitud_modificacion IS 'Relaciona la informacion de las solicitudes de modificacion con los estados';


--
-- TOC entry 5517 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN relacion_estado_solicitud_modificacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_estado_solicitud_modificacion.id IS 'Identificador primario de la tabla';


--
-- TOC entry 5518 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN relacion_estado_solicitud_modificacion.responsable; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_estado_solicitud_modificacion.responsable IS 'Responsable de realizar las solicitud y la modificación, normalmente es el jefe de la depedencia sin embargo en algunas ocaciones puede ser otro rol.';


--
-- TOC entry 5519 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN relacion_estado_solicitud_modificacion.fecha_estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_estado_solicitud_modificacion.fecha_estado IS 'Fecha en la cual se realiza un cambio de estado';


--
-- TOC entry 5520 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN relacion_estado_solicitud_modificacion.justificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_estado_solicitud_modificacion.justificacion IS 'Corresponde a la justificacion de la solicitud de cotizacion ';


--
-- TOC entry 5521 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN relacion_estado_solicitud_modificacion.estado_solicitud; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_estado_solicitud_modificacion.estado_solicitud IS 'Estado de la solicitud de modificacion de la cotizacion';


--
-- TOC entry 5522 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN relacion_estado_solicitud_modificacion.solicitud_modificacion_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_estado_solicitud_modificacion.solicitud_modificacion_cotizacion IS 'Referencia foranea a la tabla solicitud_modificacion_cotizacion';


--
-- TOC entry 294 (class 1259 OID 2362550)
-- Name: relacion_item_solicitud_modificacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.relacion_item_solicitud_modificacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 295 (class 1259 OID 2362551)
-- Name: relacion_item_solicitud_modificacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.relacion_item_solicitud_modificacion (
    id integer DEFAULT nextval('agora.relacion_item_solicitud_modificacion_id_seq'::regclass) NOT NULL,
    solicitud_modificacion_cotizacion integer,
    item_cotizacion_padre integer,
    justificacion character varying(2000) NOT NULL
);


ALTER TABLE agora.relacion_item_solicitud_modificacion OWNER TO agora_admin;

--
-- TOC entry 5525 (class 0 OID 0)
-- Dependencies: 295
-- Name: TABLE relacion_item_solicitud_modificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.relacion_item_solicitud_modificacion IS 'Relaciona la informacion entre la solicitud de modificacion y los items a modificar';


--
-- TOC entry 5526 (class 0 OID 0)
-- Dependencies: 295
-- Name: COLUMN relacion_item_solicitud_modificacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_item_solicitud_modificacion.id IS 'Identificador primario de la tabla';


--
-- TOC entry 5527 (class 0 OID 0)
-- Dependencies: 295
-- Name: COLUMN relacion_item_solicitud_modificacion.solicitud_modificacion_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_item_solicitud_modificacion.solicitud_modificacion_cotizacion IS 'Refencia foranea a la tabla solicitud_modificacion_cotizacion';


--
-- TOC entry 5528 (class 0 OID 0)
-- Dependencies: 295
-- Name: COLUMN relacion_item_solicitud_modificacion.item_cotizacion_padre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_item_solicitud_modificacion.item_cotizacion_padre IS 'Referencia foranea a la tabla item_cotizacion_padre';


--
-- TOC entry 5529 (class 0 OID 0)
-- Dependencies: 295
-- Name: COLUMN relacion_item_solicitud_modificacion.justificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.relacion_item_solicitud_modificacion.justificacion IS 'Jutificiacion de modificacion del item.';


--
-- TOC entry 296 (class 1259 OID 2362557)
-- Name: respuesta_cotizacion_proveedor; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.respuesta_cotizacion_proveedor (
    id integer DEFAULT nextval('agora.prov_respuesta_cotizacion_id_respuesta_seq'::regclass) NOT NULL,
    solicitud_cotizacion integer,
    descripcion character varying(500),
    informacion_entrega character varying(500),
    descuentos character varying,
    observaciones character varying,
    fecha_vencimiento date NOT NULL,
    soporte_cotizacion character varying(150) NOT NULL,
    fecha_registro date NOT NULL,
    estado boolean DEFAULT true NOT NULL
);


ALTER TABLE agora.respuesta_cotizacion_proveedor OWNER TO agora_admin;

--
-- TOC entry 5531 (class 0 OID 0)
-- Dependencies: 296
-- Name: COLUMN respuesta_cotizacion_proveedor.informacion_entrega; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.respuesta_cotizacion_proveedor.informacion_entrega IS 'informacion de entrega de los productos y de la ejecucion de los servicios';


--
-- TOC entry 5532 (class 0 OID 0)
-- Dependencies: 296
-- Name: COLUMN respuesta_cotizacion_proveedor.observaciones; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.respuesta_cotizacion_proveedor.observaciones IS 'observaciones del cotizante';


--
-- TOC entry 297 (class 1259 OID 2362564)
-- Name: respuesta_cotizacion_solicitante; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.respuesta_cotizacion_solicitante (
    id integer DEFAULT nextval('agora.prov_respuesta_ordenador_id_respuesta_seq'::regclass) NOT NULL,
    solicitud_cotizacion integer NOT NULL,
    respuesta character varying NOT NULL,
    resultado integer NOT NULL
);


ALTER TABLE agora.respuesta_cotizacion_solicitante OWNER TO agora_admin;

--
-- TOC entry 5534 (class 0 OID 0)
-- Dependencies: 297
-- Name: COLUMN respuesta_cotizacion_solicitante.solicitud_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.respuesta_cotizacion_solicitante.solicitud_cotizacion IS 'Número de la Solicitud Indvidual x Proveedor';


--
-- TOC entry 5535 (class 0 OID 0)
-- Dependencies: 297
-- Name: COLUMN respuesta_cotizacion_solicitante.respuesta; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.respuesta_cotizacion_solicitante.respuesta IS 'Respuesta al proveedor';


--
-- TOC entry 5536 (class 0 OID 0)
-- Dependencies: 297
-- Name: COLUMN respuesta_cotizacion_solicitante.resultado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.respuesta_cotizacion_solicitante.resultado IS 'Llave foranea de parametrizacion de la decisión sobre la cotización (Aprobado, Rechazado)';


--
-- TOC entry 298 (class 1259 OID 2362570)
-- Name: resultado_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.resultado_cotizacion (
    id integer NOT NULL,
    nombre character varying(20) NOT NULL,
    estado boolean NOT NULL,
    descripcion character varying(250) NOT NULL
);


ALTER TABLE agora.resultado_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5538 (class 0 OID 0)
-- Dependencies: 298
-- Name: TABLE resultado_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.resultado_cotizacion IS 'tabla que parametriza la decison sobre una solicitud de cotizacion individual por proveedor (Aprobado, Rechazado)';


--
-- TOC entry 5539 (class 0 OID 0)
-- Dependencies: 298
-- Name: COLUMN resultado_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.resultado_cotizacion.id IS 'identificador unico de la tabla';


--
-- TOC entry 5540 (class 0 OID 0)
-- Dependencies: 298
-- Name: COLUMN resultado_cotizacion.nombre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.resultado_cotizacion.nombre IS 'nombre del estadon del resultado de la cotizacion (aprobado, rechazado)';


--
-- TOC entry 5541 (class 0 OID 0)
-- Dependencies: 298
-- Name: COLUMN resultado_cotizacion.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.resultado_cotizacion.estado IS 'indica si el estado del registro es activo o inactivo';


--
-- TOC entry 5542 (class 0 OID 0)
-- Dependencies: 298
-- Name: COLUMN resultado_cotizacion.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.resultado_cotizacion.descripcion IS 'descripcion adicional del parametro';


--
-- TOC entry 299 (class 1259 OID 2362573)
-- Name: solicitud_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.solicitud_cotizacion (
    id integer DEFAULT nextval('agora.prov_solicitud_cotizacion_id_soliciutd_seq'::regclass) NOT NULL,
    objeto_cotizacion integer NOT NULL,
    proveedor numeric(10,0) NOT NULL,
    informado boolean DEFAULT false NOT NULL
);


ALTER TABLE agora.solicitud_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5544 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN solicitud_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.solicitud_cotizacion.id IS 'Consecutivo ID solicitud de cotizacion';


--
-- TOC entry 5545 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN solicitud_cotizacion.objeto_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.solicitud_cotizacion.objeto_cotizacion IS 'ID del objeto a contratar';


--
-- TOC entry 5546 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN solicitud_cotizacion.proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.solicitud_cotizacion.proveedor IS 'ID del proveedor al que se le solicita la cotizacion';


--
-- TOC entry 5547 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN solicitud_cotizacion.informado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.solicitud_cotizacion.informado IS 'Campo para controlar envio de correos masivos Cotización en Ambiente AWS';


--
-- TOC entry 300 (class 1259 OID 2362578)
-- Name: solicitud_modificacion_cotizacion_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.solicitud_modificacion_cotizacion_id_seq OWNER TO agora_admin;

--
-- TOC entry 301 (class 1259 OID 2362579)
-- Name: solicitud_modificacion_cotizacion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.solicitud_modificacion_cotizacion (
    id integer DEFAULT nextval('agora.solicitud_modificacion_cotizacion_id_seq'::regclass) NOT NULL,
    objeto_cotizacion integer
);


ALTER TABLE agora.solicitud_modificacion_cotizacion OWNER TO agora_admin;

--
-- TOC entry 5550 (class 0 OID 0)
-- Dependencies: 301
-- Name: COLUMN solicitud_modificacion_cotizacion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.solicitud_modificacion_cotizacion.id IS 'identificador primario de la tabla';


--
-- TOC entry 5551 (class 0 OID 0)
-- Dependencies: 301
-- Name: COLUMN solicitud_modificacion_cotizacion.objeto_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.solicitud_modificacion_cotizacion.objeto_cotizacion IS 'Referencia foranea a la tabla objeto cotizacion';


--
-- TOC entry 302 (class 1259 OID 2362583)
-- Name: telefono; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.telefono (
    id_telefono numeric(10,0) DEFAULT nextval('agora.prov_proveedor_telefono'::regclass) NOT NULL,
    numero_tel numeric(10,0) NOT NULL,
    extension numeric(8,0),
    tipo numeric(10,0) NOT NULL
);


ALTER TABLE agora.telefono OWNER TO agora_admin;

--
-- TOC entry 303 (class 1259 OID 2362587)
-- Name: tipo_condicion; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.tipo_condicion (
    id integer NOT NULL,
    nombre character varying(20) NOT NULL,
    estado boolean NOT NULL,
    descripcion character varying(250)
);


ALTER TABLE agora.tipo_condicion OWNER TO agora_admin;

--
-- TOC entry 5554 (class 0 OID 0)
-- Dependencies: 303
-- Name: TABLE tipo_condicion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.tipo_condicion IS 'almacena los tipos de condiciones de las formas de pago (TIEMPO O PORCENTAJE)';


--
-- TOC entry 5555 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN tipo_condicion.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_condicion.id IS 'identificador unico de la tabla';


--
-- TOC entry 5556 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN tipo_condicion.nombre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_condicion.nombre IS 'nombre de la condicion de forma de pago de la cotizacion';


--
-- TOC entry 5557 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN tipo_condicion.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_condicion.estado IS 'estado del registro';


--
-- TOC entry 5558 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN tipo_condicion.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_condicion.descripcion IS 'descripcion adicional del parametro';


--
-- TOC entry 304 (class 1259 OID 2362590)
-- Name: tipo_entidad; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.tipo_entidad (
    id integer NOT NULL,
    nombre_tipo character varying(50) NOT NULL,
    descripcion character varying(150),
    abreviatura character varying(4),
    categoria character varying(20),
    estado integer NOT NULL
);


ALTER TABLE agora.tipo_entidad OWNER TO agora_admin;

--
-- TOC entry 5560 (class 0 OID 0)
-- Dependencies: 304
-- Name: TABLE tipo_entidad; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.tipo_entidad IS 'Tabla para almacenar parametrización tipo de entidad Persona Juridica (Banco, Aseguradora, EPS.. etc)';


--
-- TOC entry 5561 (class 0 OID 0)
-- Dependencies: 304
-- Name: COLUMN tipo_entidad.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_entidad.id IS 'Identificador único del parametro';


--
-- TOC entry 5562 (class 0 OID 0)
-- Dependencies: 304
-- Name: COLUMN tipo_entidad.nombre_tipo; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_entidad.nombre_tipo IS 'Nombre de identificación del tipo del parámetro';


--
-- TOC entry 5563 (class 0 OID 0)
-- Dependencies: 304
-- Name: COLUMN tipo_entidad.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_entidad.descripcion IS 'Descripción sí aplica del tipo de entidad';


--
-- TOC entry 5564 (class 0 OID 0)
-- Dependencies: 304
-- Name: COLUMN tipo_entidad.abreviatura; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_entidad.abreviatura IS 'Abreviatura sí aplica del tipo de entidad';


--
-- TOC entry 5565 (class 0 OID 0)
-- Dependencies: 304
-- Name: COLUMN tipo_entidad.categoria; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_entidad.categoria IS 'Categoría sí aplica del tipo de entidad para agrupaciones';


--
-- TOC entry 5566 (class 0 OID 0)
-- Dependencies: 304
-- Name: COLUMN tipo_entidad.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.tipo_entidad.estado IS 'Estado del parámetro tipo de entidad asociado';


--
-- TOC entry 305 (class 1259 OID 2362593)
-- Name: tipo_entidad_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.tipo_entidad_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.tipo_entidad_id_seq OWNER TO agora_admin;

--
-- TOC entry 5568 (class 0 OID 0)
-- Dependencies: 305
-- Name: tipo_entidad_id_seq; Type: SEQUENCE OWNED BY; Schema: agora; Owner: agora_admin
--

ALTER SEQUENCE agora.tipo_entidad_id_seq OWNED BY agora.tipo_entidad.id;


--
-- TOC entry 306 (class 1259 OID 2362594)
-- Name: unidad; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.unidad (
    id integer DEFAULT nextval('agora.param_unidades_id_unidad_seq'::regclass) NOT NULL,
    unidad character varying(250) NOT NULL,
    tipo character varying(250) NOT NULL,
    descripcion character varying(250),
    estado boolean NOT NULL
);


ALTER TABLE agora.unidad OWNER TO agora_admin;

--
-- TOC entry 5570 (class 0 OID 0)
-- Dependencies: 306
-- Name: COLUMN unidad.descripcion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.unidad.descripcion IS 'descripcion del parametro';


--
-- TOC entry 5571 (class 0 OID 0)
-- Dependencies: 306
-- Name: COLUMN unidad.estado; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.unidad.estado IS 'estado dle registro';


--
-- TOC entry 307 (class 1259 OID 2362600)
-- Name: validacion_ordenador_id_seq; Type: SEQUENCE; Schema: agora; Owner: agora_admin
--

CREATE SEQUENCE agora.validacion_ordenador_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE agora.validacion_ordenador_id_seq OWNER TO agora_admin;

--
-- TOC entry 308 (class 1259 OID 2362601)
-- Name: validacion_ordenador; Type: TABLE; Schema: agora; Owner: agora_admin
--

CREATE TABLE agora.validacion_ordenador (
    id integer DEFAULT nextval('agora.validacion_ordenador_id_seq'::regclass) NOT NULL,
    objeto_cotizacion integer,
    observaciones character varying(5000)
);


ALTER TABLE agora.validacion_ordenador OWNER TO agora_admin;

--
-- TOC entry 5574 (class 0 OID 0)
-- Dependencies: 308
-- Name: TABLE validacion_ordenador; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON TABLE agora.validacion_ordenador IS 'almacena la informacion relacionada con la validacion que el ordenador realiza sobre la cotizacion y la seleccion';


--
-- TOC entry 5575 (class 0 OID 0)
-- Dependencies: 308
-- Name: COLUMN validacion_ordenador.id; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.validacion_ordenador.id IS 'identificador unico de la tabla';


--
-- TOC entry 5576 (class 0 OID 0)
-- Dependencies: 308
-- Name: COLUMN validacion_ordenador.objeto_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.validacion_ordenador.objeto_cotizacion IS 'referencia foranea a la tabla objeto_cotizacion';


--
-- TOC entry 5577 (class 0 OID 0)
-- Dependencies: 308
-- Name: COLUMN validacion_ordenador.observaciones; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON COLUMN agora.validacion_ordenador.observaciones IS 'observaciones sobre la cotizacion';


--
-- TOC entry 4881 (class 2604 OID 2363363)
-- Name: estado_solicitud_modificacion id; Type: DEFAULT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.estado_solicitud_modificacion ALTER COLUMN id SET DEFAULT nextval('agora.estado_solicitud_modificacion_id_seq'::regclass);


--
-- TOC entry 4888 (class 2604 OID 2363364)
-- Name: informacion_interventor id_interventor; Type: DEFAULT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_interventor ALTER COLUMN id_interventor SET DEFAULT nextval('agora.informacion_interventor_id_seq'::regclass);


--
-- TOC entry 4889 (class 2604 OID 2363365)
-- Name: informacion_persona_juridica_tipo_entidad id; Type: DEFAULT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica_tipo_entidad ALTER COLUMN id SET DEFAULT nextval('agora.informacion_persona_juridica_tipo_entidad_id_seq'::regclass);


--
-- TOC entry 4923 (class 2604 OID 2363367)
-- Name: objeto_cotizacion_especificacion_tecnica id; Type: DEFAULT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_especificacion_tecnica ALTER COLUMN id SET DEFAULT nextval('agora.objeto_cotizacion_especificacion_tecnica_id_seq'::regclass);


--
-- TOC entry 4936 (class 2604 OID 2363368)
-- Name: tipo_entidad id; Type: DEFAULT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.tipo_entidad ALTER COLUMN id SET DEFAULT nextval('agora.tipo_entidad_id_seq'::regclass);


--
-- TOC entry 4954 (class 2606 OID 2392676)
-- Name: codigo_validacion id_codigo_validacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.codigo_validacion
    ADD CONSTRAINT id_codigo_validacion PRIMARY KEY (id_codigo_validacion);


--
-- TOC entry 4958 (class 2606 OID 2404364)
-- Name: contrato_evaluacion id_cotrato; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.contrato_evaluacion
    ADD CONSTRAINT id_cotrato PRIMARY KEY (id_contrato);


--
-- TOC entry 4967 (class 2606 OID 2404367)
-- Name: evaluacion id_evaluacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.evaluacion
    ADD CONSTRAINT id_evaluacion PRIMARY KEY (id_evaluacion);


--
-- TOC entry 5007 (class 2606 OID 2404552)
-- Name: inhabilidad id_inhabilidad; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.inhabilidad
    ADD CONSTRAINT id_inhabilidad PRIMARY KEY (id_inhabilidad);


--
-- TOC entry 4960 (class 2606 OID 2404307)
-- Name: contrato_proveedor id_relacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.contrato_proveedor
    ADD CONSTRAINT id_relacion PRIMARY KEY (id_relacion);


--
-- TOC entry 5004 (class 2606 OID 2404475)
-- Name: informacion_supervisor id_supervisor; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_supervisor
    ADD CONSTRAINT id_supervisor PRIMARY KEY (id_supervisor);


--
-- TOC entry 4964 (class 2606 OID 2402450)
-- Name: estado_solicitud_modificacion pk_estado_solicitud_modificacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.estado_solicitud_modificacion
    ADD CONSTRAINT pk_estado_solicitud_modificacion PRIMARY KEY (id);


--
-- TOC entry 5579 (class 0 OID 0)
-- Dependencies: 4964
-- Name: CONSTRAINT pk_estado_solicitud_modificacion ON estado_solicitud_modificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_estado_solicitud_modificacion ON agora.estado_solicitud_modificacion IS 'restriccion primaria de la tabla ';


--
-- TOC entry 4969 (class 2606 OID 2392431)
-- Name: forma_pago pk_forma_pago; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.forma_pago
    ADD CONSTRAINT pk_forma_pago PRIMARY KEY (id);


--
-- TOC entry 5580 (class 0 OID 0)
-- Dependencies: 4969
-- Name: CONSTRAINT pk_forma_pago ON forma_pago; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_forma_pago ON agora.forma_pago IS 'llave primaria de la tabla forma de pago';


--
-- TOC entry 4971 (class 2606 OID 2402766)
-- Name: forma_seleccion pk_forma_seleccion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.forma_seleccion
    ADD CONSTRAINT pk_forma_seleccion PRIMARY KEY (id);


--
-- TOC entry 5581 (class 0 OID 0)
-- Dependencies: 4971
-- Name: CONSTRAINT pk_forma_seleccion ON forma_seleccion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_forma_seleccion ON agora.forma_seleccion IS 'llave primaria de la tabla forma seleccion';


--
-- TOC entry 5031 (class 2606 OID 2399799)
-- Name: parametro_estandar pk_idParametro; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.parametro_estandar
    ADD CONSTRAINT "pk_idParametro" PRIMARY KEY (id_parametro);


--
-- TOC entry 5065 (class 2606 OID 2388562)
-- Name: telefono pk_idTelefono; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.telefono
    ADD CONSTRAINT "pk_idTelefono" PRIMARY KEY (id_telefono);


--
-- TOC entry 4979 (class 2606 OID 2393422)
-- Name: informacion_persona_juridica_tipo_entidad pk_id_informacion_persona_juridica_tipo_entidad; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica_tipo_entidad
    ADD CONSTRAINT pk_id_informacion_persona_juridica_tipo_entidad PRIMARY KEY (id);


--
-- TOC entry 5021 (class 2606 OID 2368571)
-- Name: objeto_cotizacion pk_id_objeto; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT pk_id_objeto PRIMARY KEY (id);


--
-- TOC entry 5051 (class 2606 OID 2388475)
-- Name: respuesta_cotizacion_proveedor pk_id_respuesta; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.respuesta_cotizacion_proveedor
    ADD CONSTRAINT pk_id_respuesta PRIMARY KEY (id);


--
-- TOC entry 5055 (class 2606 OID 2493585)
-- Name: respuesta_cotizacion_solicitante pk_id_respuesta_ordenador; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.respuesta_cotizacion_solicitante
    ADD CONSTRAINT pk_id_respuesta_ordenador PRIMARY KEY (id);


--
-- TOC entry 5059 (class 2606 OID 2386060)
-- Name: solicitud_cotizacion pk_id_solicitud; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.solicitud_cotizacion
    ADD CONSTRAINT pk_id_solicitud PRIMARY KEY (id);


--
-- TOC entry 5069 (class 2606 OID 2402232)
-- Name: tipo_entidad pk_id_tipo_entidad; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.tipo_entidad
    ADD CONSTRAINT pk_id_tipo_entidad PRIMARY KEY (id);


--
-- TOC entry 4973 (class 2606 OID 2404380)
-- Name: informacion_interventor pk_informacion_interventor; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_interventor
    ADD CONSTRAINT pk_informacion_interventor PRIMARY KEY (id_interventor);


--
-- TOC entry 5009 (class 2606 OID 2386794)
-- Name: item_cotizacion pk_item_cotizacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion
    ADD CONSTRAINT pk_item_cotizacion PRIMARY KEY (id);


--
-- TOC entry 5582 (class 0 OID 0)
-- Dependencies: 5009
-- Name: CONSTRAINT pk_item_cotizacion ON item_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_item_cotizacion ON agora.item_cotizacion IS 'llave primera de la tabla producto solicitud';


--
-- TOC entry 5011 (class 2606 OID 2387496)
-- Name: item_cotizacion_padre pk_item_cotizacion_padre; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion_padre
    ADD CONSTRAINT pk_item_cotizacion_padre PRIMARY KEY (id);


--
-- TOC entry 5583 (class 0 OID 0)
-- Dependencies: 5011
-- Name: CONSTRAINT pk_item_cotizacion_padre ON item_cotizacion_padre; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_item_cotizacion_padre ON agora.item_cotizacion_padre IS 'llave primaria de la tabla item_cotizacion_padre';


--
-- TOC entry 5013 (class 2606 OID 2391010)
-- Name: modificacion_item pk_modificacion_item; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_item
    ADD CONSTRAINT pk_modificacion_item PRIMARY KEY (id);


--
-- TOC entry 5584 (class 0 OID 0)
-- Dependencies: 5013
-- Name: CONSTRAINT pk_modificacion_item ON modificacion_item; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_modificacion_item ON agora.modificacion_item IS 'llave primaria de la tabla modificación item';


--
-- TOC entry 5016 (class 2606 OID 2392542)
-- Name: modificacion_item_cotizacion pk_modificacion_item_cotizacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_item_cotizacion
    ADD CONSTRAINT pk_modificacion_item_cotizacion PRIMARY KEY (id);


--
-- TOC entry 5585 (class 0 OID 0)
-- Dependencies: 5016
-- Name: CONSTRAINT pk_modificacion_item_cotizacion ON modificacion_item_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_modificacion_item_cotizacion ON agora.modificacion_item_cotizacion IS 'llave primaria de la tabla modificacion item cotizacion';


--
-- TOC entry 5019 (class 2606 OID 2398598)
-- Name: modificacion_respuesta_cotizacion_proveedor pk_modificacion_respuesta_cotizacion_proveedor; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_respuesta_cotizacion_proveedor
    ADD CONSTRAINT pk_modificacion_respuesta_cotizacion_proveedor PRIMARY KEY (id);


--
-- TOC entry 5586 (class 0 OID 0)
-- Dependencies: 5019
-- Name: CONSTRAINT pk_modificacion_respuesta_cotizacion_proveedor ON modificacion_respuesta_cotizacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_modificacion_respuesta_cotizacion_proveedor ON agora.modificacion_respuesta_cotizacion_proveedor IS 'llave primaria de la tabla modificacion item cotizacion';


--
-- TOC entry 5023 (class 2606 OID 2391539)
-- Name: objeto_cotizacion_actividad_ciiu pk_objeto_cotizacion_actividad_ciiu; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_actividad_ciiu
    ADD CONSTRAINT pk_objeto_cotizacion_actividad_ciiu PRIMARY KEY (id);


--
-- TOC entry 5587 (class 0 OID 0)
-- Dependencies: 5023
-- Name: CONSTRAINT pk_objeto_cotizacion_actividad_ciiu ON objeto_cotizacion_actividad_ciiu; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_objeto_cotizacion_actividad_ciiu ON agora.objeto_cotizacion_actividad_ciiu IS 'restriccion de llave primaria para la tabla';


--
-- TOC entry 5025 (class 2606 OID 2392133)
-- Name: objeto_cotizacion_especificacion_tecnica pk_objeto_cotizacion_especificacion_tecnica; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_especificacion_tecnica
    ADD CONSTRAINT pk_objeto_cotizacion_especificacion_tecnica PRIMARY KEY (id);


--
-- TOC entry 5027 (class 2606 OID 2396407)
-- Name: objeto_cotizacion_nucleo_basico pk_objeto_cotizacion_nucleo_basico; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_nucleo_basico
    ADD CONSTRAINT pk_objeto_cotizacion_nucleo_basico PRIMARY KEY (id);


--
-- TOC entry 5588 (class 0 OID 0)
-- Dependencies: 5027
-- Name: CONSTRAINT pk_objeto_cotizacion_nucleo_basico ON objeto_cotizacion_nucleo_basico; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_objeto_cotizacion_nucleo_basico ON agora.objeto_cotizacion_nucleo_basico IS 'restriccion de llave primaria ';


--
-- TOC entry 5029 (class 2606 OID 2388940)
-- Name: observacion_solicitud_cotizacion pk_observacion_solicitud_cotizacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.observacion_solicitud_cotizacion
    ADD CONSTRAINT pk_observacion_solicitud_cotizacion PRIMARY KEY (id);


--
-- TOC entry 5589 (class 0 OID 0)
-- Dependencies: 5029
-- Name: CONSTRAINT pk_observacion_solicitud_cotizacion ON observacion_solicitud_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_observacion_solicitud_cotizacion ON agora.observacion_solicitud_cotizacion IS 'Indentificador primario de la tala observacion_solicitud_cotizacion';


--
-- TOC entry 5038 (class 2606 OID 2390790)
-- Name: proveedor_actividad_ciiu pk_proveedor_actividad_ciiu; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_actividad_ciiu
    ADD CONSTRAINT pk_proveedor_actividad_ciiu PRIMARY KEY (informacion_proveedor_id, id_subclase);


--
-- TOC entry 5590 (class 0 OID 0)
-- Dependencies: 5038
-- Name: CONSTRAINT pk_proveedor_actividad_ciiu ON proveedor_actividad_ciiu; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_proveedor_actividad_ciiu ON agora.proveedor_actividad_ciiu IS 'Es la llave compuesta pk de (id) proveedor y (id) de actividad economica';


--
-- TOC entry 5063 (class 2606 OID 2400821)
-- Name: solicitud_modificacion_cotizacion pk_relacion_estado_solicitud_modificacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.solicitud_modificacion_cotizacion
    ADD CONSTRAINT pk_relacion_estado_solicitud_modificacion PRIMARY KEY (id);


--
-- TOC entry 5591 (class 0 OID 0)
-- Dependencies: 5063
-- Name: CONSTRAINT pk_relacion_estado_solicitud_modificacion ON solicitud_modificacion_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_relacion_estado_solicitud_modificacion ON agora.solicitud_modificacion_cotizacion IS 'Restriccion primaria de la tabla';


--
-- TOC entry 5049 (class 2606 OID 2396409)
-- Name: relacion_item_solicitud_modificacion pk_relacion_item_solicitud_modificacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.relacion_item_solicitud_modificacion
    ADD CONSTRAINT pk_relacion_item_solicitud_modificacion PRIMARY KEY (id);


--
-- TOC entry 5057 (class 2606 OID 2402323)
-- Name: resultado_cotizacion pk_resultado_cotizacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.resultado_cotizacion
    ADD CONSTRAINT pk_resultado_cotizacion PRIMARY KEY (id);


--
-- TOC entry 5592 (class 0 OID 0)
-- Dependencies: 5057
-- Name: CONSTRAINT pk_resultado_cotizacion ON resultado_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_resultado_cotizacion ON agora.resultado_cotizacion IS 'llave primaria de la tabla tipo necesidad';


--
-- TOC entry 4993 (class 2606 OID 2404428)
-- Name: informacion_sociedad_participante pk_sociedad_participante; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_participante
    ADD CONSTRAINT pk_sociedad_participante PRIMARY KEY (id_participante);


--
-- TOC entry 5593 (class 0 OID 0)
-- Dependencies: 4993
-- Name: CONSTRAINT pk_sociedad_participante ON informacion_sociedad_participante; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_sociedad_participante ON agora.informacion_sociedad_participante IS 'llave primeria de  lso registros de la tabla sociedad_contratista';


--
-- TOC entry 4999 (class 2606 OID 2404478)
-- Name: informacion_sociedad_temporal pk_sociedad_temporal; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_temporal
    ADD CONSTRAINT pk_sociedad_temporal PRIMARY KEY (id_sociedad);


--
-- TOC entry 5594 (class 0 OID 0)
-- Dependencies: 4999
-- Name: CONSTRAINT pk_sociedad_temporal ON informacion_sociedad_temporal; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_sociedad_temporal ON agora.informacion_sociedad_temporal IS 'llave primaria de la tabla';


--
-- TOC entry 5047 (class 2606 OID 2395918)
-- Name: relacion_estado_solicitud_modificacion pk_solicitud_modificacion_cotizacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.relacion_estado_solicitud_modificacion
    ADD CONSTRAINT pk_solicitud_modificacion_cotizacion PRIMARY KEY (id);


--
-- TOC entry 5595 (class 0 OID 0)
-- Dependencies: 5047
-- Name: CONSTRAINT pk_solicitud_modificacion_cotizacion ON relacion_estado_solicitud_modificacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_solicitud_modificacion_cotizacion ON agora.relacion_estado_solicitud_modificacion IS 'Restriccion de llave primaria para la tabla solicitud_modificacion_cotizacion';


--
-- TOC entry 5067 (class 2606 OID 2402358)
-- Name: tipo_condicion pk_tipo_condicion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.tipo_condicion
    ADD CONSTRAINT pk_tipo_condicion PRIMARY KEY (id);


--
-- TOC entry 5596 (class 0 OID 0)
-- Dependencies: 5067
-- Name: CONSTRAINT pk_tipo_condicion ON tipo_condicion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_tipo_condicion ON agora.tipo_condicion IS 'llave primaria de la tabla tipo necesidad';


--
-- TOC entry 4962 (class 2606 OID 2401273)
-- Name: estado_cotizacion pk_tipo_necesidad; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.estado_cotizacion
    ADD CONSTRAINT pk_tipo_necesidad PRIMARY KEY (id);


--
-- TOC entry 5597 (class 0 OID 0)
-- Dependencies: 4962
-- Name: CONSTRAINT pk_tipo_necesidad ON estado_cotizacion; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_tipo_necesidad ON agora.estado_cotizacion IS 'llave primaria de la tabla tipo necesidad';


--
-- TOC entry 5071 (class 2606 OID 2400698)
-- Name: unidad pk_unidad; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.unidad
    ADD CONSTRAINT pk_unidad PRIMARY KEY (id);


--
-- TOC entry 5073 (class 2606 OID 2392114)
-- Name: validacion_ordenador pk_validacion_ordenador; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.validacion_ordenador
    ADD CONSTRAINT pk_validacion_ordenador PRIMARY KEY (id);


--
-- TOC entry 5598 (class 0 OID 0)
-- Dependencies: 5073
-- Name: CONSTRAINT pk_validacion_ordenador ON validacion_ordenador; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT pk_validacion_ordenador ON agora.validacion_ordenador IS 'llave primaria de la tabla validacion solicitud';


--
-- TOC entry 4984 (class 2606 OID 2387383)
-- Name: informacion_persona_natural pki_idPersona; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT "pki_idPersona" PRIMARY KEY (num_documento_persona);


--
-- TOC entry 5035 (class 2606 OID 2400403)
-- Name: parametro_tipo_conformacion pki_id_conformacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.parametro_tipo_conformacion
    ADD CONSTRAINT pki_id_conformacion PRIMARY KEY (id_conformacion);


--
-- TOC entry 5033 (class 2606 OID 2399063)
-- Name: parametro_nomenclatura_dian pki_id_nomenclatura; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.parametro_nomenclatura_dian
    ADD CONSTRAINT pki_id_nomenclatura PRIMARY KEY (id_nomenclatura);


--
-- TOC entry 4977 (class 2606 OID 2390789)
-- Name: informacion_persona_juridica pki_id_num_nit; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica
    ADD CONSTRAINT pki_id_num_nit PRIMARY KEY (num_nit_empresa);


--
-- TOC entry 5041 (class 2606 OID 2391883)
-- Name: proveedor_representante_legal pki_relacionNxN; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_representante_legal
    ADD CONSTRAINT "pki_relacionNxN" PRIMARY KEY (id_proveedor, id_representante);


--
-- TOC entry 5045 (class 2606 OID 2390073)
-- Name: proveedor_telefono pki_telefono_proveedor; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_telefono
    ADD CONSTRAINT pki_telefono_proveedor PRIMARY KEY (id_proveedor, id_telefono);


--
-- TOC entry 4988 (class 2606 OID 2378482)
-- Name: informacion_proveedor prov_proveedor_info_pk; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_proveedor
    ADD CONSTRAINT prov_proveedor_info_pk PRIMARY KEY (id_proveedor);


--
-- TOC entry 5061 (class 2606 OID 2498941)
-- Name: solicitud_cotizacion unq_objeto_proveedor; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.solicitud_cotizacion
    ADD CONSTRAINT unq_objeto_proveedor UNIQUE (objeto_cotizacion, proveedor);


--
-- TOC entry 5001 (class 2606 OID 2404510)
-- Name: informacion_sociedad_temporal uq_identificacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_temporal
    ADD CONSTRAINT uq_identificacion UNIQUE (id_proveedor_sociedad);


--
-- TOC entry 4990 (class 2606 OID 2385888)
-- Name: informacion_proveedor uq_num_documento_tipopersona; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_proveedor
    ADD CONSTRAINT uq_num_documento_tipopersona UNIQUE (num_documento, tipopersona);


--
-- TOC entry 5599 (class 0 OID 0)
-- Dependencies: 4990
-- Name: CONSTRAINT uq_num_documento_tipopersona ON informacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT uq_num_documento_tipopersona ON agora.informacion_proveedor IS 'Es la restriccion de unique para la combinacion de numero documento y tipo persona';


--
-- TOC entry 4995 (class 2606 OID 2404442)
-- Name: informacion_sociedad_participante uq_sociedad_participante; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_participante
    ADD CONSTRAINT uq_sociedad_participante UNIQUE (id_proveedor_sociedad, id_participante);


--
-- TOC entry 5600 (class 0 OID 0)
-- Dependencies: 4995
-- Name: CONSTRAINT uq_sociedad_participante ON informacion_sociedad_participante; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT uq_sociedad_participante ON agora.informacion_sociedad_participante IS 'restriccion de unicidad que impide del el registro mas de una vez de una asociacion entre un participante y una sociedad.';


--
-- TOC entry 5053 (class 2606 OID 2388580)
-- Name: respuesta_cotizacion_proveedor uq_solicitud_cotizacion; Type: CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.respuesta_cotizacion_proveedor
    ADD CONSTRAINT uq_solicitud_cotizacion UNIQUE (solicitud_cotizacion);


--
-- TOC entry 5601 (class 0 OID 0)
-- Dependencies: 5053
-- Name: CONSTRAINT uq_solicitud_cotizacion ON respuesta_cotizacion_proveedor; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT uq_solicitud_cotizacion ON agora.respuesta_cotizacion_proveedor IS 'restriccioin de unicidad al campo solicitud cotizacion';


--
-- TOC entry 4965 (class 1259 OID 2404362)
-- Name: fki_idContrato; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idContrato" ON agora.evaluacion USING btree (id_contrato) WITH (fillfactor='90');


--
-- TOC entry 4955 (class 1259 OID 2404128)
-- Name: fki_idObjeto; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idObjeto" ON agora.contrato_evaluacion USING btree (numero_contrato) WITH (fillfactor='90');


--
-- TOC entry 5005 (class 1259 OID 2404547)
-- Name: fki_idProveedor; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idProveedor" ON agora.inhabilidad USING btree (id_proveedor) WITH (fillfactor='90');


--
-- TOC entry 4996 (class 1259 OID 2404439)
-- Name: fki_idRepresentante; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idRepresentante" ON agora.informacion_sociedad_temporal USING btree (representante);


--
-- TOC entry 5036 (class 1259 OID 2390586)
-- Name: fki_idSubclase; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idSubclase" ON agora.proveedor_actividad_ciiu USING btree (id_subclase) WITH (fillfactor='90');


--
-- TOC entry 4956 (class 1259 OID 2404295)
-- Name: fki_idSupervisor; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idSupervisor" ON agora.contrato_evaluacion USING btree (documento_evaluador) WITH (fillfactor='90');


--
-- TOC entry 4997 (class 1259 OID 2404445)
-- Name: fki_idSuplente; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "fki_idSuplente" ON agora.informacion_sociedad_temporal USING btree (representante_suplente);


--
-- TOC entry 4974 (class 1259 OID 2390480)
-- Name: fki_id_ciudad_origen; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_id_ciudad_origen ON agora.informacion_persona_juridica USING btree (id_ciudad_origen);


--
-- TOC entry 4980 (class 1259 OID 2387012)
-- Name: fki_id_pais_nacimiento; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_id_pais_nacimiento ON agora.informacion_persona_natural USING btree (id_pais_nacimiento);


--
-- TOC entry 4981 (class 1259 OID 2387218)
-- Name: fki_id_perfil; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_id_perfil ON agora.informacion_persona_natural USING btree (perfil);


--
-- TOC entry 5039 (class 1259 OID 2391680)
-- Name: fki_id_representante; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_id_representante ON agora.proveedor_representante_legal USING btree (id_representante);


--
-- TOC entry 5014 (class 1259 OID 2392436)
-- Name: fki_modificacion_item_cotizacion_item_cotizacion; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_modificacion_item_cotizacion_item_cotizacion ON agora.modificacion_item_cotizacion USING btree (item_cotizacion);


--
-- TOC entry 5017 (class 1259 OID 2398557)
-- Name: fki_modificacion_respuesta_cotizacion_proveedor_respuesta_cotiz; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_modificacion_respuesta_cotizacion_proveedor_respuesta_cotiz ON agora.modificacion_respuesta_cotizacion_proveedor USING btree (respuesta_cotizacion_proveedor);


--
-- TOC entry 4991 (class 1259 OID 2404397)
-- Name: fki_sociedad_participante_sociedad_temporal; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_sociedad_participante_sociedad_temporal ON agora.informacion_sociedad_participante USING btree (id_proveedor_sociedad);


--
-- TOC entry 4975 (class 1259 OID 2390585)
-- Name: fki_tipo_conformacion; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX fki_tipo_conformacion ON agora.informacion_persona_juridica USING btree (id_tipo_conformacion);


--
-- TOC entry 4985 (class 1259 OID 2369610)
-- Name: idCiudadContacto; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "idCiudadContacto" ON agora.informacion_proveedor USING btree (id_ciudad_contacto) WITH (fillfactor='90');


--
-- TOC entry 5002 (class 1259 OID 2404425)
-- Name: idDependencia; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "idDependencia" ON agora.informacion_supervisor USING btree (id_dependencia) WITH (fillfactor='90');


--
-- TOC entry 4986 (class 1259 OID 2369769)
-- Name: idParametroEstado; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "idParametroEstado" ON agora.informacion_proveedor USING btree (estado) WITH (fillfactor='90');


--
-- TOC entry 4982 (class 1259 OID 2387219)
-- Name: idParametroTipoDoc; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "idParametroTipoDoc" ON agora.informacion_persona_natural USING btree (tipo_documento) WITH (fillfactor='90');


--
-- TOC entry 5042 (class 1259 OID 2389136)
-- Name: idProveedor; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "idProveedor" ON agora.proveedor_telefono USING btree (id_proveedor) WITH (fillfactor='90');


--
-- TOC entry 5043 (class 1259 OID 2389237)
-- Name: idTelefono; Type: INDEX; Schema: agora; Owner: agora_admin
--

CREATE INDEX "idTelefono" ON agora.proveedor_telefono USING btree (id_telefono) WITH (fillfactor='90');


--
-- TOC entry 5124 (class 2606 OID 2395840)
-- Name: objeto_cotizacion_forma_pago fk_forma_pago_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_forma_pago
    ADD CONSTRAINT fk_forma_pago_id FOREIGN KEY (forma_pago_id) REFERENCES agora.forma_pago(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5077 (class 2606 OID 2402399)
-- Name: forma_pago fk_forma_pago_tipo_condicion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.forma_pago
    ADD CONSTRAINT fk_forma_pago_tipo_condicion FOREIGN KEY (tipo_condicion) REFERENCES agora.tipo_condicion(id) MATCH FULL;


--
-- TOC entry 5112 (class 2606 OID 2402958)
-- Name: objeto_cotizacion fk_forma_seleccion_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_forma_seleccion_id FOREIGN KEY (forma_seleccion_id) REFERENCES agora.forma_seleccion(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5081 (class 2606 OID 2393319)
-- Name: informacion_persona_juridica_tipo_entidad fk_informacion_persona_juridica_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica_tipo_entidad
    ADD CONSTRAINT fk_informacion_persona_juridica_id FOREIGN KEY (informacion_persona_juridica_id) REFERENCES agora.informacion_persona_juridica(num_nit_empresa) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5128 (class 2606 OID 2390482)
-- Name: proveedor_actividad_ciiu fk_informacion_proveedor_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_actividad_ciiu
    ADD CONSTRAINT fk_informacion_proveedor_id FOREIGN KEY (informacion_proveedor_id) REFERENCES agora.informacion_proveedor(id_proveedor) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5102 (class 2606 OID 2387717)
-- Name: item_cotizacion fk_item_cotizacion_padre_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion
    ADD CONSTRAINT fk_item_cotizacion_padre_id FOREIGN KEY (item_cotizacion_padre_id) REFERENCES agora.item_cotizacion_padre(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5104 (class 2606 OID 2403292)
-- Name: item_cotizacion_padre fk_item_cotizacion_padre_tipo_necesidad; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion_padre
    ADD CONSTRAINT fk_item_cotizacion_padre_tipo_necesidad FOREIGN KEY (tipo_necesidad) REFERENCES administrativa.tipo_necesidad(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5105 (class 2606 OID 2400815)
-- Name: item_cotizacion_padre fk_item_cotizacion_padre_unidad; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion_padre
    ADD CONSTRAINT fk_item_cotizacion_padre_unidad FOREIGN KEY (unidad) REFERENCES agora.unidad(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5113 (class 2606 OID 2393159)
-- Name: objeto_cotizacion fk_jefe_dependencia_destino; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_jefe_dependencia_destino FOREIGN KEY (jefe_dependencia_destino) REFERENCES core.jefe_dependencia(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5109 (class 2606 OID 2392327)
-- Name: modificacion_item_cotizacion fk_modificacion_item_cotizacion_item_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_item_cotizacion
    ADD CONSTRAINT fk_modificacion_item_cotizacion_item_cotizacion FOREIGN KEY (item_cotizacion) REFERENCES agora.item_cotizacion(id);


--
-- TOC entry 5110 (class 2606 OID 2398673)
-- Name: modificacion_item_cotizacion fk_modificacion_item_cotizacion_modificacion_respuesta_cotizaci; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_item_cotizacion
    ADD CONSTRAINT fk_modificacion_item_cotizacion_modificacion_respuesta_cotizaci FOREIGN KEY (modificacion_respuesta_cotizacion_proveedor) REFERENCES agora.modificacion_respuesta_cotizacion_proveedor(id);


--
-- TOC entry 5107 (class 2606 OID 2390997)
-- Name: modificacion_item fk_modificacion_item_item_cotizacion_padre; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_item
    ADD CONSTRAINT fk_modificacion_item_item_cotizacion_padre FOREIGN KEY (item_cotizacion_padre) REFERENCES agora.item_cotizacion_padre(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5108 (class 2606 OID 2400829)
-- Name: modificacion_item fk_modificacion_item_solicitud_modificacion_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_item
    ADD CONSTRAINT fk_modificacion_item_solicitud_modificacion_cotizacion FOREIGN KEY (solicitud_modificacion_cotizacion) REFERENCES agora.solicitud_modificacion_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5111 (class 2606 OID 2398547)
-- Name: modificacion_respuesta_cotizacion_proveedor fk_modificacion_respuesta_cotizacion_proveedor_respuesta_cotiza; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.modificacion_respuesta_cotizacion_proveedor
    ADD CONSTRAINT fk_modificacion_respuesta_cotizacion_proveedor_respuesta_cotiza FOREIGN KEY (respuesta_cotizacion_proveedor) REFERENCES agora.respuesta_cotizacion_proveedor(id);


--
-- TOC entry 5114 (class 2606 OID 2401363)
-- Name: objeto_cotizacion fk_objeto_cotizacion_estado_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_cotizacion_estado_cotizacion FOREIGN KEY (estado_cotizacion) REFERENCES agora.estado_cotizacion(id) MATCH FULL;


--
-- TOC entry 5125 (class 2606 OID 2395764)
-- Name: objeto_cotizacion_forma_pago fk_objeto_cotizacion_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_forma_pago
    ADD CONSTRAINT fk_objeto_cotizacion_id FOREIGN KEY (objeto_cotizacion_id) REFERENCES agora.objeto_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5115 (class 2606 OID 2386340)
-- Name: objeto_cotizacion fk_objeto_cotizacion_informacion_proveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_cotizacion_informacion_proveedor FOREIGN KEY (informacion_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor) MATCH FULL;


--
-- TOC entry 5106 (class 2606 OID 2387103)
-- Name: item_cotizacion_padre fk_objeto_cotizacion_item_cotizacion_padre; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion_padre
    ADD CONSTRAINT fk_objeto_cotizacion_item_cotizacion_padre FOREIGN KEY (objeto_cotizacion_id) REFERENCES agora.objeto_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5116 (class 2606 OID 2401389)
-- Name: objeto_cotizacion fk_objeto_cotizacion_medio_pago; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_cotizacion_medio_pago FOREIGN KEY (medio_pago) REFERENCES core.medio_pago(id) MATCH FULL;


--
-- TOC entry 5117 (class 2606 OID 2403282)
-- Name: objeto_cotizacion fk_objeto_cotizacion_tipo_necesidad; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_cotizacion_tipo_necesidad FOREIGN KEY (tipo_necesidad) REFERENCES administrativa.tipo_necesidad(id) MATCH FULL;


--
-- TOC entry 5118 (class 2606 OID 2402306)
-- Name: objeto_cotizacion fk_objeto_cotizacion_unidad_ejecutora; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_cotizacion_unidad_ejecutora FOREIGN KEY (unidad_ejecutora) REFERENCES kronos.unidad_ejecutora(id) MATCH FULL;


--
-- TOC entry 5119 (class 2606 OID 2393204)
-- Name: objeto_cotizacion fk_objeto_solicitud_jefe_dependencia; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_solicitud_jefe_dependencia FOREIGN KEY (jefe_dependencia) REFERENCES core.jefe_dependencia(id) MATCH FULL;


--
-- TOC entry 5120 (class 2606 OID 2400970)
-- Name: objeto_cotizacion fk_objeto_solicitud_ordenador_gasto; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_solicitud_ordenador_gasto FOREIGN KEY (ordenador_gasto) REFERENCES core.ordenador_gasto(id) MATCH FULL;


--
-- TOC entry 5121 (class 2606 OID 2386939)
-- Name: objeto_cotizacion fk_objeto_solicitud_plan_accion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion
    ADD CONSTRAINT fk_objeto_solicitud_plan_accion FOREIGN KEY (plan_accion) REFERENCES administrativa.plan_accion(id) MATCH FULL;


--
-- TOC entry 5127 (class 2606 OID 2388906)
-- Name: observacion_solicitud_cotizacion fk_observacion_solicitud_cotizacion_solicitud_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.observacion_solicitud_cotizacion
    ADD CONSTRAINT fk_observacion_solicitud_cotizacion_solicitud_cotizacion FOREIGN KEY (solicitud_cotizacion) REFERENCES agora.solicitud_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5133 (class 2606 OID 2400866)
-- Name: relacion_estado_solicitud_modificacion fk_relacion_estado_solicitud_modificacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.relacion_estado_solicitud_modificacion
    ADD CONSTRAINT fk_relacion_estado_solicitud_modificacion FOREIGN KEY (solicitud_modificacion_cotizacion) REFERENCES agora.solicitud_modificacion_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5134 (class 2606 OID 2402613)
-- Name: relacion_estado_solicitud_modificacion fk_relacion_estado_solicitud_modificacion_estado_solicitud; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.relacion_estado_solicitud_modificacion
    ADD CONSTRAINT fk_relacion_estado_solicitud_modificacion_estado_solicitud FOREIGN KEY (estado_solicitud) REFERENCES agora.estado_solicitud_modificacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5135 (class 2606 OID 2400965)
-- Name: relacion_item_solicitud_modificacion fk_relacion_item_modificacion_solicitud_modificacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.relacion_item_solicitud_modificacion
    ADD CONSTRAINT fk_relacion_item_modificacion_solicitud_modificacion FOREIGN KEY (solicitud_modificacion_cotizacion) REFERENCES agora.solicitud_modificacion_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5136 (class 2606 OID 2396278)
-- Name: relacion_item_solicitud_modificacion fk_relacion_item_solicitud_modificacion_item_cotizacion_padre; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.relacion_item_solicitud_modificacion
    ADD CONSTRAINT fk_relacion_item_solicitud_modificacion_item_cotizacion_padre FOREIGN KEY (item_cotizacion_padre) REFERENCES agora.item_cotizacion_padre(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5103 (class 2606 OID 2388556)
-- Name: item_cotizacion fk_respuesta_cotizacion_proveedor_producto_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.item_cotizacion
    ADD CONSTRAINT fk_respuesta_cotizacion_proveedor_producto_cotizacion FOREIGN KEY (respuesta_cotizacion_proveedor) REFERENCES agora.respuesta_cotizacion_proveedor(id) MATCH FULL;


--
-- TOC entry 5138 (class 2606 OID 2493586)
-- Name: respuesta_cotizacion_solicitante fk_respuesta_ordenador_resultado_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.respuesta_cotizacion_solicitante
    ADD CONSTRAINT fk_respuesta_ordenador_resultado_cotizacion FOREIGN KEY (resultado) REFERENCES agora.resultado_cotizacion(id) MATCH FULL;


--
-- TOC entry 5095 (class 2606 OID 2404518)
-- Name: informacion_sociedad_participante fk_sociedad_temporal_sociedad_participante; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_participante
    ADD CONSTRAINT fk_sociedad_temporal_sociedad_participante FOREIGN KEY (id_proveedor_sociedad) REFERENCES agora.informacion_sociedad_temporal(id_proveedor_sociedad) ON UPDATE CASCADE;


--
-- TOC entry 5139 (class 2606 OID 2493591)
-- Name: respuesta_cotizacion_solicitante fk_solicitud_cotizacion_respuesta_ordenador; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.respuesta_cotizacion_solicitante
    ADD CONSTRAINT fk_solicitud_cotizacion_respuesta_ordenador FOREIGN KEY (solicitud_cotizacion) REFERENCES agora.solicitud_cotizacion(id) MATCH FULL;


--
-- TOC entry 5142 (class 2606 OID 2400701)
-- Name: solicitud_modificacion_cotizacion fk_solicitud_modificacion_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.solicitud_modificacion_cotizacion
    ADD CONSTRAINT fk_solicitud_modificacion_cotizacion FOREIGN KEY (objeto_cotizacion) REFERENCES agora.objeto_cotizacion(id) MATCH FULL ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5082 (class 2606 OID 2402285)
-- Name: informacion_persona_juridica_tipo_entidad fk_tipo_entidad_id; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica_tipo_entidad
    ADD CONSTRAINT fk_tipo_entidad_id FOREIGN KEY (tipo_entidad_id) REFERENCES agora.tipo_entidad(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5143 (class 2606 OID 2392182)
-- Name: validacion_ordenador fk_validacion_ordenador_objeto_cotizacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.validacion_ordenador
    ADD CONSTRAINT fk_validacion_ordenador_objeto_cotizacion FOREIGN KEY (objeto_cotizacion) REFERENCES agora.objeto_cotizacion(id) MATCH FULL;


--
-- TOC entry 5092 (class 2606 OID 2391281)
-- Name: informacion_proveedor fki_idCiudad; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_proveedor
    ADD CONSTRAINT "fki_idCiudad" FOREIGN KEY (id_ciudad_contacto) REFERENCES core.ciudad(id_ciudad) MATCH FULL;


--
-- TOC entry 5093 (class 2606 OID 2400000)
-- Name: informacion_proveedor fki_idParametroEstado; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_proveedor
    ADD CONSTRAINT "fki_idParametroEstado" FOREIGN KEY (estado) REFERENCES agora.parametro_estandar(id_parametro) MATCH FULL;


--
-- TOC entry 5078 (class 2606 OID 2404368)
-- Name: informacion_interventor fki_idProveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_interventor
    ADD CONSTRAINT "fki_idProveedor" FOREIGN KEY (id_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5100 (class 2606 OID 2404446)
-- Name: informacion_supervisor fki_idProveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_supervisor
    ADD CONSTRAINT "fki_idProveedor" FOREIGN KEY (id_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5131 (class 2606 OID 2389022)
-- Name: proveedor_telefono fki_idProveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_telefono
    ADD CONSTRAINT "fki_idProveedor" FOREIGN KEY (id_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor) MATCH FULL;


--
-- TOC entry 5132 (class 2606 OID 2389064)
-- Name: proveedor_telefono fki_idTelefono; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_telefono
    ADD CONSTRAINT "fki_idTelefono" FOREIGN KEY (id_telefono) REFERENCES agora.telefono(id_telefono) MATCH FULL;


--
-- TOC entry 5083 (class 2606 OID 2398566)
-- Name: informacion_persona_natural fki_id_arl; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT fki_id_arl FOREIGN KEY (id_arl) REFERENCES core.parametro_entidad(id) ON UPDATE CASCADE;


--
-- TOC entry 5094 (class 2606 OID 2398586)
-- Name: informacion_proveedor fki_id_banco; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_proveedor
    ADD CONSTRAINT fki_id_banco FOREIGN KEY (id_entidad_bancaria) REFERENCES core.banco(id_codigo) ON UPDATE CASCADE;


--
-- TOC entry 5084 (class 2606 OID 2398703)
-- Name: informacion_persona_natural fki_id_banco_afc; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT fki_id_banco_afc FOREIGN KEY (id_entidad_bancaria_afc) REFERENCES core.banco(id_codigo) ON UPDATE CASCADE;


--
-- TOC entry 5085 (class 2606 OID 2398667)
-- Name: informacion_persona_natural fki_id_caja_compensacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT fki_id_caja_compensacion FOREIGN KEY (id_caja_compensacion) REFERENCES core.parametro_entidad(id) ON UPDATE CASCADE;


--
-- TOC entry 5086 (class 2606 OID 2398680)
-- Name: informacion_persona_natural fki_id_eps; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT fki_id_eps FOREIGN KEY (id_eps) REFERENCES core.parametro_entidad(id) ON UPDATE CASCADE;


--
-- TOC entry 5087 (class 2606 OID 2398689)
-- Name: informacion_persona_natural fki_id_fondo_pension; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT fki_id_fondo_pension FOREIGN KEY (id_fondo_pension) REFERENCES core.parametro_entidad(id) ON UPDATE CASCADE;


--
-- TOC entry 5129 (class 2606 OID 2391585)
-- Name: proveedor_representante_legal fki_id_proveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_representante_legal
    ADD CONSTRAINT fki_id_proveedor FOREIGN KEY (id_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5096 (class 2606 OID 2404387)
-- Name: informacion_sociedad_participante idContratista; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_participante
    ADD CONSTRAINT "idContratista" FOREIGN KEY (id_contratista) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5074 (class 2606 OID 2404374)
-- Name: contrato_proveedor idContrato; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.contrato_proveedor
    ADD CONSTRAINT "idContrato" FOREIGN KEY (id_contrato) REFERENCES agora.contrato_evaluacion(id_contrato);


--
-- TOC entry 5076 (class 2606 OID 2404382)
-- Name: evaluacion idContrato; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.evaluacion
    ADD CONSTRAINT "idContrato" FOREIGN KEY (id_contrato) REFERENCES agora.contrato_evaluacion(id_contrato);


--
-- TOC entry 5097 (class 2606 OID 2404420)
-- Name: informacion_sociedad_temporal idIdentificacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_temporal
    ADD CONSTRAINT "idIdentificacion" FOREIGN KEY (id_proveedor_sociedad) REFERENCES agora.informacion_proveedor(id_proveedor) ON UPDATE CASCADE;


--
-- TOC entry 5088 (class 2606 OID 2399451)
-- Name: informacion_persona_natural idNucleo; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT "idNucleo" FOREIGN KEY (id_nucleo_basico) REFERENCES core.snies_nucleo_basico(id_nucleo);


--
-- TOC entry 5075 (class 2606 OID 2404280)
-- Name: contrato_proveedor idProveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.contrato_proveedor
    ADD CONSTRAINT "idProveedor" FOREIGN KEY (id_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5101 (class 2606 OID 2404511)
-- Name: inhabilidad idProveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.inhabilidad
    ADD CONSTRAINT "idProveedor" FOREIGN KEY (id_proveedor) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5140 (class 2606 OID 2386378)
-- Name: solicitud_cotizacion idProveedor; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.solicitud_cotizacion
    ADD CONSTRAINT "idProveedor" FOREIGN KEY (proveedor) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5098 (class 2606 OID 2404427)
-- Name: informacion_sociedad_temporal idRepresentante; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_temporal
    ADD CONSTRAINT "idRepresentante" FOREIGN KEY (representante) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5602 (class 0 OID 0)
-- Dependencies: 5098
-- Name: CONSTRAINT "idRepresentante" ON informacion_sociedad_temporal; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT "idRepresentante" ON agora.informacion_sociedad_temporal IS 'restriccion foranera que referencia el id del proveedor de la tabla informacion proveedor';


--
-- TOC entry 5099 (class 2606 OID 2404433)
-- Name: informacion_sociedad_temporal idSuplente; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_sociedad_temporal
    ADD CONSTRAINT "idSuplente" FOREIGN KEY (representante_suplente) REFERENCES agora.informacion_proveedor(id_proveedor);


--
-- TOC entry 5603 (class 0 OID 0)
-- Dependencies: 5099
-- Name: CONSTRAINT "idSuplente" ON informacion_sociedad_temporal; Type: COMMENT; Schema: agora; Owner: agora_admin
--

COMMENT ON CONSTRAINT "idSuplente" ON agora.informacion_sociedad_temporal IS 'restriccion foranera que referencia el id del proveedor de la tabla informacion proveedor';


--
-- TOC entry 5079 (class 2606 OID 2391370)
-- Name: informacion_persona_juridica id_ciudad_origen; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica
    ADD CONSTRAINT id_ciudad_origen FOREIGN KEY (id_ciudad_origen) REFERENCES core.ciudad(id_ciudad);


--
-- TOC entry 5122 (class 2606 OID 2391523)
-- Name: objeto_cotizacion_actividad_ciiu id_objeto; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_actividad_ciiu
    ADD CONSTRAINT id_objeto FOREIGN KEY (objeto) REFERENCES agora.objeto_cotizacion(id);


--
-- TOC entry 5123 (class 2606 OID 2392112)
-- Name: objeto_cotizacion_especificacion_tecnica id_objeto; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_especificacion_tecnica
    ADD CONSTRAINT id_objeto FOREIGN KEY (objeto) REFERENCES agora.objeto_cotizacion(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5126 (class 2606 OID 2396284)
-- Name: objeto_cotizacion_nucleo_basico id_objeto; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.objeto_cotizacion_nucleo_basico
    ADD CONSTRAINT id_objeto FOREIGN KEY (objeto) REFERENCES agora.objeto_cotizacion(id);


--
-- TOC entry 5141 (class 2606 OID 2385967)
-- Name: solicitud_cotizacion id_objeto_fk; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.solicitud_cotizacion
    ADD CONSTRAINT id_objeto_fk FOREIGN KEY (objeto_cotizacion) REFERENCES agora.objeto_cotizacion(id);


--
-- TOC entry 5089 (class 2606 OID 2397245)
-- Name: informacion_persona_natural id_pais_nacimiento; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT id_pais_nacimiento FOREIGN KEY (id_pais_nacimiento) REFERENCES core.pais(id_pais);


--
-- TOC entry 5090 (class 2606 OID 2400046)
-- Name: informacion_persona_natural id_perfil; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT id_perfil FOREIGN KEY (perfil) REFERENCES agora.parametro_estandar(id_parametro);


--
-- TOC entry 5130 (class 2606 OID 2391648)
-- Name: proveedor_representante_legal id_representante; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.proveedor_representante_legal
    ADD CONSTRAINT id_representante FOREIGN KEY (id_representante) REFERENCES agora.informacion_persona_natural(num_documento_persona);


--
-- TOC entry 5137 (class 2606 OID 2388390)
-- Name: respuesta_cotizacion_proveedor id_solicitud; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.respuesta_cotizacion_proveedor
    ADD CONSTRAINT id_solicitud FOREIGN KEY (solicitud_cotizacion) REFERENCES agora.solicitud_cotizacion(id);


--
-- TOC entry 5091 (class 2606 OID 2400065)
-- Name: informacion_persona_natural id_tipo_documento; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_natural
    ADD CONSTRAINT id_tipo_documento FOREIGN KEY (tipo_documento) REFERENCES agora.parametro_estandar(id_parametro);


--
-- TOC entry 5080 (class 2606 OID 2400601)
-- Name: informacion_persona_juridica tipo_conformacion; Type: FK CONSTRAINT; Schema: agora; Owner: agora_admin
--

ALTER TABLE ONLY agora.informacion_persona_juridica
    ADD CONSTRAINT tipo_conformacion FOREIGN KEY (id_tipo_conformacion) REFERENCES agora.parametro_tipo_conformacion(id_conformacion);


--
-- TOC entry 5292 (class 0 OID 0)
-- Dependencies: 10
-- Name: SCHEMA agora; Type: ACL; Schema: -; Owner: agora_admin
--

GRANT USAGE ON SCHEMA agora TO ud_agora_admin;
GRANT USAGE ON SCHEMA agora TO soporte_parametros;
GRANT USAGE ON SCHEMA agora TO wtitan_job;
GRANT USAGE ON SCHEMA agora TO soporteclaa;
GRANT USAGE ON SCHEMA agora TO consulta;
GRANT USAGE ON SCHEMA agora TO consulta_udistrital;
GRANT USAGE ON SCHEMA agora TO soporteadministrativa;
GRANT USAGE ON SCHEMA agora TO soportedacj;
GRANT USAGE ON SCHEMA agora TO consulta_agora_dian;
GRANT USAGE ON SCHEMA agora TO usuariourano;
GRANT USAGE ON SCHEMA agora TO soporteinversion;
GRANT USAGE ON SCHEMA agora TO soporte_cumplidos_dve;
GRANT USAGE ON SCHEMA agora TO soportehg;
GRANT USAGE ON SCHEMA agora TO argo_admin;
GRANT USAGE ON SCHEMA agora TO desarrollo_argo;
GRANT USAGE ON SCHEMA agora TO agora_role;
GRANT USAGE ON SCHEMA agora TO administrativa_app_rol;
GRANT USAGE ON SCHEMA agora TO core_admin;
GRANT USAGE ON SCHEMA agora TO reportes_soportes_pago;
GRANT USAGE ON SCHEMA agora TO consulta_udistrital_agora;
GRANT USAGE ON SCHEMA agora TO desarrollooas;
GRANT USAGE ON SCHEMA agora TO wgestor_administrativa_rol;
GRANT USAGE ON SCHEMA agora TO soportecl;
GRANT USAGE ON SCHEMA agora TO udistrital_agora_admin;
GRANT USAGE ON SCHEMA agora TO consultainv;


--
-- TOC entry 5293 (class 0 OID 0)
-- Dependencies: 230
-- Name: SEQUENCE param_codigo_validacion_id_codigo_validacion_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.param_codigo_validacion_id_codigo_validacion_seq TO udistrital_agora_admin;


--
-- TOC entry 5295 (class 0 OID 0)
-- Dependencies: 231
-- Name: TABLE codigo_validacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.codigo_validacion TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.codigo_validacion TO soporteclaa;
GRANT SELECT ON TABLE agora.codigo_validacion TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.codigo_validacion TO agora_role;
GRANT ALL ON TABLE agora.codigo_validacion TO desarrollooas;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.codigo_validacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.codigo_validacion TO consulta;
GRANT SELECT ON TABLE agora.codigo_validacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.codigo_validacion TO soportedacj;
GRANT SELECT ON TABLE agora.codigo_validacion TO soportehg;
GRANT SELECT ON TABLE agora.codigo_validacion TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.codigo_validacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.codigo_validacion TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.codigo_validacion TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.codigo_validacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.codigo_validacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.codigo_validacion TO consultainv;


--
-- TOC entry 5296 (class 0 OID 0)
-- Dependencies: 232
-- Name: SEQUENCE prov_contrato_id_contrato_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_contrato_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.prov_contrato_id_contrato_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_contrato_id_contrato_seq TO udistrital_agora_admin;


--
-- TOC entry 5300 (class 0 OID 0)
-- Dependencies: 233
-- Name: TABLE contrato_evaluacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,UPDATE ON TABLE agora.contrato_evaluacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_evaluacion TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_evaluacion TO agora_role;
GRANT ALL ON TABLE agora.contrato_evaluacion TO desarrollooas;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO consulta;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO soportedacj;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO soportehg;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO core_admin;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_evaluacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_evaluacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.contrato_evaluacion TO consultainv;


--
-- TOC entry 5301 (class 0 OID 0)
-- Dependencies: 234
-- Name: SEQUENCE prov_contrato_id_relacion_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_contrato_id_relacion_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.prov_contrato_id_relacion_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_contrato_id_relacion_seq TO udistrital_agora_admin;


--
-- TOC entry 5303 (class 0 OID 0)
-- Dependencies: 235
-- Name: TABLE contrato_proveedor; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_proveedor TO soporteclaa;
GRANT SELECT ON TABLE agora.contrato_proveedor TO soporteadministrativa;
GRANT SELECT ON TABLE agora.contrato_proveedor TO consulta_udistrital;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.contrato_proveedor TO ud_agora_admin;
GRANT ALL ON TABLE agora.contrato_proveedor TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_proveedor TO agora_role;
GRANT SELECT ON TABLE agora.contrato_proveedor TO soportehg;
GRANT SELECT ON TABLE agora.contrato_proveedor TO soporteinversion;
GRANT SELECT ON TABLE agora.contrato_proveedor TO core_admin;
GRANT SELECT ON TABLE agora.contrato_proveedor TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.contrato_proveedor TO soportedacj;
GRANT SELECT ON TABLE agora.contrato_proveedor TO consulta;
GRANT SELECT ON TABLE agora.contrato_proveedor TO consulta_udistrital_agora;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_proveedor TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.contrato_proveedor TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.contrato_proveedor TO consultainv;


--
-- TOC entry 5309 (class 0 OID 0)
-- Dependencies: 236
-- Name: TABLE estado_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.estado_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_cotizacion TO agora_role;
GRANT SELECT ON TABLE agora.estado_cotizacion TO soporteinversion;
GRANT SELECT ON TABLE agora.estado_cotizacion TO soportehg;
GRANT SELECT ON TABLE agora.estado_cotizacion TO soporteadministrativa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.estado_cotizacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.estado_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.estado_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.estado_cotizacion TO core_admin;
GRANT SELECT ON TABLE agora.estado_cotizacion TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_cotizacion TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.estado_cotizacion TO consultainv;


--
-- TOC entry 5317 (class 0 OID 0)
-- Dependencies: 237
-- Name: TABLE estado_solicitud_modificacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.estado_solicitud_modificacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_solicitud_modificacion TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.estado_solicitud_modificacion TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_solicitud_modificacion TO agora_role;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO soportedacj;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO soporteinversion;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO core_admin;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO consulta;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_solicitud_modificacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.estado_solicitud_modificacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.estado_solicitud_modificacion TO consultainv;


--
-- TOC entry 5319 (class 0 OID 0)
-- Dependencies: 238
-- Name: SEQUENCE estado_solicitud_modificacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.estado_solicitud_modificacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5320 (class 0 OID 0)
-- Dependencies: 239
-- Name: SEQUENCE prov_evaluacion_id_evaluacion_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_evaluacion_id_evaluacion_seq TO udistrital_agora_admin;


--
-- TOC entry 5335 (class 0 OID 0)
-- Dependencies: 240
-- Name: TABLE evaluacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.evaluacion TO soporteclaa;
GRANT ALL ON TABLE agora.evaluacion TO desarrollooas;
GRANT SELECT ON TABLE agora.evaluacion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.evaluacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.evaluacion TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.evaluacion TO soporteinversion;
GRANT SELECT ON TABLE agora.evaluacion TO core_admin;
GRANT SELECT ON TABLE agora.evaluacion TO consulta;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.evaluacion TO agora_role;
GRANT SELECT ON TABLE agora.evaluacion TO soportehg;
GRANT SELECT ON TABLE agora.evaluacion TO consulta_udistrital;
GRANT SELECT ON TABLE agora.evaluacion TO soportedacj;
GRANT SELECT ON TABLE agora.evaluacion TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.evaluacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.evaluacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.evaluacion TO consultainv;


--
-- TOC entry 5336 (class 0 OID 0)
-- Dependencies: 241
-- Name: SEQUENCE forma_pago_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.forma_pago_id_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.forma_pago_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.forma_pago_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5342 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE forma_pago; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.forma_pago TO soporteinversion;
GRANT ALL ON TABLE agora.forma_pago TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_pago TO soporteclaa;
GRANT SELECT ON TABLE agora.forma_pago TO core_admin;
GRANT SELECT ON TABLE agora.forma_pago TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_pago TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.forma_pago TO ud_agora_admin;
GRANT SELECT ON TABLE agora.forma_pago TO soportehg;
GRANT SELECT ON TABLE agora.forma_pago TO soportedacj;
GRANT SELECT ON TABLE agora.forma_pago TO consulta;
GRANT SELECT ON TABLE agora.forma_pago TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_pago TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_pago TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.forma_pago TO consultainv;


--
-- TOC entry 5348 (class 0 OID 0)
-- Dependencies: 243
-- Name: TABLE forma_seleccion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.forma_seleccion TO desarrollooas;
GRANT SELECT ON TABLE agora.forma_seleccion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_seleccion TO agora_role;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_seleccion TO soporteclaa;
GRANT SELECT ON TABLE agora.forma_seleccion TO soportedacj;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.forma_seleccion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.forma_seleccion TO soporteinversion;
GRANT SELECT ON TABLE agora.forma_seleccion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.forma_seleccion TO soportehg;
GRANT SELECT ON TABLE agora.forma_seleccion TO consulta;
GRANT SELECT ON TABLE agora.forma_seleccion TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_seleccion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.forma_seleccion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.forma_seleccion TO consultainv;


--
-- TOC entry 5352 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE informacion_interventor; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.informacion_interventor TO soportehg;
GRANT ALL ON TABLE agora.informacion_interventor TO desarrollooas;
GRANT SELECT ON TABLE agora.informacion_interventor TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_interventor TO agora_role;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_interventor TO soporteclaa;
GRANT SELECT ON TABLE agora.informacion_interventor TO consulta;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_interventor TO ud_agora_admin;
GRANT SELECT ON TABLE agora.informacion_interventor TO core_admin;
GRANT SELECT ON TABLE agora.informacion_interventor TO soporteadministrativa;
GRANT SELECT ON TABLE agora.informacion_interventor TO soportedacj;
GRANT SELECT ON TABLE agora.informacion_interventor TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.informacion_interventor TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_interventor TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_interventor TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_interventor TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_interventor TO consultainv;


--
-- TOC entry 5354 (class 0 OID 0)
-- Dependencies: 245
-- Name: SEQUENCE informacion_interventor_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_interventor_id_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.informacion_interventor_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.informacion_interventor_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5355 (class 0 OID 0)
-- Dependencies: 246
-- Name: TABLE informacion_persona_juridica; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_persona_juridica TO ud_agora_admin;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO consulta_udistrital;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO wgestor_administrativa_rol;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_persona_juridica TO administrativa_app_rol;
GRANT ALL ON TABLE agora.informacion_persona_juridica TO desarrollooas;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica TO agora_role;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO soporteinversion;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO core_admin;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO consulta;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO soporte_parametros;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO soportehg;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_persona_juridica TO consultainv;


--
-- TOC entry 5362 (class 0 OID 0)
-- Dependencies: 247
-- Name: TABLE informacion_persona_juridica_tipo_entidad; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_persona_juridica_tipo_entidad TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soportedacj;
GRANT ALL ON TABLE agora.informacion_persona_juridica_tipo_entidad TO desarrollooas;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_persona_juridica_tipo_entidad TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soporteclaa;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soporteadministrativa;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO wgestor_administrativa_rol;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soportehg;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soporteinversion;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO consulta;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica_tipo_entidad TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_juridica_tipo_entidad TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_persona_juridica_tipo_entidad TO consultainv;


--
-- TOC entry 5364 (class 0 OID 0)
-- Dependencies: 248
-- Name: SEQUENCE informacion_persona_juridica_tipo_entidad_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO "soporteDBAfhm";
GRANT ALL ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.informacion_persona_juridica_tipo_entidad_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5371 (class 0 OID 0)
-- Dependencies: 249
-- Name: TABLE informacion_persona_natural; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.informacion_persona_natural TO soporteadministrativa;
GRANT ALL ON TABLE agora.informacion_persona_natural TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_natural TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_persona_natural TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_natural TO soporteclaa;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO core_admin;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO soporte_parametros;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_persona_natural TO ud_agora_admin;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO soportedacj;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO desarrollo_argo;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO wgestor_administrativa_rol;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_natural TO agora_role;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO consulta_udistrital;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO consulta;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO soportehg;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO argo_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_natural TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_persona_natural TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_persona_natural TO consultainv;


--
-- TOC entry 5372 (class 0 OID 0)
-- Dependencies: 250
-- Name: SEQUENCE prov_proveedor_info_id_proveedor_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO udistrital_administrativa_app;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO desarrollooas;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO soporte_cumplidos_dve;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO soporteaaz;
GRANT ALL ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_proveedor_info_id_proveedor_seq TO udistrital_agora_admin;


--
-- TOC entry 5381 (class 0 OID 0)
-- Dependencies: 251
-- Name: TABLE informacion_proveedor; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_proveedor TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_proveedor TO soportedacj;
GRANT SELECT ON TABLE agora.informacion_proveedor TO soportehg;
GRANT SELECT ON TABLE agora.informacion_proveedor TO consulta;
GRANT SELECT,REFERENCES ON TABLE agora.informacion_proveedor TO argo_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_proveedor TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_proveedor TO soporteclaa;
GRANT SELECT ON TABLE agora.informacion_proveedor TO consulta_udistrital;
GRANT ALL ON TABLE agora.informacion_proveedor TO desarrollooas;
GRANT SELECT ON TABLE agora.informacion_proveedor TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_proveedor TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_proveedor TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.informacion_proveedor TO core_admin;
GRANT SELECT ON TABLE agora.informacion_proveedor TO wtitan_job;
GRANT SELECT ON TABLE agora.informacion_proveedor TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.informacion_proveedor TO reportes_soportes_pago;
GRANT SELECT ON TABLE agora.informacion_proveedor TO soporteadministrativa;
GRANT SELECT ON TABLE agora.informacion_proveedor TO soporte_parametros;
GRANT SELECT ON TABLE agora.informacion_proveedor TO wgestor_administrativa_rol;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_proveedor TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_proveedor TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_proveedor TO consultainv;


--
-- TOC entry 5382 (class 0 OID 0)
-- Dependencies: 252
-- Name: SEQUENCE sociedad_id_participante_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_participante_seq TO wgestor_administrativa_rol;
GRANT ALL ON SEQUENCE agora.sociedad_id_participante_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.sociedad_id_participante_seq TO udistrital_agora_admin;


--
-- TOC entry 5389 (class 0 OID 0)
-- Dependencies: 253
-- Name: TABLE informacion_sociedad_participante; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.informacion_sociedad_participante TO desarrollooas;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO core_admin;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO soporteinversion;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO soportehg;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_sociedad_participante TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_participante TO agora_role;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO consulta_udistrital_agora;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_participante TO soporteclaa;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO soporteadministrativa;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO consulta;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO soportedacj;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_participante TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_participante TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_sociedad_participante TO consultainv;


--
-- TOC entry 5390 (class 0 OID 0)
-- Dependencies: 254
-- Name: SEQUENCE sociedad_id_sociedad_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.sociedad_id_sociedad_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.sociedad_id_sociedad_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.sociedad_id_sociedad_seq TO udistrital_agora_admin;


--
-- TOC entry 5398 (class 0 OID 0)
-- Dependencies: 255
-- Name: TABLE informacion_sociedad_temporal; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_temporal TO soporteclaa;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_temporal TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_sociedad_temporal TO ud_agora_admin;
GRANT ALL ON TABLE agora.informacion_sociedad_temporal TO desarrollooas;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO soporteinversion;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO consulta;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO soportehg;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO soportedacj;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO soporteadministrativa;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_temporal TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_sociedad_temporal TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_sociedad_temporal TO consultainv;


--
-- TOC entry 5399 (class 0 OID 0)
-- Dependencies: 256
-- Name: SEQUENCE param_supervisor_id_supervisor_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO wgestor_administrativa_rol;
GRANT ALL ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.param_supervisor_id_supervisor_seq TO udistrital_agora_admin;


--
-- TOC entry 5400 (class 0 OID 0)
-- Dependencies: 257
-- Name: TABLE informacion_supervisor; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.informacion_supervisor TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_supervisor TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_supervisor TO agora_role;
GRANT SELECT ON TABLE agora.informacion_supervisor TO soporteinversion;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.informacion_supervisor TO ud_agora_admin;
GRANT SELECT ON TABLE agora.informacion_supervisor TO core_admin;
GRANT SELECT ON TABLE agora.informacion_supervisor TO soportehg;
GRANT SELECT ON TABLE agora.informacion_supervisor TO soportedacj;
GRANT SELECT ON TABLE agora.informacion_supervisor TO consulta;
GRANT SELECT ON TABLE agora.informacion_supervisor TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.informacion_supervisor TO soporteadministrativa;
GRANT SELECT ON TABLE agora.informacion_supervisor TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.informacion_supervisor TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_supervisor TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.informacion_supervisor TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.informacion_supervisor TO consultainv;


--
-- TOC entry 5401 (class 0 OID 0)
-- Dependencies: 258
-- Name: SEQUENCE prov_inhabilidad_id_inhabilidad_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_inhabilidad_id_inhabilidad_seq TO udistrital_agora_admin;


--
-- TOC entry 5403 (class 0 OID 0)
-- Dependencies: 259
-- Name: TABLE inhabilidad; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.inhabilidad TO soporteadministrativa;
GRANT ALL ON TABLE agora.inhabilidad TO desarrollooas;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.inhabilidad TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.inhabilidad TO agora_role;
GRANT SELECT ON TABLE agora.inhabilidad TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.inhabilidad TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.inhabilidad TO soporteclaa;
GRANT SELECT ON TABLE agora.inhabilidad TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.inhabilidad TO soportehg;
GRANT SELECT ON TABLE agora.inhabilidad TO consulta;
GRANT SELECT ON TABLE agora.inhabilidad TO soporteinversion;
GRANT SELECT ON TABLE agora.inhabilidad TO core_admin;
GRANT SELECT ON TABLE agora.inhabilidad TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.inhabilidad TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.inhabilidad TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.inhabilidad TO consultainv;


--
-- TOC entry 5404 (class 0 OID 0)
-- Dependencies: 260
-- Name: SEQUENCE item_cotizacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_id_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.item_cotizacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.item_cotizacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5412 (class 0 OID 0)
-- Dependencies: 261
-- Name: TABLE item_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion TO agora_role;
GRANT SELECT ON TABLE agora.item_cotizacion TO soportedacj;
GRANT SELECT ON TABLE agora.item_cotizacion TO soporteinversion;
GRANT ALL ON TABLE agora.item_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.item_cotizacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.item_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.item_cotizacion TO core_admin;
GRANT SELECT ON TABLE agora.item_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.item_cotizacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.item_cotizacion TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.item_cotizacion TO consultainv;


--
-- TOC entry 5413 (class 0 OID 0)
-- Dependencies: 262
-- Name: SEQUENCE item_cotizacion_padre_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.item_cotizacion_padre_id_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.item_cotizacion_padre_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.item_cotizacion_padre_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5423 (class 0 OID 0)
-- Dependencies: 263
-- Name: TABLE item_cotizacion_padre; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.item_cotizacion_padre TO desarrollooas;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion_padre TO soporteclaa;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO soporteadministrativa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.item_cotizacion_padre TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion_padre TO agora_role;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO consulta;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO soporteinversion;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO soportedacj;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion_padre TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.item_cotizacion_padre TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.item_cotizacion_padre TO consultainv;


--
-- TOC entry 5431 (class 0 OID 0)
-- Dependencies: 264
-- Name: TABLE modificacion_item; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.modificacion_item TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item TO soporteclaa;
GRANT SELECT ON TABLE agora.modificacion_item TO core_admin;
GRANT ALL ON TABLE agora.modificacion_item TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.modificacion_item TO ud_agora_admin;
GRANT SELECT ON TABLE agora.modificacion_item TO soportehg;
GRANT SELECT ON TABLE agora.modificacion_item TO soporteinversion;
GRANT SELECT ON TABLE agora.modificacion_item TO soportedacj;
GRANT SELECT ON TABLE agora.modificacion_item TO consulta;
GRANT SELECT ON TABLE agora.modificacion_item TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.modificacion_item TO consultainv;


--
-- TOC entry 5432 (class 0 OID 0)
-- Dependencies: 265
-- Name: SEQUENCE modificacion_item_cotizacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.modificacion_item_cotizacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5440 (class 0 OID 0)
-- Dependencies: 266
-- Name: TABLE modificacion_item_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item_cotizacion TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item_cotizacion TO agora_role;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO core_admin;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO soportedacj;
GRANT ALL ON TABLE agora.modificacion_item_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.modificacion_item_cotizacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO soporteinversion;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_item_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.modificacion_item_cotizacion TO consultainv;


--
-- TOC entry 5441 (class 0 OID 0)
-- Dependencies: 267
-- Name: SEQUENCE modificacion_respuesta_cotizacion_proveedor_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.modificacion_respuesta_cotizacion_proveedor_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5448 (class 0 OID 0)
-- Dependencies: 268
-- Name: TABLE modificacion_respuesta_cotizacion_proveedor; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soporteclaa;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soportedacj;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soporteinversion;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO agora_role;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO core_admin;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soporteadministrativa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO ud_agora_admin;
GRANT ALL ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO desarrollooas;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soportehg;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO consulta;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.modificacion_respuesta_cotizacion_proveedor TO consultainv;


--
-- TOC entry 5449 (class 0 OID 0)
-- Dependencies: 269
-- Name: SEQUENCE prov_objeto_contratar_id_objeto_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO agora_app;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO agora_role;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_objeto_contratar_id_objeto_seq TO udistrital_agora_admin;


--
-- TOC entry 5475 (class 0 OID 0)
-- Dependencies: 270
-- Name: TABLE objeto_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion TO soporteclaa;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO soporteinversion;
GRANT ALL ON TABLE agora.objeto_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.objeto_cotizacion TO ud_agora_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion TO agora_role;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO core_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO soportehg;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion TO consultainv;


--
-- TOC entry 5476 (class 0 OID 0)
-- Dependencies: 271
-- Name: SEQUENCE objeto_cotizacion_actividad_ciiu_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO wgestor_administrativa_rol;
GRANT ALL ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.objeto_cotizacion_actividad_ciiu_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5478 (class 0 OID 0)
-- Dependencies: 272
-- Name: TABLE objeto_cotizacion_actividad_ciiu; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.objeto_cotizacion_actividad_ciiu TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_actividad_ciiu TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.objeto_cotizacion_actividad_ciiu TO ud_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soportedacj;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soporteclaa;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO consulta;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soportehg;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soporteinversion;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_actividad_ciiu TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_actividad_ciiu TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_actividad_ciiu TO consultainv;


--
-- TOC entry 5482 (class 0 OID 0)
-- Dependencies: 273
-- Name: TABLE objeto_cotizacion_especificacion_tecnica; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO ud_agora_admin;
GRANT ALL ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO agora_role;
GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soporteinversion;
GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soporteadministrativa;
GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soportedacj;
GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO consulta;
GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_especificacion_tecnica TO consultainv;


--
-- TOC entry 5484 (class 0 OID 0)
-- Dependencies: 274
-- Name: SEQUENCE objeto_cotizacion_especificacion_tecnica_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO agora_app;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO agora_role;
GRANT ALL ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.objeto_cotizacion_especificacion_tecnica_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5488 (class 0 OID 0)
-- Dependencies: 275
-- Name: TABLE objeto_cotizacion_forma_pago; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO consulta;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_forma_pago TO soporteclaa;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO core_admin;
GRANT ALL ON TABLE agora.objeto_cotizacion_forma_pago TO desarrollooas;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_forma_pago TO agora_role;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO soporteinversion;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO soportehg;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.objeto_cotizacion_forma_pago TO ud_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_forma_pago TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_forma_pago TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_forma_pago TO consultainv;


--
-- TOC entry 5489 (class 0 OID 0)
-- Dependencies: 276
-- Name: SEQUENCE objeto_cotizacion_nucleo_basico_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO wgestor_administrativa_rol;
GRANT ALL ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.objeto_cotizacion_nucleo_basico_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5491 (class 0 OID 0)
-- Dependencies: 277
-- Name: TABLE objeto_cotizacion_nucleo_basico; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.objeto_cotizacion_nucleo_basico TO desarrollooas;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO consulta;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_nucleo_basico TO agora_role;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_nucleo_basico TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.objeto_cotizacion_nucleo_basico TO ud_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO soporteadministrativa;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO core_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_nucleo_basico TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.objeto_cotizacion_nucleo_basico TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.objeto_cotizacion_nucleo_basico TO consultainv;


--
-- TOC entry 5492 (class 0 OID 0)
-- Dependencies: 278
-- Name: SEQUENCE observacion_solicitud_cotizacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.observacion_solicitud_cotizacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5499 (class 0 OID 0)
-- Dependencies: 279
-- Name: TABLE observacion_solicitud_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.observacion_solicitud_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.observacion_solicitud_cotizacion TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.observacion_solicitud_cotizacion TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.observacion_solicitud_cotizacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO soportehg;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO soporteinversion;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO soportedacj;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.observacion_solicitud_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.observacion_solicitud_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.observacion_solicitud_cotizacion TO consultainv;


--
-- TOC entry 5500 (class 0 OID 0)
-- Dependencies: 280
-- Name: SEQUENCE param_ordenador_gasto_id_ordenador_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.param_ordenador_gasto_id_ordenador_seq TO udistrital_agora_admin;


--
-- TOC entry 5501 (class 0 OID 0)
-- Dependencies: 281
-- Name: SEQUENCE param_unidades_id_unidad_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.param_unidades_id_unidad_seq TO wgestor_administrativa_rol;
GRANT ALL ON SEQUENCE agora.param_unidades_id_unidad_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.param_unidades_id_unidad_seq TO udistrital_agora_admin;


--
-- TOC entry 5502 (class 0 OID 0)
-- Dependencies: 282
-- Name: TABLE parametro_estandar; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.parametro_estandar TO desarrollooas;
GRANT SELECT ON TABLE agora.parametro_estandar TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_estandar TO agora_role;
GRANT SELECT,REFERENCES ON TABLE agora.parametro_estandar TO argo_admin;
GRANT SELECT ON TABLE agora.parametro_estandar TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_estandar TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.parametro_estandar TO ud_agora_admin;
GRANT SELECT ON TABLE agora.parametro_estandar TO core_admin;
GRANT SELECT ON TABLE agora.parametro_estandar TO soportedacj;
GRANT SELECT ON TABLE agora.parametro_estandar TO soportehg;
GRANT SELECT ON TABLE agora.parametro_estandar TO wgestor_administrativa_rol;
GRANT SELECT ON TABLE agora.parametro_estandar TO consulta;
GRANT SELECT ON TABLE agora.parametro_estandar TO soporte_parametros;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.parametro_estandar TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.parametro_estandar TO soporteinversion;
GRANT SELECT ON TABLE agora.parametro_estandar TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.parametro_estandar TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_estandar TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_estandar TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.parametro_estandar TO consultainv;


--
-- TOC entry 5504 (class 0 OID 0)
-- Dependencies: 283
-- Name: TABLE parametro_nomenclatura_dian; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO consulta_udistrital_agora;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_nomenclatura_dian TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.parametro_nomenclatura_dian TO ud_agora_admin;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_nomenclatura_dian TO agora_role;
GRANT ALL ON TABLE agora.parametro_nomenclatura_dian TO desarrollooas;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO consulta;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO soporteinversion;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO usuariourano;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO soportedacj;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO soportehg;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO consulta_udistrital;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO consulta_agora_dian;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_nomenclatura_dian TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_nomenclatura_dian TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.parametro_nomenclatura_dian TO consultainv;


--
-- TOC entry 5506 (class 0 OID 0)
-- Dependencies: 284
-- Name: TABLE parametro_tipo_conformacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,UPDATE ON TABLE agora.parametro_tipo_conformacion TO administrativa_app_rol;
GRANT ALL ON TABLE agora.parametro_tipo_conformacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_tipo_conformacion TO agora_role;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO consulta_udistrital;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO consulta_udistrital_agora;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_tipo_conformacion TO soporteclaa;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO soportedacj;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO core_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.parametro_tipo_conformacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO soportehg;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO wgestor_administrativa_rol;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO consulta;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_tipo_conformacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.parametro_tipo_conformacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.parametro_tipo_conformacion TO consultainv;


--
-- TOC entry 5507 (class 0 OID 0)
-- Dependencies: 285
-- Name: SEQUENCE prov_proveedor_telefono; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_proveedor_telefono TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.prov_proveedor_telefono TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_proveedor_telefono TO udistrital_agora_admin;


--
-- TOC entry 5508 (class 0 OID 0)
-- Dependencies: 286
-- Name: SEQUENCE prov_respuesta_cotizacion_id_respuesta_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_respuesta_cotizacion_id_respuesta_seq TO udistrital_agora_admin;


--
-- TOC entry 5509 (class 0 OID 0)
-- Dependencies: 287
-- Name: SEQUENCE prov_respuesta_ordenador_id_respuesta_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO wgestor_administrativa;
GRANT ALL ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_respuesta_ordenador_id_respuesta_seq TO udistrital_agora_admin;


--
-- TOC entry 5510 (class 0 OID 0)
-- Dependencies: 288
-- Name: SEQUENCE prov_solicitud_cotizacion_id_soliciutd_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.prov_solicitud_cotizacion_id_soliciutd_seq TO udistrital_agora_admin;


--
-- TOC entry 5512 (class 0 OID 0)
-- Dependencies: 289
-- Name: TABLE proveedor_actividad_ciiu; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO soporteadministrativa;
GRANT ALL ON TABLE agora.proveedor_actividad_ciiu TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_actividad_ciiu TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_actividad_ciiu TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.proveedor_actividad_ciiu TO ud_agora_admin;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO consulta;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO soportehg;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO soporteinversion;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO consulta_udistrital;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO soportedacj;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_actividad_ciiu TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_actividad_ciiu TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.proveedor_actividad_ciiu TO consultainv;


--
-- TOC entry 5513 (class 0 OID 0)
-- Dependencies: 290
-- Name: TABLE proveedor_representante_legal; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.proveedor_representante_legal TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_representante_legal TO agora_role;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_representante_legal TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.proveedor_representante_legal TO ud_agora_admin;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.proveedor_representante_legal TO administrativa_app_rol;
GRANT ALL ON TABLE agora.proveedor_representante_legal TO desarrollooas;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO soportehg;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO core_admin;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO soporteadministrativa;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO consulta;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO soportedacj;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_representante_legal TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_representante_legal TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.proveedor_representante_legal TO consultainv;


--
-- TOC entry 5514 (class 0 OID 0)
-- Dependencies: 291
-- Name: TABLE proveedor_telefono; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.proveedor_telefono TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_telefono TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.proveedor_telefono TO ud_agora_admin;
GRANT SELECT ON TABLE agora.proveedor_telefono TO consulta_udistrital;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_telefono TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.proveedor_telefono TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.proveedor_telefono TO soportedacj;
GRANT ALL ON TABLE agora.proveedor_telefono TO desarrollooas;
GRANT SELECT ON TABLE agora.proveedor_telefono TO core_admin;
GRANT SELECT ON TABLE agora.proveedor_telefono TO soporteinversion;
GRANT SELECT ON TABLE agora.proveedor_telefono TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.proveedor_telefono TO soporte_parametros;
GRANT SELECT ON TABLE agora.proveedor_telefono TO soportehg;
GRANT SELECT ON TABLE agora.proveedor_telefono TO consulta;
GRANT SELECT ON TABLE agora.proveedor_telefono TO consulta_udistrital_agora;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_telefono TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.proveedor_telefono TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.proveedor_telefono TO consultainv;


--
-- TOC entry 5515 (class 0 OID 0)
-- Dependencies: 292
-- Name: SEQUENCE relacion_estado_solicitud_modificacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.relacion_estado_solicitud_modificacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5523 (class 0 OID 0)
-- Dependencies: 293
-- Name: TABLE relacion_estado_solicitud_modificacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_estado_solicitud_modificacion TO soporteclaa;
GRANT ALL ON TABLE agora.relacion_estado_solicitud_modificacion TO desarrollooas;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_estado_solicitud_modificacion TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.relacion_estado_solicitud_modificacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO consulta;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO soportedacj;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO soportehg;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO core_admin;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO soporteinversion;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_estado_solicitud_modificacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_estado_solicitud_modificacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.relacion_estado_solicitud_modificacion TO consultainv;


--
-- TOC entry 5524 (class 0 OID 0)
-- Dependencies: 294
-- Name: SEQUENCE relacion_item_solicitud_modificacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.relacion_item_solicitud_modificacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5530 (class 0 OID 0)
-- Dependencies: 295
-- Name: TABLE relacion_item_solicitud_modificacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_item_solicitud_modificacion TO agora_role;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.relacion_item_solicitud_modificacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO soportedacj;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO soporteadministrativa;
GRANT ALL ON TABLE agora.relacion_item_solicitud_modificacion TO desarrollooas;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO soporteinversion;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_item_solicitud_modificacion TO soporteclaa;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO consulta;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_item_solicitud_modificacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.relacion_item_solicitud_modificacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.relacion_item_solicitud_modificacion TO consultainv;


--
-- TOC entry 5533 (class 0 OID 0)
-- Dependencies: 296
-- Name: TABLE respuesta_cotizacion_proveedor; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_proveedor TO soporteclaa;
GRANT ALL ON TABLE agora.respuesta_cotizacion_proveedor TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_proveedor TO agora_role;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO consulta;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO core_admin;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.respuesta_cotizacion_proveedor TO ud_agora_admin;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO soporteadministrativa;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO soporteinversion;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO soportedacj;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_proveedor TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_proveedor TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_proveedor TO consultainv;


--
-- TOC entry 5537 (class 0 OID 0)
-- Dependencies: 297
-- Name: TABLE respuesta_cotizacion_solicitante; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_solicitante TO soporteclaa;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO consulta;
GRANT ALL ON TABLE agora.respuesta_cotizacion_solicitante TO desarrollooas;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO soporteinversion;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_solicitante TO agora_role;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.respuesta_cotizacion_solicitante TO ud_agora_admin;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO core_admin;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO soporteadministrativa;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO soportedacj;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_solicitante TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.respuesta_cotizacion_solicitante TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.respuesta_cotizacion_solicitante TO consultainv;


--
-- TOC entry 5543 (class 0 OID 0)
-- Dependencies: 298
-- Name: TABLE resultado_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.resultado_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.resultado_cotizacion TO soporteclaa;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO soporteinversion;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.resultado_cotizacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.resultado_cotizacion TO agora_role;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO soportedacj;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO soportehg;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO core_admin;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO consulta;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.resultado_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.resultado_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.resultado_cotizacion TO consultainv;


--
-- TOC entry 5548 (class 0 OID 0)
-- Dependencies: 299
-- Name: TABLE solicitud_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.solicitud_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_cotizacion TO agora_role;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO soportedacj;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.solicitud_cotizacion TO ud_agora_admin;
GRANT ALL ON TABLE agora.solicitud_cotizacion TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_cotizacion TO soporteclaa;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO soporteinversion;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO soportehg;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.solicitud_cotizacion TO consultainv;


--
-- TOC entry 5549 (class 0 OID 0)
-- Dependencies: 300
-- Name: SEQUENCE solicitud_modificacion_cotizacion_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO wgestor_administrativa_rol;
GRANT SELECT,USAGE ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO reportes_soportes_pago;
GRANT ALL ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.solicitud_modificacion_cotizacion_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5552 (class 0 OID 0)
-- Dependencies: 301
-- Name: TABLE solicitud_modificacion_cotizacion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_modificacion_cotizacion TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.solicitud_modificacion_cotizacion TO ud_agora_admin;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_modificacion_cotizacion TO agora_role;
GRANT ALL ON TABLE agora.solicitud_modificacion_cotizacion TO desarrollooas;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO soportedacj;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO core_admin;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO consulta;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO soportehg;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO soporteadministrativa;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO soporteinversion;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_modificacion_cotizacion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.solicitud_modificacion_cotizacion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.solicitud_modificacion_cotizacion TO consultainv;


--
-- TOC entry 5553 (class 0 OID 0)
-- Dependencies: 302
-- Name: TABLE telefono; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.telefono TO soporteclaa;
GRANT SELECT ON TABLE agora.telefono TO soporte_parametros;
GRANT ALL ON TABLE agora.telefono TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.telefono TO agora_role;
GRANT SELECT ON TABLE agora.telefono TO consulta_udistrital;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.telefono TO ud_agora_admin;
GRANT SELECT ON TABLE agora.telefono TO core_admin;
GRANT SELECT ON TABLE agora.telefono TO soporteadministrativa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.telefono TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.telefono TO soporteinversion;
GRANT SELECT ON TABLE agora.telefono TO soportehg;
GRANT SELECT ON TABLE agora.telefono TO soportedacj;
GRANT SELECT ON TABLE agora.telefono TO consulta;
GRANT SELECT ON TABLE agora.telefono TO consulta_udistrital_agora;
GRANT SELECT ON TABLE agora.telefono TO soporte_cumplidos_dve;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.telefono TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.telefono TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.telefono TO consultainv;


--
-- TOC entry 5559 (class 0 OID 0)
-- Dependencies: 303
-- Name: TABLE tipo_condicion; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_condicion TO soporteclaa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_condicion TO agora_role;
GRANT SELECT ON TABLE agora.tipo_condicion TO soportedacj;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.tipo_condicion TO ud_agora_admin;
GRANT ALL ON TABLE agora.tipo_condicion TO desarrollooas;
GRANT SELECT ON TABLE agora.tipo_condicion TO soportehg;
GRANT SELECT ON TABLE agora.tipo_condicion TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.tipo_condicion TO consulta;
GRANT SELECT ON TABLE agora.tipo_condicion TO core_admin;
GRANT SELECT ON TABLE agora.tipo_condicion TO soporteinversion;
GRANT SELECT ON TABLE agora.tipo_condicion TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_condicion TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_condicion TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.tipo_condicion TO consultainv;


--
-- TOC entry 5567 (class 0 OID 0)
-- Dependencies: 304
-- Name: TABLE tipo_entidad; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT ON TABLE agora.tipo_entidad TO soportedacj;
GRANT ALL ON TABLE agora.tipo_entidad TO desarrollooas;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.tipo_entidad TO administrativa_app_rol;
GRANT SELECT ON TABLE agora.tipo_entidad TO soporteinversion;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.tipo_entidad TO ud_agora_admin;
GRANT SELECT ON TABLE agora.tipo_entidad TO wgestor_administrativa_rol;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_entidad TO soporteclaa;
GRANT SELECT ON TABLE agora.tipo_entidad TO consulta;
GRANT SELECT ON TABLE agora.tipo_entidad TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.tipo_entidad TO soporteadministrativa;
GRANT SELECT ON TABLE agora.tipo_entidad TO soportehg;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_entidad TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.tipo_entidad TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.tipo_entidad TO consultainv;


--
-- TOC entry 5569 (class 0 OID 0)
-- Dependencies: 305
-- Name: SEQUENCE tipo_entidad_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.tipo_entidad_id_seq TO "soporteDBAfhm";
GRANT ALL ON SEQUENCE agora.tipo_entidad_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.tipo_entidad_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5572 (class 0 OID 0)
-- Dependencies: 306
-- Name: TABLE unidad; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.unidad TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.unidad TO agora_role;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.unidad TO soporteclaa;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.unidad TO ud_agora_admin;
GRANT SELECT ON TABLE agora.unidad TO soportedacj;
GRANT SELECT ON TABLE agora.unidad TO soporteinversion;
GRANT SELECT ON TABLE agora.unidad TO consulta;
GRANT SELECT ON TABLE agora.unidad TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.unidad TO soporteadministrativa;
GRANT SELECT ON TABLE agora.unidad TO soportehg;
GRANT SELECT ON TABLE agora.unidad TO core_admin;
GRANT SELECT ON TABLE agora.unidad TO wgestor_administrativa_rol;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.unidad TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.unidad TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.unidad TO consultainv;


--
-- TOC entry 5573 (class 0 OID 0)
-- Dependencies: 307
-- Name: SEQUENCE validacion_ordenador_id_seq; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO rds_superuser;
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO "soporteDBAfhm";
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO "soporteDBAjfp";
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO "soporteDBAmab";
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO postgresadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO rdsadmin;
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO "soporteDBAoati";
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO wgestor_administrativa;
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO reportes_soportes_pago;
GRANT SELECT,USAGE ON SEQUENCE agora.validacion_ordenador_id_seq TO wgestor_administrativa_rol;
GRANT ALL ON SEQUENCE agora.validacion_ordenador_id_seq TO soportecl;
GRANT ALL ON SEQUENCE agora.validacion_ordenador_id_seq TO udistrital_agora_admin;


--
-- TOC entry 5578 (class 0 OID 0)
-- Dependencies: 308
-- Name: TABLE validacion_ordenador; Type: ACL; Schema: agora; Owner: agora_admin
--

GRANT ALL ON TABLE agora.validacion_ordenador TO desarrollooas;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.validacion_ordenador TO agora_role;
GRANT SELECT ON TABLE agora.validacion_ordenador TO soporte_cumplidos_dve;
GRANT SELECT ON TABLE agora.validacion_ordenador TO soporteadministrativa;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.validacion_ordenador TO soporteclaa;
GRANT SELECT ON TABLE agora.validacion_ordenador TO soportehg;
GRANT SELECT ON TABLE agora.validacion_ordenador TO consulta;
GRANT SELECT ON TABLE agora.validacion_ordenador TO soporteinversion;
GRANT SELECT,INSERT,UPDATE ON TABLE agora.validacion_ordenador TO ud_agora_admin;
GRANT SELECT ON TABLE agora.validacion_ordenador TO soportedacj;
GRANT SELECT ON TABLE agora.validacion_ordenador TO core_admin;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.validacion_ordenador TO soportecl;
GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE agora.validacion_ordenador TO udistrital_agora_admin;
GRANT SELECT ON TABLE agora.validacion_ordenador TO consultainv;


-- Completed on 2026-10-29 18:36:11 UTC

--
-- PostgreSQL database dump complete
--

\unrestrict Yo2sl3aNwitA69vNeKzf6bW61A5zpI1bHlbF7x8Q9Qf0fEGnIgMviYfW9RJeyKg

