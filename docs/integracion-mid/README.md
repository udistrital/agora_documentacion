# Cotizaciones MID: plan de conocimiento

Fecha de corte de la revisión: **30 de noviembre de 2026**.

El objetivo de este documento es preparar el inventario y los contratos de los
nuevos endpoints de Cotizaciones. Se revisaron las issues y sus comentarios
recientes; los comentarios de implementación y las fuentes de código se
consideran evidencia más fuerte que el estado de una casilla o de la issue.

**Destino de trabajo:** el MID de Cotizaciones es `cotizaciones_mid`. Cotizaciones tiene su propio MID,
separado de `agora_mid`. Esta decisión es posterior a #49 y se confirmó el 11 de diciembre de 2026. La [issue #83](https://github.com/udistrital/agora_documentacion/issues/83)
todavía dice que debe confirmarse el repositorio y debe actualizarse para
reflejar esta decisión.

**Convención de referencias.** Las rutas de código se escriben como `repositorio:ruta`.
El repositorio es `https://github.com/udistrital/<repositorio>` y la ruta es relativa a su raíz.
Por ejemplo, `agora_mid:openspec/specs/registro-proveedor-natural/spec.md`. Este documento no usa rutas del disco local.

## Resumen ejecutivo para quien retome el trabajo

El cliente ya tiene la mayor parte de los recorridos de Cotizaciones, pero los
comentarios de entrega dicen que operan con servicios/datos simulados. El
trabajo del MID es convertir esos recorridos en operaciones de negocio que
orquesten el CRUD y las dependencias externas; no consiste en crear un endpoint
por cada pantalla.

La primera fase documentada en [#49](https://github.com/udistrital/agora_documentacion/issues/49)
se centra en crear/actualizar borradores, leer/listar solicitudes, sugerir
proveedores y publicar/enviar invitaciones. Es una issue antigua: sigue abierta por un
error administrativo y su cuerpo menciona `cotizaciones_mid`, que es el destino vigente desde el 11 de diciembre de 2026.
Sus comentarios más tardíos no
demuestran que el flujo E2E de Cotizaciones esté terminado: el
[comentario #6563657020](https://github.com/udistrital/agora_documentacion/issues/49#issuecomment-6563657020)
deja esa integración para otro sprint. La [#83](https://github.com/udistrital/agora_documentacion/issues/83)
es el siguiente alcance de orquestación, pero su inventario todavía debe
aprobarse.

El modelo físico revisado tiene 24 tablas de Cotizaciones, 143 campos y 30
referencias (el 19 de diciembre; antes eran 20 tablas, 122 campos y 21 referencias). Cubre solicitud/versiones, ítems, invitaciones, ofertas,
observaciones, decisiones y validación. No se encontraron tablas dedicadas a
estudios de mercado, subsanaciones o modificaciones completas. Antes de
planear esos endpoints, debe decidirse con el equipo si quedan fuera, se
representan en otro servicio o requieren ampliar el CRUD.

### Situación de las issues de interfaz

| Issue | Estado de GitHub | Evidencia útil en comentarios |
|---|---|---|
| [#33](https://github.com/udistrital/agora_documentacion/issues/33) | Cerrada | Mockups para S/P/O y propuesta de estructura. |
| [#44](https://github.com/udistrital/agora_documentacion/issues/44) | Cerrada | Primer flujo solicitante; capa mock reemplazable. |
| [#51](https://github.com/udistrital/agora_documentacion/issues/51) | Abierta | [Comentario de cierre](https://github.com/udistrital/agora_documentacion/issues/51#issuecomment-6512465917) reporta S-04–S-06, S-08, P-01–P-04 con datos mock. |
| [#56](https://github.com/udistrital/agora_documentacion/issues/56) | Abierta | [Comentario de cierre](https://github.com/udistrital/agora_documentacion/issues/56#issuecomment-6687630314) reporta S-07/S-09/S-10, todavía con datos simulados. |
| [#62](https://github.com/udistrital/agora_documentacion/issues/62) | Cerrada | [Entrega](https://github.com/udistrital/agora_documentacion/issues/62#issuecomment-6842688240) cubre S-11–S-13 y P-05–P-08; comentario indica integración de cambios. |
| [#74](https://github.com/udistrital/agora_documentacion/issues/74) | Cerrada | [Cierre](https://github.com/udistrital/agora_documentacion/issues/74#issuecomment-6997133307) reporta O-01–O-04 con mocks y deja pendiente reemplazarlos por servicios reales. |

Estos estados son contexto, no verificación de contratos. Para detalles por
pantalla y los criterios que todavía requieren definición, consultar el plan
de endpoints.

### Estado de integración en el MF de Cotizaciones

- [`SolicitudesService`](https://github.com/udistrital/gestion_proveedores_cotizaciones_mf) (`gestion_proveedores_cotizaciones_mf:src/app/modules/cotizaciones/services/solicitudes.service.ts`)
  es una abstracción cuya documentación dice que el módulo está enlazado a una
  implementación simulada y que se reemplazaría por `SolicitudesServiceHttp`
  cuando exista el backend.
- Las llamadas HTTP de Cotizaciones encontradas en el MF consultan
  dependencias de OIKOS
  (`gestion_proveedores_cotizaciones_mf:src/app/modules/cotizaciones/services/dependencias.service.ts`)
  y festivos de la API pública Nager.Date
  (`gestion_proveedores_cotizaciones_mf:src/app/modules/cotizaciones/services/calendario.service.ts`).
  No se encontró una llamada a un endpoint de negocio del MID de Cotizaciones.
- Además, el cruce de SICAPITAL en `sicapital.service.ts` es simulado y no hace llamadas HTTP.
  Decisión del 1 de diciembre: lo lee el MF y entrega los datos al MID. Ver
  [historia 1](historia_1/payloads.md).
- El último comentario de [#50](https://github.com/udistrital/agora_documentacion/issues/50#issuecomment-6593817423)
  reporta consumo de Parámetros y Terceros en el PR
  [`gestion_personas_mf#24`](https://github.com/udistrital/gestion_personas_mf/pull/24),
  Ese repositorio forma parte de `gestion_proveedores_cotizaciones_mf`, el MF de Cotizaciones.
  El cableado con el MID de Cotizaciones sigue pendiente según el mismo comentario.

### Decisiones que el siguiente agente debe preservar

- Los formularios describen requisitos de negocio; no equivalen a rutas HTTP.
- La capa del cliente fue diseñada para ser intercambiable entre mocks y
  servicios reales. El MID debe concentrar composición, validación y cambios
  de estado.
- El CRUD expone recursos genéricos; la API MID debe presentar operaciones de
  negocio y no obligar al cliente a escribir tablas una por una.
- El snapshot histórico es central para conservar versiones de solicitudes y
  ofertas; no actualizar filas históricas como si fueran borradores vigentes.
- Subsanaciones, estudios de mercado y modificaciones completas no tienen
  tablas dedicadas en el DBML revisado: resolver la persistencia antes de
  incluirlas en un contrato.
- Los reportes E2E de proveedores son un patrón, no prueba de que los flujos
  E2E de Cotizaciones estén implementados.

## Hallazgos verificados (2 de diciembre)

Detalle en `historia_1/spec_study.md`, sección 9.

- El `PUT` del CRUD de cotizaciones reemplaza el registro completo. Un campo opcional omitido queda en `NULL`. El MID debe leer, fusionar y enviar el objeto completo.
- El CRUD no tiene `PATCH`.
- El filtro del listado admite texto parcial con `__icontains`, `__contains` y `__startswith`. Sin operador, el filtro es exacto.
- Desde el 4 de diciembre (cambio pendiente de despliegue), `__in`, `__contains` e `__icontains` aceptan varios valores separados por `|`. `\|` es un `|` literal. Las condiciones de distintas claves se combinan con AND.
- Un campo de filtro inexistente devuelve `400` en JSON desde el 4 de diciembre. Antes devolvía `500` con HTML. El CRUD valida el campo antes de consultar la base.
- Proveedores ya usa el patrón de copiar el registro leído con `clonarPayload` antes del `PUT`.

### Cambios del CRUD de cotizaciones (4 y 5 de diciembre)

- Se alinearon modelos, controladores, rutas y pruebas con `agora_cotizaciones.sql` (23 tablas). Detalle en `commentarios/comment_05-12-2026.md`.
- `UsuarioCreacionId` y `UsuarioModificacionId` son opcionales. El PUT no cambia `UsuarioCreacionId` cuando ya tiene valor, y conserva `Activo` y `UsuarioModificacionId` si el cuerpo no los envía.
- La paginación inválida responde 400. `limit=0` significa sin límite.
- Los filtros validan el campo y responden 400 si no existe. `Id__in`, `__contains` e `__icontains` aceptan varios valores separados por `|`.
- Verificación en vivo registrada en `commentarios/verificacion/verificacion_04-12-2026.md`, sección 7.
- Filtro por bien o servicio (decisión del 9 de diciembre): el endpoint `por-tipo` del CRUD se descarta. El MID escribe la clasificación de la solicitud en `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id` (8213 bien, 8214 servicio, 8215 mixta, NULL sin detalles) y el MF filtra con la consulta del maestro a través del MID. Los detalles solo aceptan 8213 u 8214. Detalle en `plan.md`, sección 3.1.
- Plan de las correcciones: `plans/issue-90/correcciones-crud-cotizaciones/tasks.md`.

### Cambios del CRUD de personas (7 de diciembre)

- Los comportamientos corregidos en cotizaciones se aplicaron también a `gestion_personas_crud` (esquema `proveedores`, 12 tablas), con los scripts `corregir_auditoria`, `corregir_paginacion` y `corregir_filtros`. Plan ejecutado: `plans/issue-90/traer-auditoria-paginacion-filtros-personas/`.
- Verificación en vivo, sin pasar por `agora_mid`: `commentarios/verificacion/verificacion_07-12-2026.md`. Las pruebas de integración pasan con 233 casos.
- En personas, el PUT también conserva `UsuarioCreacionId` cuando ya tiene valor, y responde 200 sin cambiarlo.

### Exploración del listado de solicitudes (3 de diciembre)

- Contrato de listado en `historia_1/payloads.md`, §4.3: rutas por solicitante y encargado, parámetros, reglas, respuesta y decisiones tomadas.
- Contrato de listado en `historia_1/payloads.md`, §4.3: rutas por solicitante y encargado, parámetros, reglas, respuesta y decisiones tomadas.
- Bloqueante abierto: búsqueda libre.
  - **Búsqueda libre.** El CRUD no tiene OR, y `__in` acepta un solo valor (`Titulo__icontains:verif|hola` devuelve 0). *Actualización del 4 de diciembre:* `|` ya es OR dentro de un mismo campo; el OR entre campos distintos sigue sin existir.
- Resuelto el 9 de diciembre: filtro por bien o servicio. El MID escribe la clasificación (8213, 8214 u 8215) en `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id` y el MF filtra por ese campo. El endpoint `por-tipo` se descartó el 9 de diciembre porque `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id` (antes `tipo_necesidad_id`, por un error de migración) puede guardar la clasificación de la solicitud (8213, 8214 u 8215).
- Decisiones tomadas: rutas B (`/v1/solicitudes-cotizacion/solicitante|encargado/:terceroId`), sin verificación de identidad por ahora, `plan_accion` como texto en el contrato, y `TerceroId` obligatorio en POST y PUT.

### Cliente de cotizaciones en el MID (3 de diciembre)

- Implementado en `agora_mid:services/cotizaciones.go`: `GetAllCotizaciones`, `GetOneCotizaciones`, `PostCotizaciones` y `PutCotizaciones`. Host `CotizacionesCrudHost`, expandido desde `COTIZACIONES_CRUD_SERVICE`. Reutiliza `http_utils.go`.
- Pruebas: 165 pruebas de `services` pasan con `go test ./services/...`, `go vet` y `go build ./...` pasan, y `openspec validate --strict` pasa.
- Verificación en vivo contra el CRUD en `localhost:8085` y la base `cotizaciones_db`. Detalle en `commentarios/verificacion/verificacion_03-12-2026.md`.
- Se corrigió una fuga de filtros en el log de transporte (`registrarLogs` en `http_utils.go`). Como la utilidad es compartida, la corrección aplica también a terceros y proveedores.
- El `PUT` acepta cambiar `UsuarioCreacionId` (de 7 a 99 en la prueba). La capa de negocio debe conservarlo. *Actualización del 4 de diciembre:* si el registro ya tiene `UsuarioCreacionId`, el PUT lo ignora y responde 200 (verificado en `commentarios/verificacion/verificacion_04-12-2026.md`, sección 7).
- Limitación: la verificación de parámetros (`localhost:8083`) usó servidores `httptest`, porque el CRUD de parámetros no estaba levantado.

### Cliente del CRUD y parámetros (2 de diciembre)

- El cliente de cotizaciones se diseña como gemelo del service de proveedores (`agora_mid:services/gestion_proveedores.go`): `GetAll`, `GetOne`, `Post` y `Put` genéricos sobre los recursos `/v1/<recurso>/`, reutilizando las utilidades compartidas de `agora_mid:services/http_utils.go`. Host propio `CotizacionesCrudHost` (variable `COTIZACIONES_CRUD_SERVICE`). Actualiza con `PUT`, no `PATCH`.
- `parametros-crud-cliente` **no** es un cliente HTTP genérico gemelo de `terceros-crud-cliente`. Documenta el `ParametrosService` ya existente (`agora_mid:services/parametros.go`): lectura de catálogos para validar existencia y vigencia, resolución por código y tipo con desambiguación por menor Id, distinción entre `404` (ausencia) y error de dependencia (fallo), y caché con vencimiento. Es solo lectura.
- La clave de configuración de parámetros ya está resuelta y no es una duda abierta: `PARAMETROS_CRUD_SERVICE` → `conf/app.conf` → `config.Load` → `urls["parametros"]` → inyección en `NewParametrosService` (`agora_mid:main.go`). El `ParametrosService` recibe la URL base inyectada; no lee una clave de configuración. La forma `ParamtrosCrudHost` es una errata en `conf/app.conf` y en los cambios activos de proveedores; las specs publicadas ya usan `PARAMETROS_CRUD_SERVICE`.
- Antes de este cambio no existía una especificación del consumo de parámetros: el comportamiento aparecía disperso como requisito dentro de las specs de caracterización. La nueva capacidad `parametros-crud-cliente` consolida ese comportamiento sin modificar las specs de caracterización.
- El cambio de OpenSpec `cotizaciones-cliente-crud` está implementado, verificado y archivado en `agora_mid:openspec/changes/archive/2026-12-03-cotizaciones-cliente-crud/` (proposal, specs, design y tasks). Sus specs se publicaron en `agora_mid:openspec/specs/cotizaciones-crud-cliente/` y `agora_mid:openspec/specs/parametros-crud-cliente/`. El código está en los commits `94f0ced`, `c19b4f6` y `8a30f61` de `agora_mid`.
- **Identidad del usuario (duda 8, cerrada el 2 de diciembre):** el MF incluye el `terceroId` en el cuerpo de la petición, como en proveedores. El MID lo usa como actor de auditoría (`UsuarioCreacionId` y `UsuarioModificacionId` en el alta; solo `UsuarioModificacionId` en la actualización), que viaja en el cuerpo. No toma la identidad de sesión ni de token. *Corrección del 14 de diciembre:* la implementación del MF envía `persona_id`, no `terceroId`. Ver la sección del 14 de diciembre.
- **Idempotencia de la creación (reencuadrada el 2 de diciembre):** la creación es por pasos y el id confirma la existencia. La raíz `mst_solicitud_cotizacion` se crea primero y aislada; el histórico `hist_mst_solicitud_cotizacion` después, colgando de ese id. En ambos POST, el éxito devuelve el id y el fallo no deja estado parcial, así que reintentar es inocuo y no se necesita clave de idempotencia ni preflight. Dos borradores de contenido idéntico son legítimos: el contenido no es clave. Queda abierta solo la política de fallo parcial entre los hijos, ya con el id conocido.

## Decisiones de la reunión del 2 de diciembre

Estas decisiones cierran la mayoría de las preguntas abiertas de la historia 1 e
introducen cambios de modelo en `cotizaciones_crud`. Los cambios de modelo están
**acordados y pendientes de implementar** por el equipo del CRUD.

### Contrato de datos y escritura

- **Objeto completo, sin PATCH.** El MF envía el objeto completo en cada guardado de borrador. Todos los valores son finales e intencionales, incluidas la cadena vacía (`""`) y `null`. El MF ya no envía payloads parciales. Esto reemplaza la regla de omisión D-08/D-09.
- **Histórico nullable (cambio de CRUD acordado).** Todos los campos de `hist_mst_solicitud_cotizacion` pasan a nullable, excepto `estado`, que se mantiene `NOT NULL` y la creación lo inicia en Borrador. Los valores se envían progresivamente en cada guardado.
- **Justificación de selección.** Ya no se rellena con `""` para desbloquear la creación: el campo pasó a nullable y se deja en `null`. Cierra D-10.
- **Versión mutable hasta el cambio de estado.** Una versión del histórico se modifica (con `PUT`) hasta que cambie de estado. El id de la versión viaja en el cuerpo.
- **Orden de escritura.** `hist_det_solicitud_cotizacion` no se origina antes que `hist_mst_solicitud_cotizacion`: el MID garantiza la existencia del maestro antes de postear los detalles.
- **Autorreferencia (cambio de CRUD acordado).** El histórico `mst` tendrá un campo autorreferencial a la versión sobre la que se escribe.
- **Creación sin justificación ni versión anterior.** La creación del borrador no incluye la justificación ni una versión base previa.

### Documentos (cambio de CRUD acordado)

- Se crea una tabla `documento` en `cotizaciones_crud` a la que se mueven todos los enlaces/UUID de documentos. Una tabla de rompimiento relaciona solicitudes/cotizaciones con `documento`. Los metadatos de cada documento viven en un servicio externo `gestor_documental`, que gestiona el UUID. Esto reemplaza el almacenamiento de enlaces en `solicitud_cotizacion_especificacion_tecnica`.
- Se añade una tabla `documentos_requeridos` asociada a `mst_solicitud_cotizacion`. Cada fila tiene una bandera que distingue documento **obligatorio** de **complementario** y una descripción. Describe qué documentos exige una solicitud; los archivos entregados siguen en la tabla `documento`. Cambio de CRUD acordado, pendiente de implementar.

### Entrada y catálogos

- **`tipo_necesidad` desde SICAPITAL.** Es un agrupador de necesidades que entrega SICAPITAL (vía el MF). Cierra el origen del tipo de necesidad.
- **`plan_accion`: abierto.** Se revisa el 3 de diciembre.
- **Códigos de parámetros: abiertos.** Se definirán en archivo de configuración y se actualizarán luego.
- **Expansión total.** Se expande todo parámetro. El CRUD expande las claves foráneas; el MID compone lo que haga falta.
- **Dependencias en OIKOS.** Los ids de dependencia provienen de un catálogo común de OIKOS (tabla de ids).

### Identidad y visibilidad

- **Identidad en la raíz.** La identidad del usuario está en la raíz de la solicitud como `TerceroId`.
- **Visibilidad.** Los solicitantes (creadores) ven sus solicitudes; los encargados (ordenadores) ven aquellas en que figuran como encargado. No hay más reglas de visibilidad. Cierra la duda 9.
- **Resolución del encargado.** El MF resuelve el tercero del encargado.

### Fallos, concurrencia y pagos

- **Sin reintentos.** Si un registro falla, el MID responde al MF con fallo. No hay reenvíos; se conservan los ids cuando el CRUD responde.
- **Sin concurrencia.** Se asume que un solo usuario modifica cada solicitud a la vez.
- **Pagos desde el inicio.** El plan de pagos se registra completo desde el inicio, con validación de que los porcentajes sumen 100 %. Cierra D-11 y la cronología de `forma_pago`.

### Contrato de la operación del maestro

- **Ruta.** Ítems: `/v1/solicitud/detalle/{id}` y `/v1/solicitud/detalle/{id}/{detalleId}`, con verbos `POST`, `GetAll`, `Put` y `Delete`. Los parámetros van al final de la ruta (cambio `refactor-rutas-parametros-final`, 19 de diciembre de 2026). Cuerpo completo en cada escritura. El listado se cambió el 3 de diciembre a `/v1/solicitudes-cotizacion/solicitante|encargado/:terceroId` (ver `historia_1/payloads.md`, §4.3).
- **Inexistente.** Una solicitud bien formada pero inexistente responde `404`.

### Cambios de modelo del CRUD acordados y pendientes

| Cambio en `cotizaciones_crud` | Estado |
|---|---|
| Campos de `hist_mst_solicitud_cotizacion` nullable, excepto `estado` (`NOT NULL`, inicia en Borrador) | Acordado, pendiente de implementar |
| Campo autorreferencial a la versión en el histórico `mst` | Acordado, pendiente de implementar |
| Tabla `documento` y tabla de rompimiento con solicitudes/cotizaciones; metadatos en `gestor_documental` | Acordado, pendiente de implementar |
| Tabla `documentos_requeridos` asociada a `mst_solicitud_cotizacion`, con bandera obligatorio/complementario y descripción | Acordado, pendiente de implementar |

## Decisiones del 21 de diciembre (modificación de solicitud, #107)

- **Alcance.** La issue 107 cubre la creación y la edición del borrador de modificación. Quedan fuera la aprobación, el rechazo, la bandeja del ordenador y las vistas de rechazo, que dependen del flujo de aprobación de la issue 111.
- **Regla de apertura.** Solo se abre una modificación si la versión vigente no está en Borrador. Solo puede haber una modificación abierta a la vez: una versión activa con `RegistroActual=false` en `BORRADOR_COT`. Mientras una modificación esté enviada a aprobación, no se abre otra hasta su aprobación o rechazo. La aprobación queda fuera de este alcance. *Actualización del 24 de diciembre:* la regla de una sola modificación abierta acepta una versión activa no vigente en `MODIFICANDO_SOL_COT` o `EN_REVISION_ORD_COT`; ver la sección de implementación del listado de versiones.
- **Versión de modificación.** Endpoint `POST /v1/solicitud/modificar/{idMst}`, donde `idMst` es `mst_solicitud_cotizacion.id`. Crea una `hist_mst_solicitud_cotizacion` en `BORRADOR_COT` con `RegistroActual=false` y `anterior_id` igual a la versión vigente. Copia los datos de negocio de la vigente, su historial de estado `BORRADOR_COT` y sus relaciones activas con los ítems. No crea ítems nuevos. No pasa a `registro_actual` hasta la aprobación. *Actualización del 24 de diciembre:* el estado de la versión y de su historial de estado en la apertura es ahora `MODIFICANDO_SOL_COT`, no `BORRADOR_COT`.
- **Creación activa y compensación.** El CRUD no permite crear un registro inactivo: el `POST` de `hist_mst_solicitud_cotizacion` asigna `Activo=true` (`cotizaciones_crud:controllers/hist_mst_solicitud_cotizacion.go`, línea 54). Si la copia de relaciones falla, el MID inactiva la versión con el borrado lógico y responde `502`. Si ese borrado también falla, la modificación queda abierta, bloquea nuevas aperturas (`409`) y requiere revisión manual.
- **Primera edición de un ítem compartido.** Si otra versión activa usa el ítem, el MID inactiva primero la relación original con la versión, crea una copia con `tipo_registro=REGISTRO_MANUAL` y la relaciona con la versión. El orden evita que la versión tenga dos relaciones activas con el mismo `DetSolicitudCotizacionId`, que el MID rechaza con `409`. El original no cambia. Si solo lo usa esa versión, se edita en su lugar. La copia pierde el origen `CARGUE_MASIVO`, y así se confirmó como comportamiento esperado, porque el cargue se hizo en la versión anterior.
- **Eliminación en una modificación.** Inactiva solo la relación con esa versión. El ítem no se elimina aunque no tenga otras relaciones.
- **Cargue masivo.** Responde `409` en una versión con `RegistroActual=false`. Sigue permitido en la edición del primer Borrador. Es una tarea retroactiva de la issue 110, incluida en este alcance.
- **Clasificación.** La versión de modificación calcula `tipo_bien_servicio_id` con sus ítems copiados. Sin ítems, queda en NULL (confirmado).
- **Pendiente.** No está decidido si las solicitudes canceladas o desiertas pueden abrir una modificación. Cuando se integre el flujo de aprobación, la regla de modificación abierta debe incluir la versión enviada a aprobación.
- **Estado de implementación.** El cambio de OpenSpec quedó implementado y archivado el 21 de diciembre de 2026, con 18/18 tareas completas. Las specs principales quedaron sincronizadas en `cotizaciones_mid:openspec/specs/modificacion-solicitud-cotizacion/`, `cotizaciones_mid:openspec/specs/items-solicitud-cotizacion/` y `cotizaciones_mid:openspec/specs/cargue-masivo-items-solicitud/`. Los grupos 2, 3 y 4 quedaron verificados en vivo y restaurados; el MF conserva su plan separado en `plans/issue-107/crear-modificacion-solicitud/`, pendiente de ejecución.

## Hallazgos de la integración de modificación del 22 de diciembre (#107)

- **Ruta del editor.** En la prueba local, `POST /v1/solicitud/modificar/1589` respondió `Data.Id=394` y el editor cargó los datos de esa versión, pero la URL se mantuvo en `/solicitudes/393/solicitar-modificacion`. No es correcto: la ruta debe identificar la versión 394 que se edita. La tarea 2.3 del plan del MF queda pendiente; además de esperar/verificar el resultado de navegación, las acciones posteriores deben usar el nuevo identificador de versión.*Actualización del 28 de diciembre:* resuelta por el cambio `corregir-apertura-modificacion-mf`: la navegación de apertura apunta a la versión nueva sin el prefijo de la base href, comprueba su resultado y muestra un aviso si falla, y guardar y volver al detalle usan el id de la versión que se edita; las pruebas 1.1 y 1.2 de ese plan quedaron verdes.
- **Listado con modificación abierta.** El `GET /v1/solicitudes-cotizacion/solicitante/292829` filtrado por el título de prueba respondió con la versión vigente 393, no con la modificación abierta 394. Esto es consistente con `cotizaciones_mid:services/solicitud_listado.go`, que filtra `RegistroActual:true`; la modificación se crea con `RegistroActual=false`. Es el comportamiento actual del endpoint, pero no resuelve cómo volver a una modificación ya abierta. Antes de cambiar el contrato, acordar si se agrega un filtro/parámetro opcional o si se cambia la respuesta general, preservando los clientes que esperan solo la versión vigente. Resultado y evidencia: `commentarios/verificacion/verificacion_22-12-2026-01.md`. *Actualización del 24 de diciembre:* el cambio del MID implementó la selección prioritaria; sin `estados`, el listado devuelve ahora la versión en `MODIFICANDO_SOL_COT` (o en `EN_REVISION_ORD_COT`) en lugar de la versión con `RegistroActual=true`, así que una modificación abierta ya aparece en el listado. Ver la sección de implementación del listado de versiones.

## Listado de versiones (#107): verificación del CRUD e implementación del MID

El cambio del CRUD está cerrado: sus grupos 1 a 5 están implementados y verificados en `cotizaciones_crud`, rama `feature/issue-107/listar-solicitud-priorizando-modificacion`, commits `b898cd8` (consulta), `5266774` (endpoint HTTP) y `5fc0456` (OpenAPI). El contrato CRUD de `GET /v1/solicitudes-cotizacion/listado-versiones` está listo para consumo.

**Confirmación de la implementación en el MID (24 de diciembre de 2026).** El cambio `cotizaciones_mid:openspec/changes/listado-versiones-solicitud-cotizacion/` quedó implementado con las 11/11 tareas completadas y archivado en `cotizaciones_mid:openspec/changes/archive/2026-12-24-listado-versiones-solicitud-cotizacion/`. Sus tres specs delta se sincronizaron a `cotizaciones_mid:openspec/specs/solicitud-cotizacion/`, `cotizaciones_mid:openspec/specs/items-solicitud-cotizacion/` y `cotizaciones_mid:openspec/specs/modificacion-solicitud-cotizacion/`, y `openspec validate --specs` pasó sin fallos. El detalle de implementación, pruebas y verificación en vivo está en [la verificación 24-12-2026-02](commentarios/verificacion/verificacion_24-12-2026-02.md). El detalle de consultas y DTO del CRUD está en [la verificación 23-12-2026](commentarios/verificacion/verificacion_23-12-2026.md); las pruebas HTTP, rendimiento, OpenAPI y preparación de la integración MID están en [la verificación 24-12-2026-01](commentarios/verificacion/verificacion_24-12-2026-01.md).

### Detalle de la implementación en el MID (24 de diciembre)

- **Listado con selección prioritaria.** Sin `estados`, los endpoints de solicitante y encargado devuelven una sola versión activa por solicitud, con prioridad `MODIFICANDO_SOL_COT`, luego `EN_REVISION_ORD_COT` y después `RegistroActual=true`. El CRUD selecciona una versión por solicitud antes de ordenar y paginar, y `Total` cuenta las versiones seleccionadas. Una inconsistencia con varias versiones elegibles responde `502` con un error explícito de integridad, sin devolver una versión arbitraria.
- **Filtro `estados` por IDs.** Acepta uno o más IDs numéricos de `EST_SOL_COT` separados por `|` (por ejemplo `8461|8462`); el MID los envía al CRUD sin resolverlos como códigos de texto y devuelve todas las versiones activas coincidentes, sin selección prioritaria ni fallback. Una lista vacía, no numérica o con un ID no positivo responde `400` sin consultar el CRUD, y el parámetro legado `estado` ya no filtra.
- **Versiones en modificación editables.** `PUT /v1/solicitud/{id}` actualiza una versión activa no vigente en `MODIFICANDO_SOL_COT` conservando `EstadoId` y `RegistroActual`; una versión en `MODIFICANDO_SOL_COT` vigente responde `409`.
- **Ítems en una modificación.** Alta, edición y eliminación aceptan una versión activa no vigente en `MODIFICANDO_SOL_COT`; la eliminación inactiva solo la relación y el ítem permanece activo. `EN_REVISION_ORD_COT` y Modificando vigente siguen rechazados con `409`, y el cargue masivo sigue rechazando `RegistroActual=false` antes de procesar el archivo.
- **Apertura de modificación: nuevo estado.** La versión y su historial de estado se crean ahora en `MODIFICANDO_SOL_COT` (antes `BORRADOR_COT`). Solo puede haber una modificación abierta: una versión activa no vigente en `MODIFICANDO_SOL_COT` o `EN_REVISION_ORD_COT` responde `409`, y con más de una versión en esos estados responde `409` con un error explícito de integridad.
- **Fuera de alcance.** El flujo de aprobación (issue 111) y la ruta de navegación del editor del MF (tarea pendiente del plan del MF; ver los hallazgos del 22 de diciembre).*Actualización del 28 de diciembre:* la ruta de navegación del editor del MF quedó corregida por el cambio `corregir-apertura-modificacion-mf`; ver [la verificación 28-12-2026](commentarios/verificacion/verificacion_28-12-2026.md).

## Implementación y verificación de la apertura de la modificación en el MF (28 de diciembre, #107)

**Cambio implementado en el MF.** El plan `plans/issue-107/corregir-apertura-modificacion-mf/` quedó implementado en `gestion_cotizaciones_mf`, rama `feature/issue-107/crear-modificacion-solicitud`, en `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.ts`:

- **Apertura de la modificación (D1).** Tras crear la modificación, la navegación usa los comandos de ruta sin el prefijo `/gestion-cotizaciones`, con `replaceUrl`, y comprueba el resultado: si la navegación falla, muestra un aviso con `AlertService` sin bloquear el editor, porque la modificación ya quedó creada; la versión nueva se carga en ambos desenlaces.
- **Id de la versión editada (D2).** `solicitudId` dejó de ser de solo lectura: nace con el id de la ruta, se actualiza con el `Data.Id` de la respuesta al abrir la modificación y lo usan `alGuardar` y `volverAlDetalle`; `cargar()` sigue partiendo del id de la ruta.
- **Sin segundo `POST` (D3).** `evaluar` omite el `POST /v1/solicitud/modificar` cuando la versión cargada está en `modificando-solicitud` y abre el editor con esa versión; los demás estados de origen siguen llamando al MID.

**Pruebas.** Especificación nueva en `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.spec.ts` con 4 pruebas (apertura con el id nuevo, id de la edición en guardar/volver, aviso ante fallo de navegación y continuación sin repetir el `POST`), todas verdes; suite completa 260 de 260 en 26 suites (28 de diciembre).

**Verificación.** Registro en [la verificación 28-12-2026](commentarios/verificacion/verificacion_28-12-2026.md): servicios y despliegue del cambio verificados por HTTP (el chunk del MF servido en 4204 contiene el aviso nuevo y ya no el prefijo eliminado), pruebas unitarias en verde (4 de 4 y 260 de 260) y verificación en vivo con navegador ejecutada en su totalidad el 28 de diciembre con resultado satisfactorio: U1 creó la versión `2110` del maestro `1589` (vigente `393`) con la URL apuntando a la versión nueva, y U2 abrió el editor con la versión `2110` sin repetir el `POST`.

**Documentación viva.** La tarea 2.3 de `plans/issue-107/crear-modificacion-solicitud/tasks.md` quedó marcada como resuelta por este cambio y se corrigió en su tarea 4.2 la referencia rota a `verificacion_22-12-2026.md`.

## Decisiones y verificación del 19 de diciembre (rutas con parámetros al final, #110)

- **Convención.** Los parámetros de ruta van al final del endpoint. Surge de la review de `cotizaciones_mid` PR #10. El equipo confirmó que aplica a todas las rutas, se hace bajo la issue 110 e incluye las rutas de la issue 93. Opción A: segmentos fijos y parámetros consecutivos al final, por ejemplo `/v1/solicitud/detalle/{id}/{detalleId}`. No se mantienen alias de las rutas anteriores, y el MID y el MF se despliegan juntos.
- **Rutas del MID.** Ítems: `GET` y `POST /v1/solicitud/detalle/{id}`, `PUT` y `DELETE /v1/solicitud/detalle/{id}/{detalleId}`. Cargue: `POST /v1/solicitud/detalle/cargue-masivo/{id}`. Cancelación: `POST /v1/solicitud/cancelar/{id}`. No cambian `/v1/solicitud`, `/v1/solicitud/{id}` ni `/v1/documento/solicitud/...`.
- **Cambio del MID.** Archivado en `cotizaciones_mid:openspec/changes/archive/2026-12-19-refactor-rutas-parametros-final/`. Sincronizó dos specs: `items-solicitud-cotizacion` (con el escenario de ruta anterior sin uso) y `cargue-masivo-items-solicitud`.
- **Cambio del MF.** Plan en `plans/issue-110/refactor-rutas-parametros-final/tasks.md`. Cambian las llamadas de `solicitud-items-mid.service.ts` y `solicitud-cotizacion-mid.service.ts` en `gestion_cotizaciones_mf`. La copia en `gestion_proveedores_cotizaciones_mf` queda fuera del cambio. Pruebas del MF: 251 en verde.
- **Verificación.** `commentarios/verificacion/verificacion_19-12-2026-02.md` registra el MID con las rutas nuevas: rechazos comparados con la ruta anterior y escrituras exitosas. `commentarios/verificacion/verificacion_19-12-2026-03.md` registra la verificación de interfaz del MF contra el MID con las rutas nuevas, con la versión 388, y la equivalencia HTTP de las seis operaciones del MF. Quedan sin marcar la sesión del root y DevTools.
- **Pendientes.** Confirmar con el equipo del MID la lista final de rutas, confirmar que el API Store y los clientes externos no llaman a las rutas anteriores, y acordar la fecha del despliegue conjunto. Estas dudas están en `design.md` de ambos cambios. El repositorio `cotizaciones_mid` no tiene carpeta `swagger/`, así que la publicación hacia el API Store también debe confirmarse.

## Decisiones y verificación del 19 de diciembre (estados de cotización, #124)

- **Cambio de esquema.** El commit `a65bd66` de `cotizaciones_crud` agrega a `database/agora_cotizaciones.sql` y al DBML `hist_mst_cotizacion.estado_id` (`integer NOT NULL`, con índice y sin llave foránea) y la tabla `hist_mst_cotizacion_estado_hist`, con llave foránea solo a `hist_mst_cotizacion`. También reordena columnas de `documento` y elimina `alter_documento_nombre.sql`. El esquema pasa de 20 a 24 tablas.
- **Catálogo externo.** `estado_id` es un catálogo externo validado por middleware. El CRUD no valida sus valores ni declara llave foránea.
- **Implementación en el CRUD.** `HistMstCotizacion` tiene `EstadoId` obligatorio en POST y PUT. La tabla nueva tiene modelo, controlador y ruta `/v1/hist_mst_cotizacion_estado_hist`, copia del homólogo de solicitud. Las pruebas se regeneraron con los scripts de `scripts/`, y `routers/commentsRouter.go` y swagger con `bee`.
- **Pruebas.** Antes de cambiar código, 39 pruebas de integración de `hist_mst_cotizacion` y `rel_hist_mst_det_cotizacion` fallaban porque la base ya exigía `estado_id`. Después pasan `go vet`, las pruebas de scripts, las unitarias y las de integración (55 pruebas de `hist_mst_cotizacion` y su tabla nueva, sin fallas ni omisiones).
- **Verificación en vivo.** Registro en `commentarios/verificacion/verificacion_19-12-2026-01.md`. Sin `estado_id`, o con `null`, el POST y el PUT responden 400. Con `estado_id`, el valor se guarda y el PUT lo actualiza. La tabla nueva tiene CRUD completo y rechaza una llave foránea inexistente con 400.
- **Issue #124.** Abierta el 18 de diciembre, asignada a MrPocketMonsters, en la milestone "Gestión de Cotizaciones". Su título habla de estados del oferente. El usuario confirmó el 19 de diciembre que el proveedor se convierte en oferente cuando presenta una cotización asociada a una solicitud con la que se le relacionó. Por eso el estado del oferente es el de su cotización, registrado en `hist_mst_cotizacion_estado_hist`.
- **Servicios el 19 de diciembre (11:55).** Responden la base (5432) y el CRUD (8085). No responden el MID (8084) ni el MF (4200 y 4204). La verificación de esta sección no depende de ellos.

## Decisiones y verificación del 17 de diciembre (cargue masivo, B9 e integración de #105)

### Catálogo de estados de Parámetros (issue 111)

- El catálogo `EST_SOL_COT` cambió sus códigos: ahora tienen sufijo `_COT` (por ejemplo `BORRADOR_COT`, Id 8194). `ABIERTA` y `CERRADA` quedaron inactivos. Detalle en `commentarios/verificacion/verificacion_16-12-2026-02.md`, sección "Bloqueo".
- El MID usa `COTIZACIONES_CODIGO_ESTADO_BORRADOR=BORRADOR_COT` en `.env` y `.env.example`. El MID en 8084 se reinició con ese valor. La lectura de la versión 277 responde 200 y el cargue ya resuelve el estado Borrador.
- El MID de la issue 111 fija los códigos de transición en `services/transiciones_solicitud.go` (`BORRADOR`, `PUBLICADA`, `EN_EVALUACION`, `DESIERTA`, `CANCELADA`). No los lee del entorno, a diferencia del resto del código. Ese ajuste queda en la issue 111.

### Cargue masivo de ítems en el MF (#110)

- Grupos 1 a 4 de `plans/issue-110/cargue-masivo-mf/tasks.md` implementados. Los commits `d815e84` (servicio y conteo) y `dd1d149` (paso 3) corresponden a esa implementación.
- **Visibilidad del cargue en edición (17 de diciembre).** El cargue masivo debe estar disponible en la modificación en esta etapa, según confirmación del usuario. Reemplaza la visibilidad del 16 de diciembre: el asistente deja de ocultar el selector de modo y el cargue cuando `esEdicion` es verdadero. No hay un requerimiento escrito que lo sustente. Plan: grupo 7 de `tasks.md` (C5). El grupo 4 se conserva como historial. Implementado el 17 de diciembre: pruebas 7.1 a 7.3 en rojo antes del cambio y en verde después. Suite del MF en verde (244 pruebas).
- **Cierre del cargue masivo (17 de diciembre).** El cargue en el MF queda cerrado en su código y en su visibilidad. Falta, para cerrar C3: subir la plantilla a Nuxeo y registrar su enlace en el MF (`PLANTILLA_ITEMS_ENLACE` en `src/environments/environment.ts`), y habilitar la descarga del botón del paso 3 (tarea 5.2). Sin la plantilla en Nuxeo, el enlace no se puede registrar.
- Ajustes tras la verificación en la interfaz: tabla de ítems incorporados con fila, identificador y nombre; columna Identificador en la tabla principal; aviso de espera con `AlertService.mostrarEspera` (sustituye a la capa propia, que quedaba debajo de la barra de acciones); botón "Cargar otro archivo" y aviso de que el nuevo archivo debe tener solo los registros corregidos.
- Pruebas del MF: 243 en verde tras el último cambio. Build de desarrollo sin errores.
- Pendientes: reejecutar B1, B2 y B8 en el navegador. Medir el tiempo del tope de 1000 filas (B6) antes de confirmarlo.
- Riesgo abierto: `src/environments/environment.ts` quedó con `PLANTILLA_ITEMS_ENLACE: "Prueba"` en el commit `dd1d149`. El valor definido para el proyecto es `""`. Con `"Prueba"`, el cargue enviaría ese texto como enlace.

### Integración de la issue 105 en el MF

- La integración de la issue 105 en el MF (commit `4ac57ba`) no tuvo conflictos de contenido. Tras la integración, la suite pasó (241 pruebas) y el build compiló.
- El cambio de la issue 105 en el MID no se verificó en esta sesión.

### Edición de solicitudes (B9)

- La ruta `solicitudes/:id/editar` recibe el `hist_mst_solicitud_cotizacion.id` de la versión vigente, igual que el `Id` de las filas del listado. No recibe el `mst_solicitud_cotizacion_id`.
- Un `mst_solicitud_cotizacion_id` responde 404 en la ruta de edición; el `hist_mst_solicitud_cotizacion.id` de la versión vigente responde 200.
- La redirección al inicio que se observa con un identificador válido tiene como causa más probable el `AuthGuard` del MF (`src/app/core/_guards/auth.guard.ts`). Compara la URL con una lista de URLs del menú guardado en `localStorage`. Falta confirmarlo en el navegador. Opciones: registrar las URLs con identificador en el menú del backend (sin cambios en el MF), o cambiar el guard para comparar patrones (requiere aprobación).

### Otros hallazgos de la verificación

- B2: el motivo de rechazo no indica la columna ni el valor que falla.

## Decisiones del 15 de diciembre (cargue masivo de ítems, #110)

- **Alcance.** Cambios solo en `cotizaciones_mid` y `gestion_cotizaciones_mf`. El CRUD no cambia. Change del MID: `cotizaciones_mid:openspec/changes/cargue-masivo-items-solicitud/`, que se actualizó el 16 de diciembre para el procesamiento local (ver las decisiones siguientes). Plan del MF sin spec: `plans/issue-110/cargue-masivo-mf/`, también pendiente de actualización.
- **Procesamiento local en el MID (decisión del 16 de diciembre).** El MID lee el xlsx y procesa las filas en la misma petición. No usa el serverless `cargue_archivo_mid_serverless`. Razones, que se suman: la plantilla tiene un título sobre el encabezado y el serverless exige el encabezado en la fila 1; el serverless no ve el `Tipo` al validar la `Unidad` ni puede normalizar nombres de catálogo; descarta el motivo por fila y los identificadores de los ítems; no interpreta la coma decimal; añade una llamada HTTP por fila dentro de una cadena con límites propios; y expone un endpoint de fila a toda la VPN. Ver `D1` del change del MID.
- **Errores y reintentos (16 de diciembre).** Una fila cuya escritura falla va a `Erróneos` y el lote sigue. La relación del ítem con la versión consulta antes de cada reintento si ya existe, y se reintenta hasta tres intentos en total. El ítem no se reintenta. El registro en `cargue_masivo` se reintenta hasta tres intentos en total; si fallan, el MID responde `502` con el resumen completo. No hay cambios en el esquema del CRUD: el resultado se guarda en la columna `respuesta`. Ver D9 del change del MID.
- **Llamada síncrona.** El MF muestra un spinner que bloquea el portal. No hay polling. Se asume el límite por defecto de 29 s de API Gateway en la ruta MF→MID. Ese supuesto no está verificado: la prueba dedicada en EC2 queda fuera de alcance por ahora. `plans/issue-110/limite-tiempo-serverless.md` documenta el límite de la ruta anterior y se conserva como historial.
- **Tope de filas.** Lo valida el MF con SheetJS, sobre la primera hoja, sin contar el título ni el encabezado. Su valor se fija después de medir el tiempo por fila en el procesamiento local.
- **Plantilla.** Una hoja, con la columna `Tipo`. Conserva el título y el encabezado del ejemplo. Es demostrativa: el MID valida contra Parámetros, no contra sus valores. El MID localiza la fila del encabezado.
- **Reglas de validación (cerradas el 16 de diciembre).**
  - `Tipo` y `Unidad`: comparación por nombre, sin distinguir mayúsculas ni tildes, y eliminando todos los espacios. Ningún otro signo se normaliza, así que `PALE-ESTIBA` no coincide con `PALE / ESTIBA`.
  - `Tipo`: solo `Bien` (8213) o `Servicio` (8214). `Bienes y servicios` se rechaza.
  - `Unidad`: existe en `U_COMERCIO` (63 activos), sin restricción por tipo, como en el MF.
  - `Nombre`: texto libre no nulo, sin espacios sobrantes en los extremos, de hasta 300 caracteres. El catálogo CIIU o UNSPSC es una recomendación fuerte del formulario, no una regla bloqueante del cargue masivo. El MID no consulta UNGM.
  - `Descripción`: mínimo 15 caracteres.
  - `Cantidad`: una celda numérica se acepta tal cual. En texto se eliminan espacios y guiones, el punto y la coma son decimales, y se redondea a dos decimales con mitad hacia arriba. Se rechazan letras, dos separadores decimales, valores que queden en cero o menores, y más de 12 dígitos enteros. Ejemplos: `100 000` y `10 0000` valen 100000; `100,000` vale 100; `454,005` vale 454,01; `1.234,50` se rechaza.
- **Enlace de la plantilla (16 de diciembre).** El MF envía `enlace_plantilla` en el cuerpo del cargue. El MID lo guarda en `cargue_masivo.enlace_plantilla` sin validarlo. Si el cargue pasa el procedimiento, se asume que el enlace corresponde a la plantilla usada.
- **Visibilidad en edición (16 de diciembre).** El cargue masivo está en el paso 3 del asistente. Los pasos 2 y 3 son editables en los dos modos de edición, así que el asistente pasa `esEdicion` a `paso-items` y el componente oculta el selector de modo. **Revocada el 17 de diciembre** (ver "Visibilidad del cargue en edición (17 de diciembre)").
- **Resultado en el portal (16 de diciembre).** El resultado del cargue se muestra en el portal, con la presentación de `plan_anual_auditoria_mf` (plan del MF, tarea 3.5). No hay reporte descargable.
- **Formato de respuesta del cargue (16 de diciembre).** El MID devuelve y guarda `Correctos` y `Erróneos`, con la forma de `plan_anual_auditoria_mf`. Cada fila aceptada lleva `Idx` (fila de Excel, contando título y encabezado), `DetSolicitudCotizacionId` (el que ve el usuario en pantalla) y `HistDetSolicitudCotizacionId` (identificador del sistema). Cada fila rechazada lleva `Idx` y `Error`. La diferencia con Sísifo es que `Correctos` es una lista de objetos, no de números de fila.
- **Pendientes (16 de diciembre).**
  - Tope de filas: medido en el MID (50 filas en 0,81 s). El MF fija el valor.
  - Respaldo en logs si el registro del lote falla. Solo sirve si los logs se conservan fuera del contenedor (pendiente de confirmar con infraestructura).
  - Ítem creado cuya respuesta se pierde: se reporta como fallido y no tiene tratamiento (riesgo documentado en `design.md` del change).
  - Límite de 29 s de API Gateway en la ruta MF→MID: asumido, no verificado. Verificar con una prueba dedicada en EC2 queda fuera de alcance por ahora.
  - Cancelación por corte de tiempo: los controladores pasan el contexto de la petición al CRUD. Si la conexión se corta, el lote puede quedar a medias. Decisión pendiente sobre la política ante el corte (ver `design.md` del change del MID, sección Open Questions).
  - Biblioteca de xlsx: `github.com/xuri/excelize/v2` v2.11.1, licencia BSD-3-Clause, compatible con GPLv3 (decisión del 16 de diciembre).
  - Descarga de la plantilla desde Nuxeo: bloqueada porque la plantilla no está disponible. El botón "Descargar archivo plantilla (.xlsx)" del paso 3 existe, pero solo muestra un aviso. El MF lo implementa cuando haya plantilla, y el enlace se envía en el cargue.
  - El change de OpenSpec del MID y el plan del MF se reescribieron el 16 de diciembre para la ruta local.

## Decisiones y verificación del 14 de diciembre (auditoría de ítems)

- **Identidad del usuario en ítems.** El MF envía `persona_id` del almacenamiento local como `UsuarioCreacionId` en el alta y como `UsuarioModificacionId` en la edición. Es la fuente que ya usan las operaciones de solicitud. Esta decisión sigue la implementación existente, como reconoce el comentario `commentarios/comment_11-12-2026-03.md`, y no la decisión del 2 de diciembre (`terceroId`). Resuelto el 15 de diciembre: el usuario confirmó `persona_id` como fuente de identidad, y la decisión del 2 de diciembre (`terceroId`) queda superada. Ver la sección del 15 de diciembre.
- **Cambio del MID.** Change archivado en `cotizaciones_mid:openspec/changes/archive/2026-12-14-auditoria-usuario-items-solicitud/`. Modifica `items-solicitud-cotizacion`: el alta y la edición exigen el usuario, y el MID lo escribe en `hist_det_solicitud_cotizacion` y en `rel_hist_mst_det_solicitud_cotizacion`. Verificado en la API en `commentarios/verificacion/verificacion_14-12-2026-01.md`.
- **Cambio del MF.** Plan en `plans/issue-93/auditoria-usuario-items-y-botones-deshabilitados/`. Envía los campos de usuario y muestra el estado deshabilitado. Un MF nuevo contra un MID anterior recibe `400`, por el orden de despliegue del plan.
- **Verificación en la interfaz (14 de diciembre).** Alta con usuario, edición con usuario, aviso sin `persona_id` y botones deshabilitados en el paso 3 con el estado 409. Registro en `commentarios/verificacion/verificacion_14-12-2026-02.md`.
- **Botones deshabilitados.** Gris claro con tokens `--agora-deshabilitado-*`, definidos en `shared/styles/_tokens.scss`. Aplica a `.boton-recto` (y su variante `--vino`) y a `.boton-icono`, que son los botones de editar y eliminar de la tabla. El hover de eliminar no se enciende cuando el botón está deshabilitado.
- **Pendiente: baja y reemplazo sin usuario.** El `DELETE` del CRUD no recibe cuerpo, así que la baja de ítems y la inactivación de la relación anterior en un alta siguen sin `usuario_modificacion_id`.
- **Pendiente: revisión visual de otras pantallas.** La captura de referencia y la revisión de las pantallas con botones deshabilitados fuera del paso 3 (plan, tareas 3.1 y 3.3) no están registradas.

## Decisiones del 11 de diciembre (ítems de la solicitud en el MF)

- **Destino del MID.** Cotizaciones tiene su propio MID, `cotizaciones_mid`. Su change abierto de ítems es `cotizaciones_mid:openspec/changes/registro-items-solicitud/`.
- **Servicios.** `gestion_cotizaciones_mf` corre bajo `agora_root_mf` en 4200 y también responde en 4204. El MID corre en 8084, el CRUD en 8085, y la base `cotizaciones_db` en 5432 (PostgreSQL 18.6). Verificado en `commentarios/verificacion/verificacion_11-12-2026-02.md`.
- **Plan del MF.** `plans/issue-93/integracion-mf-items-solicitud/`. Se planea sin OpenSpec, porque el MF no tiene root de OpenSpec. El plan empieza con el cambio del MID.
- **Cambio previo del MID.** `GET /v1/solicitud/{hist_mst_id}` agrega `MaxDetSolicitudCotizacionId`, el máximo de `det_solicitud_cotizacion_id` de los `hist_det` de la solicitud raíz. El MF asigna `DetSolicitudCotizacionId` como ese máximo más uno. Su texto de comportamiento se registrará en el change del MID al terminar este plan.
- **Identificadores.** `mst_id` es la solicitud raíz. `hist_mst_id` es una versión concreta. Las rutas de ítems usan `hist_mst_id`. El detalle copia `mst_solicitud_cotizacion_id` de la versión.
- **Sin ítems locales.** Cada alta, edición o baja escribe en el MID. Si la versión no tiene `hist_mst_id`, se muestra una ventana de error.
- **Clasificación.** El formulario no envía ni usa la clasificación del MID. Calcula su resumen con `resumirItems`.
- **Unidad de medida.** El formulario consume `U_COMERCIO` directo de Parámetros. El MID no valida el tipo de parámetro de `UnidadMedidaId`; se acepta como brecha.
- **Cargue masivo.** Deshabilitado en esta entrega. Un borrador guardado en modo masivo se restaura en modo individual.
- **Pestaña Ítems.** Lee los ítems del MID con `Solicitud.mid.versionId`. Sin versión muestra el estado vacío. Las solicitudes de demostración sin versión ya no muestran ítems simulados.
- **Identificador de versión en el listado.** El asistente agrega `mid: { versionId, solicitudId }` a la fila del listado al crear el borrador. Sin ese campo, la pestaña no puede cargar ítems.
- **Paso 3 con versión.** Al entrar, la lista se reemplaza por la del MID. Las escrituras de ítems exigen versión; sin ella, el paso pide guardar el borrador.
- **Verificación en vivo de la API (11 de diciembre).** Altas, edición, baja, máximo de identificadores, 400, 404, 409 y 502 contra el MID en 8084 y el CRUD en 8085. Se restauraron los registros. Registro en `commentarios/verificacion/verificacion_11-12-2026-03.md`. La verificación en la interfaz (grupo 9.2 a 9.5 del plan) quedó exitosa el mismo día, con una corrección de 9.5 (ver el registro).
- **Verificación en la interfaz (11 de diciembre).** Flujo completo, borrador sin guardar, bloqueo 409 y dependencia caída exitosos. El registro está en `commentarios/verificacion/verificacion_11-12-2026-03.md`. En la prueba de dependencia caída se corrigió un defecto: un error de red seguido de una recarga fallida mostraba un solo aviso ("Lista no disponible") y perdía el de "Resultado desconocido". Ahora se muestra un solo aviso con el resultado.
- **Botones deshabilitados (resuelto el 14 de diciembre).** Los botones del paso 3 quedan deshabilitados en un 409 y ahora tienen estilo visible. Ver la sección del 14 de diciembre.
- **Identidad del usuario en el detalle (decisión del 11 de diciembre).** La auditoría de las solicitudes ya la resolvió otro equipo, así que no se refactoriza. El detalle (ítems) sigue ese mismo patrón. Las tablas `hist_det_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion` tienen `usuario_creacion_id` y `usuario_modificacion_id`, pero hoy quedan vacías: el cuerpo de alta y de edición del MID no tiene esos campos. Pendiente: definir cómo llega el usuario en la baja, porque `DELETE` no tiene cuerpo. Requiere un change propio en `cotizaciones_mid`, y el ajuste correspondiente en el MF. *Actualización del 14 de diciembre:* alta y edición ya escriben el usuario, verificado en la API y en la interfaz. Sigue pendiente la baja, ver la sección del 14 de diciembre.
- **Decisión pendiente: ids de tipo.** `tasks.md` del plan del MF fija `TipoBienServicioId` 8213 y 8214 en código. El diseño pide resolverlos por código en Parámetros, como ya hace el MID. Hay que decidir antes del commit del MF.

## Decisiones del 10 de diciembre (ítems de la solicitud, #93)

- **Escrituras de ítems.** Se escribe en toda versión en estado Borrador, incluida una modificación propuesta (`RegistroActual=false`). Una escritura sobre una versión que no está en Borrador responde 409. Precisa la decisión del 9 de diciembre sobre la versión vigente.
- **Base de #93.** `cotizaciones_mid`, commit `5d9ad1f`. Incluye los commits de #92 (`eea768f`, `a54e84e`, `5d9ad1f`).
- **Corrección de #92 fuera de #93.** La corrección de `RegistroActual` y el control de concurrencia de #92 se definen como comportamiento en la spec `solicitud-cotizacion`, pero no se implementan en #93. Pertenecen a otro desarrollador. Se implementan en una etapa posterior, después de verificar el comportamiento con los encargados de #92.
- **Clasificación `tipo_bien_servicio_id`.** #92 no la controla: rechaza el campo en la entrada y reenvía el valor almacenado. El cálculo está implementado en #93 (`cotizaciones_mid:services/clasificacion.go`). Los valores son los de `TIP_NEC_COT` (issue #90, comentario del 9 de diciembre): `BIEN` 8213, `SERVICIO` 8214 y `BIENES_SERVICIOS` 8215. Se resuelven por código en Parámetros desde el inicio.
- **Concurrencia.** Antes de escribir `hist_mst`, el MID compara `FechaModificacion`. Si cambió, relee y reintenta una vez. Si vuelve a cambiar, responde 409. Queda una ventana pequeña entre la comparación y el PUT, porque el CRUD no evalúa la condición en la base.
- **Límite de tiempo por llamada al CRUD.** Trabajo futuro. Hoy una llamada lenta solo se cancela si el cliente cierra la conexión.
- **Obligatoriedad de `Nombre` y `Descripcion`.** Ambos son obligatorios en el alta y en la edición de un ítem: ausentes, nulos, vacíos o solo con espacios responden 400 sin consultar el CRUD. El CRUD los declara como columnas `NOT NULL` que no pueden estar vacías.
- **`tipo_registro` como texto libre.** El CRUD declara `tipo_registro` como `text`. El MID guarda `REGISTRO_MANUAL` para los ítems creados a mano y `CARGUE_MASIVO` para el cargue masivo. Son constantes del código, no parámetros de Parámetros ni valores de configuración (decisión del 11 de diciembre, confirmada por el usuario). Cambiarlos requiere ajustar el MID y el contrato con el MF.
- **Riesgo conocido: ítem retirado si falla el registro.** Si un `POST` con un `DetSolicitudCotizacionId` ya presente inactiva la relación anterior y después falla la creación del ítem nuevo, la versión queda sin ese ítem hasta que el MF reintente. Se aceptó como riesgo conocido y está en `design.md`.
- **`tipo_registro` sin valores provisionales.** Los valores provisionales 1 y 2 y sus claves de configuración se retiraron el 11 de diciembre (grupo 15 del change). Los registros creados con el valor `1` existen solo en el entorno local.
- **Puerto del CRUD local.** El `.env.example` del MID define `COTIZACIONES_CRUD_SERVICE=http://localhost:8082/v1`. El usuario indicó 8085 como valor esperado, y el CRUD local de cotizaciones usa 8085 en su `.env`. Hay que corregir el archivo antes de la verificación en vivo del grupo 12.
- **Documentos requeridos de #96.** No forman parte de #93. Los trabaja otro responsable. El commit `869be47` de #96 no compila (ver la sección del 9 de diciembre).
- **Estado de #93.** El change `registro-items-solicitud` está completo (36 de 36 tareas), con pruebas en verde y verificación en vivo, y quedó archivado en `cotizaciones_mid:openspec/changes/archive/2026-12-11-registro-items-solicitud/`. Su spec se sincronizó en `cotizaciones_mid:openspec/specs/` junto con el delta de `implementar-solicitud-cotizacion-borrador`, que también quedó archivado el 11 de diciembre. Los grupos 13 y 14 se verificaron ese día en `commentarios/verificacion/verificacion_11-12-2026-02.md`. El grupo 15 (`tipo_registro` como valor libre) se aplicó el mismo día.

### Hallazgos verificados el 10 de diciembre

- Parámetros de pruebas responde en vivo. `TIP_NEC_COT` (Id 223) contiene `BIEN` (8213), `SERVICIO` (8214) y `BIENES_SERVICIOS` (8215). El resolvedor del MID devuelve esos Ids. Registro en `commentarios/verificacion/verificacion_10-12-2026.md`.
- El CRUD responde `[{}]` cuando una lista no tiene registros. Los services nuevos descartan esos registros vacíos, como ya hacía el resolvedor de parámetros.
- El `cotizaciones_crud` local responde en `localhost:8085` y conecta a `cotizaciones_db`. Se levantó para la verificación desde un binario compilado fuera de su repositorio.
- Verificación en vivo de los grupos 6 a 11 (registro en `commentarios/verificacion/verificacion_10-12-2026.md`):
  - El `POST` fallaba con 502 porque `hist_det.mst_solicitud_cotizacion_id` es `NOT NULL` y el MID no lo enviaba. El CRUD lo exige como objeto `{"Id": n}`. Corregido, y ahora el registro responde 201.
  - El CRUD rechaza el registro con 400 cuando falla la validación de columnas. El MID lo traduce a 502, como indica el diseño.
  - Registro, listado, reemplazo por `DetSolicitudCotizacionId`, recálculo de la clasificación (bien, servicio y mixta), edición sin crear filas, borrado lógico, ítem compartido entre dos versiones, 409 fuera de Borrador y reintentos con 404 se comportan como se diseñó.
  - Las dependencias caídas (Parámetros y CRUD) responden 502 sin escribir.
  - No se reprodujo en vivo el reintento de un `POST` cuyo resultado fue desconocido. Lo cubren las pruebas con CRUD simulado.

## Decisiones del 9 de diciembre (control de versiones y modificaciones)

- **Estados de la solicitud.** Borrador: los cambios se guardan en los mismos registros, sin historial nuevo. Enviado: se puede abrir una modificación. Modificación en Borrador: se crea una `hist_mst_solicitud_cotizacion` nueva. Solo cuando un detalle se modifica en esa modificación se crea un `hist_det_solicitud_cotizacion` nuevo, y las modificaciones posteriores de ese detalle actualizan ese mismo registro hasta que la modificación se acepta. Debe haber como máximo un `hist_det` por detalle y un `hist_mst` por maestro en cada modificación.
- **Identificadores de versión.** Los endpoints que operan sobre el contenido versionado usan los ids de historial: `hist_mst_solicitud_cotizacion.id` para la versión y `hist_det_solicitud_cotizacion.id` para el detalle. `mst_solicitud_cotizacion.id` y `det_solicitud_cotizacion_id` no van en la ruta. El `det_solicitud_cotizacion_id` viaja en el cuerpo, lo asigna el MF y no tiene llave foránea. Aplica a los endpoints de ítems de #93 (`plans/issue-93/registro-items-solicitud/`).
- **Lectura y escritura por versión.** Se puede leer cualquier versión de la solicitud. Las escrituras se hacen por versión, en Borrador (superado el 10 de diciembre: todo lo que está en Borrador se escribe, incluidas las modificaciones; ver la sección del 10 de diciembre).
- **Creación de una modificación (fuera de #93).** Al crear una `hist_mst` nueva se generan `rel_hist_mst_det_solicitud_cotizacion` hacia todos los detalles existentes de la versión de origen. Esta creación no está en #93.
- **Dos modificaciones abiertas.** En la planeación se habló de permitir dos modificaciones abiertas al mismo tiempo. No está decidido. Si se permite, la regla de un `hist_det` por detalle y por versión se debe revisar.
- **Identificadores de ítem.** `det_solicitud_cotizacion_id` es un incremental local de cada solicitud. Lo asigna el MF como el máximo de los identificadores existentes de la solicitud, incluidos los inactivos y los de todas sus versiones, más 1. Se repite entre solicitudes, así que el MID no valida unicidad global. Dentro de una versión, la unicidad se verifica al consultarla.
- **Documentos requeridos y de la solicitud (recomendación, no decidida).** `documento_requerido` (issue #96) y `rel_mst_solicitud_cotizacion_documento` cuelgan de `mst_solicitud_cotizacion`, y la relación se mantiene. La recomendación es cambiar la URL con la que el MID gestiona los documentos, para que no se confunda con las rutas de versión de la solicitud (`/v1/solicitud/{id}`, con `hist_mst_solicitud_cotizacion.id`). Por ejemplo: `documento/solicitud/{idSolicitud}[/{idDocumento}]`, donde `idSolicitud` sea `mst_solicitud_cotizacion.id`. Esto requiere cambiar las rutas de #96 y su integración con el MF. No requiere cambios en la base de datos ni en el CRUD.
- **Asignación de `tipo_registro`.** `REGISTRO_MANUAL` y `CARGUE_MASIVO` son constantes en `models/tipo_registro.go` de `cotizaciones_mid`. Ya no hay claves de configuración para este valor (decisión del 11 de diciembre). El cargue masivo está previsto para el siguiente sprint.
- **Base de #93.** Los ítems de la solicitud se implementan sobre el commit `e621bcd` de `cotizaciones_mid` (solicitud de #92), porque la solicitud de #92 es prerrequisito. Antes de implementar #93, #92 cambia `GET` y `PUT /v1/solicitud/:id` para recibir `hist_mst_solicitud_cotizacion.id`, como el resto de las rutas de versión. Los documentos requeridos de #96 son paralelos y no son base de #93. (Superado el 10 de diciembre: la base es el commit `5d9ad1f` de `cotizaciones_mid`, que ya incluye el cambio de identificadores de #92. La corrección de `RegistroActual` queda fuera de #93.)

## Decisiones de planeación (30/11/2026)

- **Base descartada:** `base_engine/*` de `agora_mid` es trabajo desechado. No se usa como fuente ni como base.
- **Fuente del CRUD:** `cotizaciones_crud`, según la versión que confirme el usuario.
- **Referencia para `agora_mid`:** registro de proveedores natural (issue 79).
- **Referencia para el MF:** `gestion_proveedores_cotizaciones_mf`, solo para el tratamiento de Cotizaciones. No es referencia para el registro de proveedores.
- **Repositorio del MF:** `gestion_proveedores_cotizaciones_mf`, que es el MF de Cotizaciones.
- **Rutas del MID:** se usa el plural `/v1/proveedores/...`. La forma singular
  `/v1/proveedor/consulta` no existe en el router de `agora_mid`. El MF la llamaba, y el commit `5cfece0` del MF la cambió al plural.
  Ver [registro de proveedores](registro-proveedores/avances-y-lecciones.md).
- **Motor de escritura:** está en `agora_mid`, en `helper/write_engine.go`, junto con `clients/`, `config/` y `responses/`. Las specs de proveedores
  todavía dicen que reutilizan `base_engine`; esa referencia está desactualizada.
- **`forma_pago`:** sin decidir. Hay dos lecturas en las issues. Una es un plan de la solicitud cuyos
  porcentajes suman exactamente 100 %, como el paso 4 de S-02 en [#33](https://github.com/udistrital/agora_documentacion/issues/33),
  la validación implementada en el MF y #68, #73 y #84. La otra son pagos registrados a proveedores,
  1:N, según la reunión de [#78](https://github.com/udistrital/agora_documentacion/issues/78) del
  28/11/2026. [#86](https://github.com/udistrital/agora_documentacion/issues/86) pide aprobación
  funcional y sigue abierta. La primera historia no implementa ninguna de las dos reglas.
  **Resuelto el 2 de diciembre:** el plan de pagos se registra completo desde el inicio, con validación de 100 %.
- **Lectura de catálogos y necesidades:** la hace el MF (decisión del 1 de diciembre). El MID consulta `parametros` solo para enriquecer campos, y escribe en proveedores, en cotizaciones y, ocasionalmente, en terceros.
- **Estimación:** la primera historia son 8 puntos (unos tres días), con el alcance de crear, actualizar, listar y ver detalle.
- **Alcance de la historia 1 (1 de diciembre):** crear, actualizar, listar y ver detalle. Quedan fuera el envío y la publicación a proveedores, la sugerencia de proveedores, el cargue masivo, la radicación, el historial de versiones (D7) y las decisiones. La captura de CIIU y SNIES sí entra.
- **Comentarios de issues:** se atenderán conforme avance el trabajo.

### Decisiones del 1 de diciembre (historia 1)

- **Terceros:** el MID no escribe en `terceros`. El responsable y el ordenador deben existir antes de la llamada.
- **Campos de cadena vacía:** `""` reemplaza el valor existente. El MF envía solo los campos modificados o el borrador completo.
- **Auditoría:** `UsuarioCreacionId` es nullable. Desde el 4 de diciembre, el PUT lo asigna solo cuando el registro no tiene valor; con valor, lo ignora. La documentación que dice que es obligatorio está desactualizada.
- **Respuesta del PUT:** igual que el POST, devuelve el objeto enriquecido.
- **`forma_pago`:** al final, los porcentajes suman 100 %. Sigue abierto si el plan se registra completo al inicio o si los pagos se registran conforme se hacen.
- **Reintentos:** ninguna especificación de `agora_mid` define reintentos automáticos. Ver `historia_1/spec_study.md`.
- **Abiertos:** tipos de datos de `plan_accion`, `numero_necesidad` y `criterio_seleccion`; fuente de la identidad del usuario; visibilidad del listado.

## Contenido

- [Plan de inventario y endpoints](cotizaciones/plan-endpoints-mid.md)
- [Modelo del CRUD, tablas y brechas](cotizaciones/modelo-y-alcance.md)
- [Avances y patrones de los endpoints de proveedores](registro-proveedores/avances-y-lecciones.md)
- [Estudio de specs de agora_mid para la historia 1](historia_1/spec_study.md)
- [Plan de ítems de la solicitud, #93 (referencia; la fuente de verdad es el change de OpenSpec `cotizaciones_mid:openspec/changes/registro-items-solicitud/`)](plans/issue-93/registro-items-solicitud/tasks.md)
- [Verificación en vivo del 10 de diciembre (grupos 1, 2, 6 a 8 y 9 a 11 de #93)](commentarios/verificacion/verificacion_10-12-2026.md)
- [Verificación final del 11 de diciembre (grupo 12 de #93: suite y verificación en vivo)](commentarios/verificacion/verificacion_11-12-2026-01.md)
- [Verificación de servicios y puertos del 11 de diciembre, y grupos 13 a 15 del MID](commentarios/verificacion/verificacion_11-12-2026-02.md)
- [Verificación en vivo de la API de ítems del MF, con restauración (11 de diciembre)](commentarios/verificacion/verificacion_11-12-2026-03.md)
- [Plan de ítems de la solicitud en el MF, #93 (`gestion_cotizaciones_mf`)](plans/issue-93/integracion-mf-items-solicitud/tasks.md)
- [Límite de 29 s de la llamada al serverless de cargue, #110](plans/issue-110/limite-tiempo-serverless.md)
- [Cargue masivo de ítems en el MF, #110 (plan sin spec)](plans/issue-110/cargue-masivo-mf/tasks.md)
- Cargue masivo de ítems en el MID, #110 (archivado el 16 de diciembre): `cotizaciones_mid:openspec/changes/archive/2026-12-16-cargue-masivo-items-solicitud/`
- [Verificación en la interfaz del cargue masivo, 17 de diciembre (ejecución parcial)](commentarios/verificacion/verificacion_16-12-2026-02.md)
- [Verificación de estados de cotización, 19 de diciembre (#124)](commentarios/verificacion/verificacion_19-12-2026-01.md)
- [Plan de estados de cotización en el CRUD, #124 (plan sin spec)](plans/issue-124/impl-estados-cotizacion/tasks.md)
- [Plan del MF con rutas con parámetros al final, #110 (plan sin spec)](plans/issue-110/refactor-rutas-parametros-final/tasks.md)
- Rutas con parámetros al final en el MID, #110 (archivado el 19 de diciembre): `cotizaciones_mid:openspec/changes/archive/2026-12-19-refactor-rutas-parametros-final/`
- [Verificación del MID con rutas nuevas, 19 de diciembre](commentarios/verificacion/verificacion_19-12-2026-02.md)
- [Verificación de interfaz del MF y equivalencia HTTP, 19 de diciembre](commentarios/verificacion/verificacion_19-12-2026-03.md)
- [Plan del MF para crear la modificación de una solicitud, #107 (plan sin spec)](plans/issue-107/crear-modificacion-solicitud/tasks.md)
- Modificación de solicitud en el MID, #107 (implementada y archivada el 21 de diciembre): `cotizaciones_mid:openspec/changes/archive/2026-12-21-crear-modificacion-solicitud/`
- [Verificación en vivo de apertura y edición/eliminación/cargue del 21 de diciembre](commentarios/verificacion/verificacion_21-12-2026-01.md)
- Listado de versiones y modificaciones en el MID, #107 (implementada y archivada el 24 de diciembre): `cotizaciones_mid:openspec/changes/archive/2026-12-24-listado-versiones-solicitud-cotizacion/`
- [Verificación de la implementación del listado y las modificaciones en el MID, 24 de diciembre](commentarios/verificacion/verificacion_24-12-2026-02.md)
- [Corrección de la apertura de la modificación en el MF, #107 (plan)](plans/issue-107/corregir-apertura-modificacion-mf/tasks.md)
- [Verificación de la apertura de la modificación en el MF, 28 de diciembre](commentarios/verificacion/verificacion_28-12-2026.md)

## Secuencia de lectura recomendada

1. Leer [#83](https://github.com/udistrital/agora_documentacion/issues/83) y
   acordar el alcance de entrega.
2. Confirmar las reglas de negocio y estados en
   [#34](https://github.com/udistrital/agora_documentacion/issues/34), el modelo
   refinado en [#73](https://github.com/udistrital/agora_documentacion/issues/73)
   y el contrato vigente del CRUD en
   [#78](https://github.com/udistrital/agora_documentacion/issues/78).
3. Usar los mockups de [#33](https://github.com/udistrital/agora_documentacion/issues/33)
   y las entregas del cliente ([#44](https://github.com/udistrital/agora_documentacion/issues/44),
   [#51](https://github.com/udistrital/agora_documentacion/issues/51),
   [#56](https://github.com/udistrital/agora_documentacion/issues/56),
   [#62](https://github.com/udistrital/agora_documentacion/issues/62) y
   [#74](https://github.com/udistrital/agora_documentacion/issues/74)) para
   derivar operaciones de negocio, no rutas uno-a-uno por pantalla.
4. Antes de implementar, resolver las brechas de modelo descritas en
   [modelo-y-alcance](cotizaciones/modelo-y-alcance.md).
5. Especificar y probar el flujo completo MID–CRUD siguiendo las lecciones de
   [registro de proveedores](registro-proveedores/avances-y-lecciones.md).

## Repositorios y fuentes revisadas

- `cotizaciones_crud`: `database/agora_cotizaciones.dbml`, `database/agora_cotizaciones.sql`, `swagger/swagger.yml`, `routers/router.go`.
  Repositorio: https://github.com/udistrital/cotizaciones_crud
- `agora_mid`: `openspec/specs/registro-proveedor-natural/spec.md`, `openspec/specs/gestion-proveedores-crud-cliente/spec.md`, `swagger/swagger.yml`.
  Repositorio: https://github.com/udistrital/agora_mid
- `gestion_proveedores_cotizaciones_mf`: código del MF de Cotizaciones.
  Repositorio: https://github.com/udistrital/gestion_proveedores_cotizaciones_mf

Estas referencias apuntan a repositorios. El contrato aprobado debe confirmarse en el repositorio
antes de usarlo como contrato definitivo.
