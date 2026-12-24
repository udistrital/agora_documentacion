# Plan para definir y producir los endpoints del MID de Cotizaciones

## Objetivo

Producir un inventario aprobado de operaciones y contratos de negocio para
`agora_mid`, orquestando el CRUD de Cotizaciones y los servicios externos sin
confundir los formularios del cliente con endpoints uno-a-uno.

## Issues y documentos que deben gobernar el trabajo

### Requisitos y flujos

- [#83 — Implementación del MID](https://github.com/udistrital/agora_documentacion/issues/83):
  issue de destino; solicita aprobar el inventario antes de codificar.
- [#33 — Mockups y flujo](https://github.com/udistrital/agora_documentacion/issues/33):
  fuente de pantallas por rol. Comentarios de referencia:
  [S-01/S-02](https://github.com/udistrital/agora_documentacion/issues/33#issuecomment-6136871538),
  [S-03 a S-06](https://github.com/udistrital/agora_documentacion/issues/33#issuecomment-6159350918),
  [P-01 a P-08](https://github.com/udistrital/agora_documentacion/issues/33#issuecomment-6181840934),
  [S-07 a S-13 y O-01 a O-04](https://github.com/udistrital/agora_documentacion/issues/33#issuecomment-6206152897).
- [#34 — Reglas, estados, roles y permisos](https://github.com/udistrital/agora_documentacion/issues/34):
  fuente normativa para transiciones y autorización.
- [#44](https://github.com/udistrital/agora_documentacion/issues/44),
  [#51](https://github.com/udistrital/agora_documentacion/issues/51),
  [#56](https://github.com/udistrital/agora_documentacion/issues/56),
  [#62](https://github.com/udistrital/agora_documentacion/issues/62) y
  [#74](https://github.com/udistrital/agora_documentacion/issues/74):
  implementaciones de las vistas; sus comentarios indican que se apoyan en
  servicios simulados.

### Contratos y datos

- [#73 — Refinamiento del modelo](https://github.com/udistrital/agora_documentacion/issues/73):
  modelo, relaciones e historial aprobados; revisar en especial los comentarios
  de [cargue masivo y relaciones históricas](https://github.com/udistrital/agora_documentacion/issues/73#issuecomment-7278525862).
- [#78 — Implementación del CRUD](https://github.com/udistrital/agora_documentacion/issues/78):
  issue más reciente de CRUD; contrastar sus comentarios con DBML, SQL y
  Swagger de `cotizaciones_crud:swagger/`.
- [#41 — Parámetros](https://github.com/udistrital/agora_documentacion/issues/41):
  catálogos y códigos; parametría pertenece a su servicio propietario.
- [#49 — MID, primera fase](https://github.com/udistrital/agora_documentacion/issues/49):
  issue antigua, sigue abierta por error administrativo. Su cuerpo describe el
  repositorio `cotizaciones_mid`, que es el destino vigente desde el 11 de diciembre de 2026. Su alcance (borrador,
  lectura/listado, publicación y sugerencia de proveedores) es solo referencia.
  No es un compromiso de la primera historia. Su cuerpo no prueba que esos
  endpoints estén integrados: un comentario posterior
  ([#6563657020](https://github.com/udistrital/agora_documentacion/issues/49#issuecomment-6563657020))
  deja la integración E2E de Cotizaciones pendiente.
- [#50 — Consumo real desde el cliente](https://github.com/udistrital/agora_documentacion/issues/50):
  separa parámetros, terceros y operaciones que el cliente espera del MID.
  El [comentario de avance](https://github.com/udistrital/agora_documentacion/issues/50#issuecomment-6593817423)
  reporta parámetros y terceros consumidos, MID de Cotizaciones pendiente y
  datos de SICAPITAL todavía necesarios para completar el flujo. El avance es
  del PR [`gestion_personas_mf#24`](https://github.com/udistrital/gestion_personas_mf/pull/24),
  en `gestion_proveedores_cotizaciones_mf`, que es el MF de
  Cotizaciones. El cableado con el MID sigue pendiente. Ver el estado en
  [README](../README.md#estado-de-integración-en-el-mf-de-cotizaciones).
- [#52 — Estabilización del núcleo](https://github.com/udistrital/agora_documentacion/issues/52):
  antecedente de reutilización del núcleo común de `agora_mid`.

## Inventario candidato para refinamiento

Los nombres y verbos siguientes son **operaciones de negocio candidatas**, no
una propuesta de rutas aprobadas. Acordar método, ruta, DTO y códigos después
de confirmar la matriz con el cliente, CRUD y equipo funcional.

### Fases visibles en las pantallas

- **Solicitante:** S-01 listado; S-02 asistente de siete pasos (necesidad y
  presupuesto, datos generales/cronograma, ítems, pagos, proveedores objetivo,
  documentos, revisión); S-03 detalle; S-04 edición; S-05 cancelación; S-06
  foro; S-07 tablero de oferentes; S-08 modificaciones; S-09 comparador; S-10
  detalle de proveedor/oferta; S-11 decisión; S-12 subsanación; S-13 estudios
  de mercado y búsqueda/invitación.
- **Proveedor:** P-01 bandeja; P-02 detalle de solicitud; P-03 observaciones;
  P-04 respuesta; P-05 actualizar respuesta tras modificación; P-06 consultar
  su cotización; P-07 consultar resultado; P-08 responder subsanación.
- **Ordenador del Gasto:** O-01 bandeja de validación; O-02 consulta de
  decisión/oferta; O-03 aprobar/rechazar; O-04 resolver modificación.

Los comentarios de cierre de #51, #56, #62 y #74 describen estas vistas con
servicios simulados. Por eso el inventario de APIs debe capturar acciones y
reglas, pero no asumir que ya existe un contrato ni que cada pantalla es una
operación independiente.

| Grupo | Operación de negocio | Persistencia principal posible | Dependencias/validaciones |
|---|---|---|---|
| Solicitud | Crear/guardar borrador | `mst_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion`, `hist_det_solicitud_cotizacion`, `rel_hist_mst_det_solicitud_cotizacion`, `forma_pago`, actividades, núcleos y especificaciones | Parámetros (enriquecimiento), terceros, OIKOS. Necesidad y catálogos los entrega el MF. Validar IDs y campos obligatorios. Ver [historia 1](../historia_1/payloads.md). |
| Solicitud | Actualizar borrador o proponer modificación | Mismas tablas de solicitud e históricos; `hist_mst_solicitud_cotizacion_estado_hist` para la transición | Diferenciar borrador editable de solicitud publicada; preservar campos omitidos e historial. Desde el 24 de diciembre, `PUT /v1/solicitud/{id}` también actualiza una versión activa no vigente en `MODIFICANDO_SOL_COT` conservando `EstadoId` y `RegistroActual`; la versión vigente en `MODIFICANDO_SOL_COT` responde `409` |
| Solicitud | Abrir modificación (#107, implementada el 21 de diciembre; estado actualizado el 24 de diciembre) | `POST /v1/solicitud/modificar/{idMst}` crea `hist_mst_solicitud_cotizacion` con `RegistroActual=false` y `anterior_id` de la vigente; copia `hist_mst_solicitud_cotizacion_estado_hist` y `rel_hist_mst_det_solicitud_cotizacion`. Desde el 24 de diciembre la versión y su historial se crean en `MODIFICANDO_SOL_COT` (antes `BORRADOR_COT`) | Solo si la vigente no está en Borrador; una sola modificación abierta a la vez (activa no vigente en `MODIFICANDO_SOL_COT` o `EN_REVISION_ORD_COT` desde el 24 de diciembre; con más de una, `409` de integridad); compensación por borrado lógico si falla la copia. Editar un ítem compartido crea una copia `REGISTRO_MANUAL`; alta, edición y eliminación de ítems aceptan la versión activa no vigente en `MODIFICANDO_SOL_COT`, y eliminar inactiva solo la relación. El cargue masivo rechaza `RegistroActual=false`. Ver [decisiones y verificaciones del 21 de diciembre](../README.md). |
| Solicitud | Listar versiones de solicitud (#107, implementada en el MID el 24 de diciembre) | `GET /v1/solicitudes-cotizacion/listado-versiones` en Cotizaciones CRUD; el MID adapta las filas al modelo público del listado | El MID usa este endpoint especializado para seleccionar, filtrar, contar y paginar versiones. El contrato y los dos modos se detallan abajo; la integración en el MID quedó implementada y verificada, con detalle en `commentarios/verificacion/verificacion_24-12-2026-02.md`. |
| Solicitud | Consultar detalle | Snapshots, detalles/relaciones, estados, pagos, segmentación, documentos e invitaciones | Expandir datos del servicio dueño; autorización por rol/dependencia. La ruta del editor del MF queda fuera del plan de listado #107. |
| Publicación | Enviar/invitar proveedores (**fuera de alcance, 1 de diciembre**) | Snapshot/estado, `rel_solicitud_cotizacion_proveedor`, `notificacion` | Lógica particular de proveedores; se retoma después |
| Proveedores objetivo | Captura CIIU/SNIES (**en alcance**). Sugerir y confirmar elegibles (**fuera de alcance**) | Lectura de actividades/núcleos de solicitud | Sin sugerencia ni lista de proveedores; no inventar IDs |
| Oferta | Registrar/actualizar respuesta del proveedor | `mst_cotizacion`, `hist_mst_cotizacion` (con `estado_id`, catálogo externo), `hist_det_cotizacion`, `rel_hist_mst_det_cotizacion` y `hist_mst_cotizacion_estado_hist` para las transiciones de estado (CRUD del 19 de diciembre) | Autorización del proveedor, versionado, cierre, IVA/documentos y no exponer ofertas ajenas |
| Foro | Registrar observación y respuesta | `solicitud_cotizacion_observacion_proveedor`, `solicitud_cotizacion_observacion_proveedor_respuesta` | Plazo, relación invitación-proveedor y visibilidad por rol |
| Evaluación | Consultar tablero/comparativo/detalle | Historial de ofertas y relación de proveedores | Filtrar datos visibles; cómputos y ordenamiento deben seguir reglas aprobadas |
| Decisión | Registrar selección/justificación | `decision_solicitante`, `hist_mst_solicitud_cotizacion_estado_hist`, `notificacion` | Una sola decisión pendiente; validar cierre, presupuesto y resultado |
| Validación | Aprobar/rechazar decisión | `validacion_ordenador`, estado histórico y notificación | Rol/asignación del ordenador; impedir doble resolución; conservar trazabilidad |
| Cargue masivo (#110) | `POST /v1/solicitud/detalle/cargue-masivo/{id}` recibe el archivo en base64, lee la plantilla de una hoja en el MID (encabezado localizado por nombre de columna) y crea los ítems de la versión en Borrador, en la misma petición. Registra el resultado en `cargue_masivo`. Sin serverless ni endpoint de fila (decisión del 16 de diciembre). | `hist_det_solicitud_cotizacion`, `rel_hist_mst_det_solicitud_cotizacion`, `cargue_masivo`, Parámetros (`U_COMERCIO`, `TIP_NEC_COT`) | `Nombre` libre no nulo, sin validación de catálogo. `Tipo` y `Unidad` por nombre en Parámetros, sin distinguir mayúsculas ni tildes, y sin espacios (decisiones del 16 de diciembre). Una versión con `RegistroActual=false` responde `409` y no lee el archivo ni crea ítems. Tope de filas por medir. |
| Extensiones | Subsanación, estudios de mercado y gestión completa de modificaciones | **Sin tabla dedicada identificada en el DBML actual** | Acordar exclusión, CRUD/servicio dueño o cambio de modelo antes de comprometer endpoints |

### Contrato del listado de versiones (#107)

**Integración en el MID implementada el 24 de diciembre de 2026.** El cambio `cotizaciones_mid:openspec/changes/archive/2026-12-24-listado-versiones-solicitud-cotizacion/` integró este contrato en los endpoints de solicitante y encargado: sin `estados`, el MID resuelve `MODIFICANDO_SOL_COT` y `EN_REVISION_ORD_COT` desde Parámetros y llama al CRUD en modo `prioritaria`; con `estados`, envía los IDs numéricos sin reinterpretarlos y no aplica selección ni fallback. El MID valida las entradas antes de llamar al CRUD (`400` para listas vacías, no numéricas o IDs no positivos, e IDs fuera de 32 bits o vigencias fuera de 1–32767), ignora el parámetro legado `estado`, adapta las filas al modelo público conservando `Total`, página y tamaño, y traduce el conflicto `409` de integridad del CRUD a su error público `502`. Las pruebas y la verificación en vivo están en `commentarios/verificacion/verificacion_24-12-2026-02.md`; el comportamiento de negocio queda en `cotizaciones_mid:openspec/specs/solicitud-cotizacion/`.

Las rutas públicas del MID se mantienen:
`GET /v1/solicitudes-cotizacion/solicitante/{terceroId}` y
`GET /v1/solicitudes-cotizacion/encargado/{terceroId}`. El MID debe consultar
Cotizaciones CRUD por la misma ruta especializada en ambos casos:
`GET /v1/solicitudes-cotizacion/listado-versiones`. No debe pedir el catálogo
completo al GET genérico de `hist_mst_solicitud_cotizacion` ni seleccionar,
deduplicar o paginar las versiones en memoria.

El MID pasa al CRUD parámetros explícitos; los valores no se convierten en una
expresión `query`:

| Parámetro CRUD | Uso desde el MID |
|---|---|
| `modo` | `prioritaria` cuando no se especifican estados; `estados` cuando el cliente envía `estados`. |
| `visibilidad`, `terceroId` | `solicitante` y el creador del maestro, o `encargado` y el ordenador de gasto, según la ruta pública y el tercero autenticado. |
| `estadoModificandoId`, `estadoRevisionId` | Solo en `prioritaria`; el MID resuelve `MODIFICANDO_SOL_COT` y `EN_REVISION_ORD_COT` por código mediante Parámetros. |
| `estados` | Solo en modo `estados`; el MID pasa sin reinterpretación los IDs numéricos positivos separados por barra vertical. No requiere resolver cada ID contra el catálogo. |
| `vigencia`, `unidadEjecutoraId`, `tipoBienServicioId`, `busqueda` | Filtros opcionales del listado. El MID resuelve el tipo de clasificación por código y pasa su ID al CRUD. |
| `pagina`, `tamanio` | Página base 0 y tamaño de página; el CRUD aplica orden `Id desc`, filtros y paginación al conjunto final. |

En modo `prioritaria`, el CRUD elige como máximo una versión activa por
solicitud: modificación, revisión y luego `RegistroActual=true`. Una
inconsistencia con varias versiones activas en los estados prioritarios
responde `409`; el MID debe traducirla a su error público de integridad, no
devolver una lista parcial.

En modo `estados`, el CRUD devuelve todas las versiones activas coincidentes.
No se deduplica por maestro ni se agrega la versión actual como fallback; puede
haber varias versiones de una solicitud. Por ello, `Total` y la paginación
cuentan versiones, no solicitudes. El parámetro legado singular `estado` del
MID deja de filtrar; un ID de `estados` válido sin coincidencias produce una
lista vacía con `200`.

El CRUD mantiene su GET genérico de versiones sin cambios. La ruta de
navegación del editor del MF tampoco forma parte del cambio #107; sus pendientes
se registran en el plan separado de modificación de solicitud.

### Alcance mínimo derivado de #49/#50

La primera entrega que se puede proponer para aprobación es:

1. `Crear borrador`: recibir necesidad, datos generales, cronograma, ítems,
   pago, proveedores objetivo y documentos; persistir una solicitud con su
   versión e IDs relacionados.
2. `Actualizar borrador`: actualizar la misma solicitud, distinguiendo campo
   omitido, vacío y `null`.
3. `Consultar detalle`: devolver una solicitud ensamblada desde sus recursos
   CRUD y catálogos/terceros expandidos que el contrato permita.
4. `Listar solicitudes`: filtros, orden y paginación; la issue #49 menciona
   vigencia, estado, dependencia y responsable.
5. `Sugerir/confirmar proveedores` (**fuera de alcance, 1 de diciembre**).
6. `Publicar/enviar` (**fuera de alcance, 1 de diciembre**).

Este alcance deriva de la issue #49 y de lo que el cliente pide en #50. No se
debe declarar implementado por el hecho de que #49 marque subtareas como hechas:
el [comentario #6563657020](https://github.com/udistrital/agora_documentacion/issues/49#issuecomment-6563657020)
dejó la integración E2E de Cotizaciones pendiente.

### Dependencias externas conocidas

| Dato/flujo | Servicio dueño o referencia | Implicación para el endpoint |
|---|---|---|
| Catálogos de estado, tipo de necesidad, forma de pago y requisitos documentales | `parametros`. El MF los lee; el MID solo los consulta para enriquecer campos. Ver [#50](https://github.com/udistrital/agora_documentacion/issues/50#issuecomment-6463384710) y [#41](https://github.com/udistrital/agora_documentacion/issues/41). | El MID no entrega catálogos al MF. No codificar IDs de ambiente en el MID. |
| CIIU y UNSPSC | CIIU en `parametros`; UNSPSC en el catálogo externo consumido por Registro de Proveedores | Definir si el MID solo valida/pasa IDs o si debe resolver datos expandidos. |
| SNIES / núcleos básicos y unidad de medida | Catálogos del esquema `parametros`; la issue #50 reporta las inserciones | Usar los códigos/IDs insertados y no confundir área SNIES con núcleo básico. Verificar los datos en el ambiente de destino. |
| Responsable, supervisor, proveedor/tercero | `terceros` y CRUD/MID dueño de proveedores | Mantener solo referencias/IDs necesarios; no duplicar persona dentro del CRUD de Cotizaciones. |
| Dependencia/unidad ejecutora | Catálogo común de OIKOS (tabla de ids de dependencias) | Decisión del 2 de diciembre: los ids de dependencia provienen de ese catálogo común de OIKOS. |
| Necesidad, CDP y presupuesto | SICAPITAL, leído por el MF | El MF lee SICAPITAL y entrega los datos de necesidad al MID en creación y actualización. El CDP no se persiste en el CRUD. El `tipo_necesidad` viene de SICAPITAL como agrupador de necesidades. |
| Soportes y documentos | Servicio externo `gestor_documental` | Decisión del 2 de diciembre (cambios de CRUD acordados, pendientes): tabla `documento` en el CRUD con los UUID/enlaces y tabla de rompimiento hacia solicitudes/cotizaciones; los metadatos viven en `gestor_documental`, dueño del UUID. Tabla `documentos_requeridos` asociada a `mst_solicitud_cotizacion`, con bandera obligatorio/complementario y descripción. |

El mapeo reportado por el cliente asocia Unidad ejecutora y Estado de solicitud
con `COTIZACIONES → EST_SOL_COT`; CIIU con `CIIU`; Medio de pago con `MPA`;
Tipo de forma de pago y Tipo de contrato con `TIP_FOR_PAG_COT`;
Clasificación con `COTIZACIONES → CLAS_REQ_DOC_COT`; y Tipo de cotización con
`COTIZACIONES → TIP_NEC_COT`. La issue también indica que CIIU, MPA y
`TIP_FOR_PAG_COT` se consultan sin filtrar por título ni código de abreviación.
Como Unidad ejecutora/Estado comparten clasificación y Tipo de contrato/forma
de pago comparten código, confirmar con el dueño de `parametros` que esos
mapeos sean intencionales antes de fijarlos en un nuevo contrato.

El comentario más reciente de [#50](https://github.com/udistrital/agora_documentacion/issues/50#issuecomment-6593817423)
reporta que el cliente ya consume Parámetros y Terceros; deja pendientes el
cableado del MID de Cotizaciones y la información SICAPITAL (número de
necesidad, dependencias y vigencia). Por eso el MID no debe suponerse
implementado aunque el cliente ya haya sustituido algunos mocks.

## Contrato de cada operación: datos que faltan por decidir

Para cada fila del inventario, completar una ficha con:

| Campo de ficha | Pregunta que debe quedar respondida |
|---|---|
| Actor/rol | ¿Solicitante, proveedor, ordenador u otro servicio? ¿Cómo se determina desde el token y el recurso? |
| Identidad | ¿Qué ID recibe el endpoint? ¿Pertenece a solicitud, snapshot, proveedor, invitación, oferta o ítem? |
| Payload | ¿Qué campos exige el flujo y cuáles los calcula el MID? ¿Cómo distingue omitido/vacío/null? |
| Propietario de datos | ¿Cotizaciones CRUD, parámetros, terceros, proveedores, OIKOS, SICAPITAL o gestor documental? |
| Secuencia | ¿Qué lecturas deben ocurrir antes de escribir y en qué orden se propagan IDs? |
| Persistencia | ¿Qué tablas toca y qué histórico/relación crea? ¿Qué pasa si una dependencia falla en medio? |
| Transición | Estado anterior, estado nuevo, quién puede ejecutarla, justificación y efectos en otras pantallas. |
| Resultado | Envelope, IDs nuevos/reutilizados, HTTP status, respuesta parcial, reintento y lectura posterior. |
| Seguridad | Datos visibles por rol, propietario y proveedor; qué campos se filtran o nunca se devuelven. |

## Pasos de trabajo y puertas de salida

1. **Fijar repositorio y baseline.** Registrar en #83 que el destino es
   `udistrital/cotizaciones_mid`; confirmar la versión de
   `cotizaciones_crud` cuyo OpenAPI se usará.
2. **Crear matriz de trazabilidad.** Por cada operación, anotar pantalla/rol,
   regla de negocio, método+ruta propuesta, DTO, tablas escritas/leídas,
   servicio propietario de cada ID, transición, error y política de reintento.
   No pasar a implementación con campos o tablas “por inferir”.
3. **Resolver brechas.** Revisar con DBA/Funcionamiento: persistencia de
   subsanaciones/estudios/modificaciones y correlación de notificaciones. La
   reunión del 2 de diciembre resolvió la auditoría (`TerceroId` en la raíz),
   los IDs externos (dependencias desde el catálogo de OIKOS) y la semántica de
   `forma_pago` (plan completo desde el inicio, validación de 100 %); ver
   [modelo](modelo-y-alcance.md) y [README](../README.md#decisiones-de-la-reunión-del-2-de-diciembre).
4. **Aprobar contrato OpenAPI.** Definir el envoltorio MID, IDs devueltos,
   códigos para alta/actualización y errores de dependencias, paginación,
   tratamiento de omitido/vacío/null, idempotencia y autorización.
5. **Implementar por verticales.** Empezar por la fase de solicitud/publicación
   de #49 (borrador, consulta/listado, publicación); luego añadir ofertas,
   foro, evaluación y validación solo con reglas y persistencia confirmadas.
6. **Probar en entorno aislado.** Reutilizar el enfoque de #66: CRUDs y bases
   locales, datos sintéticos, escritura aislada, lectura posterior y
   verificación de relaciones en BD. Añadir fallos de cada dependencia,
   reintentos, payloads parciales y protección contra escrituras duplicadas.
7. **Cerrar documentación.** Actualizar OpenSpec, Swagger, README y #83 con
   resultados reales, endpoints efectivamente usados, riesgos y pendientes.

### Criterio para dividir las entregas

- **Primero (8 puntos, unos tres días):** solicitud en borrador: crear, actualizar,
  listar y consultar detalle.
- **Siguiente historia:** publicación/envío y sugerencia/confirmación de proveedores.
  Su estimación se hará aparte; no entra en los 8 puntos.
- **Después:** recepción/versionado de ofertas y foro.
- **Luego:** comparativo, decisión del solicitante y validación del ordenador.
- **Bloqueado por modelo/reglas:** subsanación, estudios de mercado y
  modificaciones completas mientras no se confirme su persistencia y sus
  transiciones.

Una operación puede combinar varias escrituras CRUD. Su contrato debe exponer
el flujo de negocio agregado y no obligar al MF a coordinar directamente tablas
o dependencias internas.

## Invariantes de contrato recomendadas

- Un GET fallido nunca se interpreta como “registro inexistente” para decidir
  crear; primero se verifica que la consulta fue exitosa.
- Propagar solo IDs obtenidos de respuestas confirmadas; no aceptar `0`,
  inventar relaciones ni confundir IDs de catálogos con IDs de entidades.
- Como el MID coordina varios CRUDs, no declarar éxito completo ante una
  escritura parcial. Documentar si el contrato usa respuesta parcial,
  reconciliación/compensación o reanudación; no asumir una transacción
  distribuida ni reintentar automáticamente una escritura confirmada.
- La respuesta debe identificar los registros creados/reutilizados y el estado
  de cada etapa; validar cómo se alinea el patrón 200/201 de #79 con el
  contrato de Cotizaciones.
- Las consultas de oferta y decisión deben respetar la separación de datos
  por proveedor/rol, incluso si el CRUD expone recursos genéricos.

## Riesgos que deben quedar visibles

- La [issue #83](https://github.com/udistrital/agora_documentacion/issues/83)
  sigue con el inventario sin aprobar.
- La [issue #78](https://github.com/udistrital/agora_documentacion/issues/78)
  permanece abierta; su último comentario cambia el tratamiento de
  `UsuarioCreacionId` en PUT.
- Los mockups cubren más flujos que el modelo CRUD actual: no traducir S-12,
  S-13 u O-04 a persistencia sin resolver la brecha de tablas.
- El estado de una issue o sus subtareas no prueba que exista integración
  E2E; revisar siempre comentarios, PRs y evidencia de lectura posterior.
