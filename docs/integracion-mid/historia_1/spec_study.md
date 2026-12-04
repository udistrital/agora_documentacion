# Estudio de especificaciones de agora_mid para la historia 1

Fecha de corte: 1 de diciembre de 2026. Alcance: solo planeación. No se modificó código ni specs de `agora_mid`.

Las rutas sin prefijo de repositorio son relativas a `agora_mid` (rama de referencia `feature/issue-79/implementacion-endpoints-registro-proveedores`). Ver la convención de referencias en `README.md`.

## 1. Método y lectura

- **Procedencia verificada en git (1 de diciembre):** el árbol está en `feature/issue-79/implementacion-endpoints-registro-proveedores`, que es la rama de referencia que indica el plan. Cinco de las specs leídas solo existen en esa rama (`caracterizacion-*`, `consulta-proveedor`, `cuenta-bancaria-proveedor`, `registro-proveedor-juridica`). Las specs `gestion-proveedores-crud-cliente` y `terceros-crud-cliente` son idénticas a `develop`. `registro-proveedor-natural` no coincide con `develop` (616 líneas agregadas y 150 eliminadas), así que la versión leída no está integrada.
- **Descripción de las specs vigentes** (`openspec/specs/`, 8 archivos): propósito, alcance y excluidos de cada una.
- **Descripción de los cambios activos** que aún no están archivados (`openspec/changes/implementar-registro-natural-dominio-1/` y `implementar-registro-juridico-dominio-1/`): proposal.
- **Búsqueda por palabras clave** en todo `agora_mid`: reintento, retry, backoff, idempotencia, timeout, reconciliación, y nombres de host de configuración.
- **Lectura completa** de dos specs, porque son las más cercanas a la historia 1:
  - `registro-proveedor-natural`: escritura en cascada, envelope, códigos HTTP y reglas de identidad.
  - `gestion-proveedores-crud-cliente`: plantilla del cliente HTTP al CRUD.
- **Lectura completa** de `consulta-proveedor` (versión de `a7f205a`), porque sirve de modelo para listar y consultar detalle.
- **No leídas completas:** `caracterizacion-proveedor-natural`, `caracterizacion-proveedor-juridica`, `registro-proveedor-juridica`, `cuenta-bancaria-proveedor` y `terceros-crud-cliente`. Su descripción basta para decidir si cambian. Las reglas de escritura que la historia 1 necesita ya están en `registro-proveedor-natural`.

## 2. Política de reintento

**Respuesta corta:** no existe política de reintento automático en `agora_mid`. El MID no repite escrituras y el cliente HTTP hace una sola petición por invocación. La seguridad ante reintentos depende de que la escritura sea idempotente, y solo algunas lo son.

Evidencia:

| Fuente | Qué dice |
|---|---|
| `openspec/changes/archive/2026-11-19-agregar-servicio-terceros-crud/design.md`, línea 34 | "Reintentos, backoff, cache o circuit breaker" aparece como no objetivo. |
| `openspec/changes/archive/2026-11-23-refactorizar-peticiones-terceros-crud/design.md`, línea 40 | Mismo no objetivo. |
| `openspec/changes/archive/2026-11-23-registrar-proveedor-natural/design.md`, línea 186 | "No se reintenta automáticamente, se registra la etapa y se devuelve el error". |
| `openspec/specs/registro-proveedor-natural/spec.md`, sección de errores | "No repetir automáticamente una escritura confirmada". Un fallo tras una escritura exitosa responde `206`. |
| `openspec/specs/gestion-proveedores-crud-cliente/spec.md` | "Una sola petición por invocación, también cuando falle la decodificación de la respuesta". |
| `clients/http_client.go`, línea 38 | Cliente con `Timeout: 30 * time.Second`. La variable `HTTP_CLIENT_TIMEOUT` se retiró en el refactor del 23/11. |
| `services/write_resolver.go`, `config/relaciones.go` | El motor resuelve primero si el registro existe por clave natural (`numero + tipo_documento_id` en `datos_identificacion`) antes de crear. Por eso un reintento tras éxito parcial reutiliza el registro. |
| `openspec/specs/cuenta-bancaria-proveedor/spec.md`, línea 33 | "Segundo envío idéntico no crea ni actualiza". La idempotencia es por diseño del endpoint. |

Lo que esto implica para cotizaciones:

- **Actualizar borrador (PUT por id):** es idempotente. Repetir el mismo PUT deja el mismo estado.
- **Crear borrador (POST):** no es idempotente por clave natural. `mst_solicitud_cotizacion` solo tiene `id`. No hay clave natural para detectar un borrador ya creado, y dos borradores de contenido idéntico son legítimos. Esto no se resuelve por inspección; se maneja con el reencuadre de más abajo: la raíz se crea primero y aislada, el POST devuelve el id en éxito y no deja estado si falla, y el MID no reintenta.

Opciones consideradas para el equipo:

| Opción | Descripción | Costo |
|---|---|---|
| A. Clave de idempotencia | El MF genera un UUID por borrador y el MID busca por esa clave antes de crear. | Requiere una columna que el modelo no tiene. Es un cambio en el CRUD, que hoy no tiene cambios previstos. |
| B. Preflight de lectura | Antes de reintentar un POST, el MF (o el MID) lista los borradores del creador y busca uno reciente sin id conocido. | **Descartada.** No puede distinguir un reintento de un segundo borrador legítimo: dos borradores del mismo creador pueden tener contenido idéntico y ser válidos. El contenido no es clave. |
| C. Sin reintento automático | El MF muestra el error y el usuario decide. Un fallo a mitad de la cadena puede dejar filas huérfanas. | Ninguno en el código, pero exige una política de limpieza o de reanudación. |

Reencuadre de la creación (2 de diciembre): la creación del borrador se hace por
pasos, y el id confirma la existencia en cada eslabón. La raíz
`mst_solicitud_cotizacion` (solo `id` y auditoría) se crea primero y de forma
aislada; el histórico `hist_mst_solicitud_cotizacion` se crea después y cuelga
de ese id. En ambos POST, si la escritura tiene éxito el MID devuelve el id
generado; si falla, no hay id ni registros que dependan de él, así que no hay
estado parcial que recuperar y reintentar ese POST es inocuo (no duplica,
porque el intento fallido no dejó nada). El MF conserva el id devuelto (D-06) y
desde ese punto toda escritura va contra ese id: las actualizaciones son PUT
idempotentes por id.

Consecuencia: la raíz y el histórico no necesitan clave de idempotencia (A) ni
preflight (B). Lo que queda pendiente es la política de fallo parcial entre los
hijos posteriores (detalles, `forma_pago`, actividades, núcleos,
especificaciones) una vez el id ya existe: reanudar o limpiar sobre ese id. Es
un problema acotado a una solicitud ya identificable, no a la creación de la
raíz. La decisión de esa política queda abierta.

## 3. Inventario de specs

| Spec | Alcance | Endpoints o uso | Relación con historia 1 | Lectura |
|---|---|---|---|---|
| `registro-proveedor-natural` | Dominio 1 (`tercero` e identificación) | `POST /v1/proveedores/natural`, `PUT /v1/proveedores/natural/{terceroId}` | **Alta.** Es el patrón de escritura: envelope `utils_oas` v2, códigos 200/201/206, `Resultado.Creados/Reutilizados/Actualizados`, rama de identidad y ausencia de reintento. | Completa |
| `registro-proveedor-juridica` | Dominio 1 jurídico | `POST/PUT /v1/proveedores/juridica` | Baja. Replica al natural. | Descripción |
| `caracterizacion-proveedor-natural` | Dominio 2 | `POST` y `PUT` de caracterización | Baja. Muestra el PUT parcial y "crear o reutilizar" con `ProveedorWriteService`, que la historia 1 no usa. | Descripción |
| `caracterizacion-proveedor-juridica` | Dominio 2 jurídico | `POST` y `PUT` de caracterización | Baja. | Descripción |
| `cuenta-bancaria-proveedor` | Dominio 3 | `POST` y `PUT /v1/proveedores/cuenta-bancaria` | Nula. Escribe en `info_complementaria_tercero`, algo que la historia 1 no debe hacer. | Descripción |
| `consulta-proveedor` | Lectura agregada de proveedor | `POST /v1/proveedores/consulta` | **Media.** Modelo para la consulta de detalle: modo de búsqueda (`TerceroId`, `ProveedorId` o documento), `Fields`, 404 para inexistente, avisos `ambiguous_match` y errores 502/504. | Completa (2 de diciembre, tras `a7f205a`) |
| `gestion-proveedores-crud-cliente` | Cliente HTTP del CRUD de proveedores | Interno | **Alta.** Es la plantilla directa del cliente del CRUD de cotizaciones. | Completa |
| `terceros-crud-cliente` | Cliente HTTP del CRUD de terceros | Interno | **Media.** La historia 1 lo necesita para validar que el responsable y el ordenador existen (solo lectura). | Descripción |

Cambios activos que aún no se archivan:

| Cambio | Qué toca | Riesgo para la historia 1 |
|---|---|---|
| `implementar-registro-natural-dominio-1` | `main.go`, `routers/router.go`, `utils/response.go`, `config.Load`, `clients`, `config`, `helper`, `responses` | Ambos cambios tocan los mismos archivos compartidos. Hay que fijar el orden de integración. Su motor de escritura es código portado desde `base_engine` (ver sección 6). |
| `implementar-registro-juridico-dominio-1` | `services/tercero_write.go`, `controllers/proveedor_natural.go`, `main.go`, `routers/router.go` | Igual que el anterior. |

No hay spec para el cliente de parámetros, aunque el código ya tiene `services/parametros.go` y `services/catalogos_validacion.go`. Tampoco hay spec para la configuración de hosts.

## 4. Afectación de specs existentes por la historia 1

| Spec o artefacto | ¿Cambia? | Motivo | Acción |
|---|---|---|---|
| `registro-proveedor-natural` | No | El contrato de proveedores no cambia. | Ninguna en la historia 1. Opcional: extraer el envelope de `utils_oas` v2 a una spec compartida para no duplicarlo en cada dominio. Esto no es necesario para empezar. |
| `registro-proveedor-juridica` | No | Igual. | Ninguna. |
| `caracterizacion-*` | No | Igual. | Ninguna. |
| `cuenta-bancaria-proveedor` | No | Igual. | Ninguna. |
| `consulta-proveedor` | No | La historia 1 solo toma el patrón de lectura. | Ninguna. |
| `gestion-proveedores-crud-cliente` | No | La historia 1 no escribe en proveedores. | Ninguna. |
| `terceros-crud-cliente` | No | La historia 1 solo lee terceros. | Verificar que `GetOne` y `GetAll` cubren la validación de existencia del responsable y del ordenador. |
| Configuración de hosts (`config/config.go`, `.env.example`, sin spec) | **Sí** | La historia 1 necesita `CotizacionesCrudHost` (variable `COTIZACIONES_CRUD_SERVICE`). Hoy no existe. | Agregar la clave y documentarla en la spec del cliente nuevo. |
| Clave de parámetros (`config/config.go`) | Resuelta | Cadena real: `PARAMETROS_CRUD_SERVICE` → `conf/app.conf` → `config.Load` → `urls["parametros"]` → inyección en `NewParametrosService` (`main.go`). `ParamtrosCrudHost` es una errata en `conf/app.conf` y en los cambios activos; las specs publicadas usan `PARAMETROS_CRUD_SERVICE`. | El `ParametrosService` recibe la URL base inyectada; no lee una clave. No requiere acción para `parametros-crud-cliente`. |

## 5. Specs que deben crearse

Cada capacidad nueva se escribe dentro de un cambio OpenSpec (`openspec/changes/<nombre>/specs/<capacidad>/spec.md`), y se archiva al terminar, siguiendo el procedimiento del plan (sección 5 de `plan.md`).

| Capacidad nueva | Contenido | Tomada de | Estado |
|---|---|---|---|
| `cotizaciones-crud-cliente` | Cliente HTTP para los recursos del CRUD de cotizaciones: `GetAll`, `GetOne`, `Post` y `Put`, con `context.Context`, host `CotizacionesCrudHost`, traducción de resultados (200–226, 204, rechazo, no decodificable, sin respuesta) y errores públicos neutros. | `gestion-proveedores-crud-cliente` | Redactada y validada en el cambio `cotizaciones-cliente-crud`. |
| `parametros-crud-cliente` | Capacidad **descriptiva** del `ParametrosService` ya existente (`services/parametros.go`): validar existencia y vigencia, validar por tipo, resolver por código y tipo con desambiguación por menor Id, distinguir `404` (ausencia) de error de dependencia (fallo), y caché con vencimiento. Es solo lectura. No es un cliente HTTP genérico gemelo de `terceros-crud-cliente`: el `ParametrosService` usa `clients.HTTPClient` con `BaseURL` inyectada. | El código existente (`services/parametros.go`) | Redactada y validada en el cambio `cotizaciones-cliente-crud`. |
| `solicitud-cotizacion-borrador` | `POST` para crear y `PUT` para actualizar un borrador. Incluye: regla de objeto completo (el MF envía el objeto completo; `""` y `null` son valores finales), bloques del payload, identidad en la raíz como `TerceroId`, validación de existencia de responsable y ordenador por lectura, orden maestro-antes-que-detalle, enriquecimiento con parámetros, respuesta enriquecida en POST y PUT, códigos 200/201/400/404, y fallo sin reintentos. | `registro-proveedor-natural` (escritura y envelope) | Desbloqueada por las decisiones del 2 de diciembre. Depende de los cambios de modelo del CRUD acordados (nullable, autorreferencia, documento). |
| `consulta-solicitud-cotizacion` | `GetAll` de listado con filtros (vigencia, unidad ejecutora, estado, tipo, búsqueda libre), paginación base 0, y `Get` de detalle con ítems, contratación y pago, segmentación, documentos e historial, expandiendo todo parámetro. Solicitud inexistente responde 404. | `consulta-proveedor` | Desbloqueada: visibilidad creador/encargado y ruta definidas (2 de diciembre). |

Puntos que cada spec debe contener, por escenario WHEN/THEN:

- **`cotizaciones-crud-cliente`:** host ausente responde 500 sin petición; petición llega solo al host de cotizaciones; `Put` usa `PUT`, no `PATCH`; payload no serializable no hace petición; respuesta no decodificable se trata como fallo.
- **`parametros-crud-cliente`:** la búsqueda por `CodigoAbreviacion` con `Activo:true`; un catálogo que no responde es fallo y no ausencia; el enriquecimiento no crea parámetros.
- **`solicitud-cotizacion-borrador`:** POST válido crea y responde 201 devolviendo el id; PUT sobre borrador inexistente bien formado responde 404; el MF envía el objeto completo y `""`/`null` se escriben tal cual; responsable u ordenador inexistente no escribe; el maestro se crea antes que los detalles; la respuesta de PUT tiene el objeto enriquecido; un registro que falla responde fallo sin reintentos.
- **`consulta-solicitud-cotizacion`:** paginación base 0; filtros vacíos equivalen a "todos"; solicitud inexistente responde 404; el creador ve sus solicitudes y el encargado las que le corresponden; se expande todo parámetro.

Orden sugerido de cambios OpenSpec:

1. `cotizaciones-cliente-crud`: `cotizaciones-crud-cliente` y `parametros-crud-cliente`. Son la base de todo lo demás.
2. `crear-actualizar-borrador-cotizacion`: `solicitud-cotizacion-borrador`.
3. `consultar-solicitud-cotizacion`: `consulta-solicitud-cotizacion`.

Cada cambio sigue el procedimiento del plan: proposal, specs, design (con la decisión de idempotencia y el manejo de fallos), tasks con escenarios, verificación con `go build`, `go test` y `go vet`, archivo y actualización de `openspec/specs/`.

## 6. Bloqueos antes de escribir los specs de escritura

| Tema | Bloquea | Estado |
|---|---|---|
| Cronología de `forma_pago` | DTO de pagos en `solicitud-cotizacion-borrador`. | Cerrada (2 de diciembre): el plan de pagos se registra completo desde el inicio, con validación de 100 %. |
| Idempotencia del POST | Política de fallo parcial entre los hijos de una solicitud ya identificable. | Reencuadrado (sección 2). La raíz y el histórico no necesitan idempotencia: el POST devuelve id en éxito y no deja estado si falla. Opción B descartada. Queda abierta solo la política de huérfanos entre hijos, con id ya conocido. |
| Fuente de la identidad del usuario (duda 8) | Auditoría (`usuario_creacion_id`). | Cerrada: el MF incluye el `terceroId` en el cuerpo, como en proveedores; es el actor de auditoría. No aporta clave natural al borrador. La visibilidad de consultas es la duda 9, aparte. |
| Visibilidad del listado (duda 9) | Spec `consulta-solicitud-cotizacion`. | Cerrada (2 de diciembre): el creador ve sus solicitudes; el encargado (ordenador) ve aquellas en que figura como encargado. No hay más reglas. El MF resuelve el tercero del encargado. |
| Tipos de `plan_accion`, `numero_necesidad` y `criterio_seleccion` (dudas 2, 4 y 5) | DTO de la necesidad. | Parcial. `plan_accion` sigue abierto (se revisa el 3 de diciembre). `tipo_necesidad` viene de SICAPITAL como agrupador. |
| Código del estado de borrador en `parametros` | Regla de que solo se editan borradores. | Abierto: los códigos de parámetros se mantienen abiertos por ahora y se definirán en archivo de configuración, para actualizarse luego. |
| Base del motor de escritura | El código de `clients`, `config`, `helper` y `responses` está en la rama de referencia, incluido el motor `helper/write_engine.go`. Verificado el 2 de diciembre: no está en `develop` ni en `origin/develop`. Difiere de `origin/base_engine/master` en 30 líneas de `helper/write_engine.go` (solo añade líneas). Los commits que tocan el motor (por ejemplo `24e677a`, `a2dc118`, `566e2cd`) siguen en la historia de la rama. `helper/write_engine.go` aparece por primera vez en `24e677a` (25/11/2026, "agregar primeros endpoints datos basicos"). El hash `0daf1f1` tiene el mismo mensaje y fecha, pero no está en ninguna rama: es probablemente el hash anterior al rebase. El plan descartó `base_engine/*` como fuente. | Decidir si el motor se mantiene en la rama de referencia. Si se descarta, la historia 1 escribe su cliente sin el motor. |
| Verbo de actualización | Verificado el 2 de diciembre: el CRUD de cotizaciones no tiene ruta `PATCH` (solo lo permite la configuración CORS). `helper/write_engine.go` documenta `WriteVerbUpdate` como PATCH, pero ningún código lo invoca. `clients/http_client.go` define `Patch`, sin usos en `services/`. | La historia 1 usa PUT con objeto completo. El MF envía el objeto completo en cada guardado; una versión se modifica con PUT hasta que cambie de estado y el id de la versión viaja en el cuerpo. Ver sección 9. |
| Convención de ruta | El listado podía ser `GET` con filtros o `POST` como `consulta-proveedor`. | Cerrada (2 de diciembre) para el maestro: la ruta es `mid/solicitud-cotizacion/[{id}[/detalle[/{id}]]]` con verbos `POST`, `GetAll`, `Get`, `Put` y `Delete`, con cuerpo completo en cada escritura. Superada para el listado el 3 de diciembre: las rutas son `/v1/solicitudes-cotizacion/solicitante/:terceroId` y `/encargado/:terceroId`. Una solicitud bien formada pero inexistente responde `404`. |

## 7. Discrepancias detectadas

- **Regla de datos en PUT.** El spec de proveedores dice que los campos no enviados se conservan. La historia 1 adopta la **regla de objeto completo** (reunión del 2 de diciembre): el MF envía siempre el objeto completo, con `""` y `null` como valores finales e intencionales. El MID no fusiona contra el estado previo; persiste lo recibido con `PUT`. Como todos los campos de `hist_mst_solicitud_cotizacion` pasan a nullable excepto `estado` (cambio de CRUD acordado, que sigue `NOT NULL` e inicia en Borrador), el objeto completo puede llevar `null` en cualquier campo. El spec de cotizaciones debe declarar esta regla y no heredar la de proveedores.
- **Clave de parámetros (resuelta).** La cadena real es `PARAMETROS_CRUD_SERVICE` → `conf/app.conf` → `config.Load` → `urls["parametros"]` → inyección en `NewParametrosService` (`main.go`). El `ParametrosService` recibe la URL base inyectada y no lee una clave. `ParamtrosCrudHost` es una errata en `conf/app.conf` y en los cambios activos de proveedores; las specs publicadas ya usan `PARAMETROS_CRUD_SERVICE`.
- **Errata en `DigitoVerificacion`.** El spec de proveedores pide corregir `DigitoVerficacion` en `config/terceros/objetos_datos_identificacion.yaml`. Esa corrección sigue pendiente en el código base que se use.
- **Detalle inexistente (resuelto).** Una solicitud bien formada pero inexistente responde `404` (decisión del 2 de diciembre). `payloads.md` ya se corrigió; se descarta la "respuesta nula".
- **Procedencia del motor.** El spec de `registro-proveedor-natural` y el proposal del cambio natural dicen que el motor se reutiliza desde `base_engine`. Esa referencia está desactualizada: el motor vive en `helper/write_engine.go` de la rama de referencia, y las specs no lo mencionan así. Como `base_engine/*` se descartó como fuente, la rama depende de una copia que no tiene origen claro en una rama vigente. Decidir si se conserva esa copia o se documenta como código propio de `agora_mid`.

## 8. Próximos pasos propuestos (solo planeación)

1. Decidir si el motor de escritura copiado desde `base_engine` se conserva en la rama de referencia. (La clave de parámetros ya está resuelta; ver secciones 4 y 7.)
2. Resolver las decisiones de la sección 6, empezando por la cronología de `forma_pago` y la idempotencia.
3. Registrar en #83 el repositorio destino y la rama de referencia, como pide el plan.
4. Hecho: el cambio `cotizaciones-cliente-crud` está implementado, verificado y archivado en `agora_mid:openspec/changes/archive/2026-12-03-cotizaciones-cliente-crud/`. Sus specs están en `agora_mid:openspec/specs/cotizaciones-crud-cliente/` y `agora_mid:openspec/specs/parametros-crud-cliente/`. El código está en la rama `feature/issue-83/cliente-cotizaciones-crud`, sin integrar en `develop`.

## 9. Comportamiento verificado del CRUD de cotizaciones (2 de diciembre)

Pruebas contra el CRUD local (`localhost:8080`) y la base `cotizaciones_db`. Se usó el registro `hist_mst_solicitud_cotizacion` con `id` 1 y se restauró al terminar.

| Comportamiento | Resultado observado | Consecuencia para la historia 1 |
|---|---|---|
| `PUT` con un campo opcional omitido | `200`. El campo queda en `NULL` (`CriterioSeleccion`, `PlanAccionId`). | El MID debe leer, fusionar y enviar el objeto completo. |
| `PUT` con `null` en campo obligatorio | `400`: "the field X is required and cannot be null". | Coincide con los obligatorios del modelo. |
| `PUT` con `""` en campo obligatorio | `400`: "the field X cannot be empty". | Coincide con D-08 para obligatorios. |
| `PUT` con `""` en campo opcional | `200`. Se guarda `""`. | Es el reemplazo intencional de D-09. |
| `PATCH` | No existe ruta. | No hay actualización parcial en el CRUD. |
| Filtro exacto `query=Campo:valor` | Coincidencia exacta. `Titulo:X` no coincide con `x`. | Igualdad. |
| Filtro parcial `query=Campo__icontains:valor` (también `__contains`, `__startswith`) | Filtra por texto parcial. Término ausente: `Total: 0`. | Sirve para la búsqueda libre del listado. |
| Orden, límite y desplazamiento | `sortby`, `order`, `limit` (por defecto 10), `offset`. La respuesta incluye `Total`. | Sirve para paginación y total. |
| `GET` de id inexistente o no numérico | `404`. | Coincide con la respuesta esperada del detalle. |
| Campo de filtro inexistente (`query=NoExiste:1`) | `500` con página HTML de error. | El MID debe validar los campos de filtro antes de llamar al CRUD. |
| `PUT` de id inexistente con cuerpo incompleto | `400`, no `404`: los obligatorios se validan antes de buscar el id. | El MID debe comprobar existencia antes de enviar el `PUT`, para devolver `404`. |
| `POST` con cuerpo inválido o vacío | `400` con sobre `{Data, Message, Status, Success}`. | Formato de error del CRUD. |

Patrón de escritura existente en `agora_mid`: el registro leído se copia con `clonarPayload` (`services/write_resolver.go`), se modifican los campos, y se envía con `Put`. Ejemplos: `services/caracterizacion_natural.go` y `services/caracterizacion_juridica.go`. Para cotizaciones, el MID necesita el mismo paso y la regla de `null` y `""` por campo.

Pendiente de verificar: el comportamiento de `PUT` en `gestion_proveedores_crud` y `terceros_crud`. Sus repositorios no están en el entorno local.
