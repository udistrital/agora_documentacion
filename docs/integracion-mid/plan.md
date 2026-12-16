# Plan de implementación del MID de Cotizaciones

Fecha de corte: 30 de noviembre de 2026.

Este documento describe cómo se implementará la lógica de negocio de Cotizaciones en `agora_mid` y cómo el MF reemplazará sus servicios simulados por llamadas a ese MID. Describe las piezas, sus interacciones, las funcionalidades pendientes y el procedimiento para definir cada contrato. Los demás documentos de este directorio aportan el detalle de fuentes y de modelo; este documento los usa como referencia.

## 1. Alcance

- **Dentro del alcance:** operaciones de negocio del MID para solicitudes de cotización, su composición sobre el CRUD de Cotizaciones y la integración del MF con esas operaciones.
- **Fuera del alcance inicial del MID:** persona jurídica, envío y publicación a proveedores, sugerencia de proveedores (decisión del 1 de diciembre). El cargue masivo de ítems entra en la issue #110 (decisión del 15 de diciembre), con lectura local del archivo en el MID y sin serverless (decisión del 16 de diciembre; ver la sección del 15 de diciembre de `README.md`). La lectura de catálogos y de necesidades la hace el MF. El MID consulta `parametros` solo para enriquecer campos.
- **Cambios de modelo del CRUD acordados (2 de diciembre), pendientes de implementar por el equipo del CRUD:** `hist_mst_solicitud_cotizacion` con todos los campos nullable excepto `estado` (que sigue `NOT NULL` e inicia en Borrador), campo autorreferencial a la versión en el histórico `mst`, tabla `documento` con tabla de rompimiento (metadatos en `gestor_documental`), y tabla `documentos_requeridos` asociada a `mst_solicitud_cotizacion` con bandera obligatorio/complementario y descripción. La historia 1 del MID depende de estos cambios.
- **Pendiente de decisión:** subsanaciones, estudios de mercado y modificaciones completas. El modelo no tiene tablas para ellos.

## 2. Piezas y responsabilidades

| Pieza | Repositorio | Responsabilidad | Estado actual |
|---|---|---|---|
| Componentes del solicitante y proveedor | `gestion_proveedores_cotizaciones_mf` | Pantallas y formularios. No conocen HTTP. | Operan con datos simulados. |
| `SolicitudesService` (abstracta) | MF, `src/app/modules/cotizaciones/services/solicitudes.service.ts` | Contrato de datos que usan las pantallas. | Definida, con métodos abstractos para listar, obtener, guardar, cancelar, respuesta y decisión. |
| `SolicitudesServiceMock` | MF | Implementación simulada enlazada en `cotizaciones.module.ts`. | Activa. |
| `SolicitudesServiceHttp` | MF (por crear) | Implementación que llama al MID mediante `HttpClient`. | No existe. |
| Controladores | `agora_mid:controllers/` | Leen la petición, validan formato, pasan `context.Context` y arman el envoltorio. | Solo existe `ProveedorNaturalController`. |
| Coordinación | `agora_mid:services/` | Orden de lecturas y escrituras, validación de negocio, transiciones de estado y composición de la respuesta. | Solo existen las de registro de proveedores. |
| Clientes HTTP del CRUD | `agora_mid:services/` | Operaciones `GetAll`, `GetOne`, `Post` y `Put` contra cada recurso. | Existen para terceros y proveedores. Cotizaciones: implementado en la rama `feature/issue-83/cliente-cotizaciones-crud` (`GetAll`, `GetOne`, `Post` y `Put`, verificado en vivo). No está integrado en `develop`. |
| CRUD de Cotizaciones | `cotizaciones_crud` (rama `feature/78-nuevo-modelo`, PR abierto) | Recursos genéricos `/v1/<recurso>/` y `/v1/<recurso>/{id}` sobre las 20 tablas. | Sin cambios previstos. |
| Parámetros | `parametros` | Catálogos de estado, tipo de necesidad, forma de pago, CIIU, UNSPSC y SNIES. | Servicio externo. |
| Terceros y proveedores | `terceros_crud`, `gestion_proveedores_crud` | Persona, identificación y proveedor. | Servicios externos, con clientes en `agora_mid`. |
| OIKOS | Externo | Dependencias y unidades ejecutoras. | Lo consume el MF hoy. |
| SICAPITAL | Externo (`sicapital.udistrital.edu.co/ws/presupuesto`) | Necesidad, CDP y presupuesto. | Lo lee el MF y entrega los datos al MID (decisión del 1 de diciembre). El cruce actual del MF es simulado. |
| Nager.Date | Externo público | Festivos para calcular cierres. | Lo consume el MF y se queda en el MF (decisión del 1 de diciembre). |
| Gestor documental | `gestor_documental` (externo) | Dueño del UUID y de los metadatos de cada documento. El CRUD guardará los UUID/enlaces en la tabla `documento` (cambio acordado, pendiente). | Integración pendiente. |

### 2.1 Interacción entre piezas

```text
Pantallas (MF)
   │  SolicitudesService (abstracta)
   ▼
SolicitudesServiceHttp (MF, por crear)
   │  HTTP /v1/cotizaciones/... (MID)
   ▼
Controladores (agora_mid:controllers/)
   │  context.Context
   ▼
Coordinación (agora_mid:services/)  ──►  Parámetros, terceros, proveedores, OIKOS, SICAPITAL
   │  GetAll / GetOne / Post / Put
   ▼
CRUD cotizaciones_crud  ──►  PostgreSQL (esquema cotizaciones)
```

Regla de capas: el MF no escribe tablas ni coordina CRUDs. El controlador no secuencia llamadas. La coordinación decide el orden, interpreta cada respuesta y devuelve el resultado de negocio.

### 2.2 Cambios por repositorio

**`agora_mid`**

- Controladores nuevos bajo `/v1/cotizaciones/` (uno por operación de negocio o agrupados por recurso, según la aprobación del inventario).
- Coordinación nueva en `services/` con una función por operación, siguiendo el patrón de `registro_proveedor_natural.go`.
- Cliente HTTP del CRUD de Cotizaciones, con su host en configuración (`CotizacionesCrudHost`, variable `COTIZACIONES_CRUD_SERVICE`). **Implementado** en `agora_mid:services/cotizaciones.go` (rama `feature/issue-83/cliente-cotizaciones-crud`), siguiendo `terceros.go` y `gestion_proveedores.go`. Las specs `cotizaciones-crud-cliente` y `parametros-crud-cliente` quedaron publicadas en `openspec/specs/` al archivar el cambio `cotizaciones-cliente-crud`. Falta todo lo que sigue en esta lista: coordinación, controladores, rutas, modelos y swagger.
- Modelos de entrada y salida en `models/`.
- Ruta en `routers/router.go` bajo el namespace `/v1`.
- Pruebas con `httptest` por cada CRUD consumido, y actualización de `swagger/swagger.yml`.

**`gestion_proveedores_cotizaciones_mf`**

- Rama de referencia para tratar Cotizaciones: `feature/issue-67/integracion-mid-agora`.
  Es solo referencia del tratamiento de Cotizaciones; el código de Cotizaciones de esa rama
  sigue con datos simulados.
- `SolicitudesServiceHttp` que implementa `SolicitudesService` y usa `HttpClient`.
- Cambio de enlace en `cotizaciones.module.ts` de `SolicitudesServiceMock` a `SolicitudesServiceHttp`. Es el único punto de cambio de las pantallas.
- Las llamadas a SICAPITAL y a catálogos de `parametros` se quedan en el MF (decisión del 1 de diciembre). El MID no llama a SICAPITAL.
- Configuración de hosts por entorno, sin URLs fijas en el código.

**`cotizaciones_crud`**

No se agregan endpoints para la clasificación de la solicitud. El endpoint `por-tipo` se aplicó en el PR #6 de `cotizaciones_crud` (https://github.com/udistrital/cotizaciones_crud/pull/6), que no se fusionará a `develop`. Se descartó el 9 de diciembre porque `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id` (antes `tipo_necesidad_id`, por un error de migración) puede guardar la clasificación de la solicitud (8213, 8214 u 8215). Con ese campo, el MID mantiene la clasificación y el filtro usa el listado genérico del maestro, a través del MID (ver sección 3.1).
- Si una operación necesita una consulta expandida o una escritura en cascada que el CRUD no expone, el cambio se decide en la historia correspondiente.

## 3. Operaciones de negocio y funcionalidades pendientes

Los nombres de operación son candidatos. Los métodos, rutas y DTO se aprueban antes de implementar.

### 3.1 Primera historia (8 puntos, unos tres días)

Solicitud en borrador: crear, actualizar, listar y consultar detalle.

| # | Operación candidata | Escrituras o lecturas | Dependencias | Pendiente |
|---|---|---|---|---|
| Solicitud | Crear borrador | Raíz `mst_solicitud_cotizacion` (con `TerceroId` en la raíz), snapshot `hist_mst_solicitud_cotizacion`, detalles `hist_det_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion`, `forma_pago`, actividades, núcleos y especificaciones. | Parámetros (catálogos), terceros (responsable y ordenador, solo lectura), OIKOS (dependencia). | El maestro se crea antes que los detalles. Si un registro falla, se responde fallo al MF, sin reintentos. Queda la política de huérfanos entre hijos; ver `historia_1/spec_study.md`, sección 2. |
| 2 | Actualizar borrador | `PUT` sobre la versión vigente con el id de la versión en el cuerpo; la versión se modifica hasta que cambie de estado. | Mismas que la 1. | Regla de objeto completo: el MF envía el objeto completo y `""`/`null` son valores finales (2 de diciembre). Un solo usuario modifica a la vez; sin concurrencia. |
| 3 | Listar solicitudes | Lectura de maestro y snapshot vigente, con filtros, orden y paginación. El filtro por tipo consulta `TipoBienServicioId` del maestro vigente (valores 8213, 8214 u 8215). | Visibilidad: creador ve las suyas; encargado las que le corresponden. | Rutas `/v1/solicitudes-cotizacion/solicitante/:terceroId` y `/encargado/:terceroId` (decisión del 3 de diciembre, ver `historia_1/payloads.md`, §4.3). |
| 4 | Consultar detalle | Lectura de snapshot, detalles, pagos, segmentación, documentos e invitaciones. | Expansión total de parámetros; el CRUD expande las FK y el MID compone. | Solicitud inexistente responde `404`. |

**Clasificación de la solicitud (decisión del 9 de diciembre).** El MID mantiene `TipoBienServicioId` (columna `tipo_bien_servicio_id`) en la versión vigente de `hist_mst_solicitud_cotizacion`. Lo calcula a partir de los detalles de la solicitud al crear, actualizar, agregar, modificar o eliminar un detalle:

- Solo detalles de bien (8213): la solicitud queda en 8213.
- Solo detalles de servicio (8214): la solicitud queda en 8214.
- Detalles de bien y de servicio: la solicitud queda en 8215.
- Sin detalles: NULL.

Los detalles guardan solo 8213 u 8214. Un detalle con 8215 se rechaza. El MID es el único escritor de este campo. El MF filtra el listado con la consulta del maestro a través del MID, sin un endpoint especial.

**Decisión resuelta:** el MF lee SICAPITAL y entrega los datos de necesidad al MID en creación y actualización. El CDP y el presupuesto no se guardan en el CRUD; los muestra el MF.

### 3.2 Historias posteriores

| Orden | Funcionalidad | Estado | Dependencias o bloqueos |
|---|---|---|---|
| 2 | Publicar solicitud y enviar invitaciones | Fuera de alcance (1 de diciembre) | Lógica particular de proveedores. Se retoma cuando se diseñe la arquitectura de cotizaciones. |
| 3 | Sugerir y confirmar proveedores elegibles | Fuera de alcance (1 de diciembre) | Sale del alcance. La captura CIIU/SNIES del paso 5 sí entra en la historia 1. |
| 4 | Registrar y actualizar oferta del proveedor | Pendiente | Verificar invitación y autorización. Escribe `mst_cotizacion`, `hist_mst_cotizacion`, `hist_det_cotizacion` y sus relaciones. Depende del servicio documental para `soporte_cotizacion`. |
| 5 | Foro de observaciones y respuestas | Pendiente | Plazos y visibilidad por rol. Escribe observaciones y respuestas. |
| 6 | Tablero, comparativo y detalle de oferta | Pendiente | Filtrar datos visibles por rol. Las reglas de cómputo y de orden deben aprobarse. |
| 7 | Decisión del solicitante | Pendiente | Una sola decisión pendiente por invitación. Escribe `decision_solicitante`, estado histórico y notificación. |
| 8 | Validación del ordenador | Pendiente | Asignación del ordenador. Evitar doble resolución. Escribe `validacion_ordenador` y estado histórico. |
| 9 | Subsanaciones, estudios de mercado y modificaciones completas | Bloqueado | Sin tablas dedicadas en el modelo. Hay que decidir si quedan fuera, si se representan con tablas existentes o si el CRUD se amplía. |
| 10 | Migrar SICAPITAL desde el MF al MID | Cancelada (1 de diciembre) | La lectura de SICAPITAL se queda en el MF. |
| 11 | Cablear el MF al MID en todas las pantallas | Pendiente | Historias 1 a 8 completas. Retirar `SolicitudesServiceMock` del módulo. |

Las historias 2 a 8 se estiman por separado, cuando el contrato de cada una esté definido.

## 4. Brechas de modelo que hay que resolver

1. **`forma_pago`: resuelta (2 de diciembre).** El plan de pagos se registra completo desde el inicio (plan de la solicitud), con validación de que los porcentajes sumen 100 %. Se descarta la variante de pagos 1:N conforme ocurren.
2. **Notificaciones.** `notificacion` no tiene vínculo directo con la solicitud desde #73. Definir cómo se correlacionan las de invitación, oferta, decisión y resultado. (Fuera de la historia 1.)
3. **Auditoría: resuelta (2 de diciembre).** `UsuarioCreacionId` es nullable y mutable. La identidad del usuario está en la raíz de la solicitud como `TerceroId`; el MF la incluye en el cuerpo y el MID la usa como actor de auditoría. La documentación de #78 y del spec de proveedores que dice lo contrario está desactualizada.
4. **Histórico: resuelto (2 de diciembre), con cambios de CRUD acordados.** Todos los campos de `hist_mst_solicitud_cotizacion` pasan a nullable, excepto `estado`, que sigue `NOT NULL` y la creación inicia en Borrador (acordado, pendiente de implementar en `cotizaciones_crud`). Una versión se modifica con `PUT` hasta que cambie de estado; el id de la versión viaja en el cuerpo. El histórico `mst` tendrá un campo autorreferencial a la versión sobre la que se escribe (acordado, pendiente). `hist_det` no se origina antes que `hist_mst`: el MID garantiza el maestro antes de postear los detalles.
5. **Documentos: cambio de CRUD acordado (2 de diciembre), pendiente.** Se crea una tabla `documento` con los UUID/enlaces y una tabla de rompimiento hacia solicitudes/cotizaciones; los metadatos viven en el servicio externo `gestor_documental`, dueño del UUID.
6. **Subsanación, estudios y modificaciones.** Ver la historia 9.
7. **Filtro por tipo: resuelto (9 de diciembre).** El MID clasifica la solicitud en `TipoBienServicioId` (8213, 8214 u 8215) a partir de sus detalles, y el MF filtra por ese campo. Se descarta el endpoint `por-tipo` del CRUD. Ver sección 3.1.

## 5. Procedimiento de definición de un contrato

El procedimiento sigue el que se aplicó al registro de proveedores natural (`agora_mid:openspec/changes/archive/2026-11-23-registrar-proveedor-natural/`). Ese cambio se hizo con OpenSpec, con esquema `spec-driven`. Su `config.yaml` pide escenarios WHEN/THEN, identificar la fuente de cada contrato externo y dejar explícitas las decisiones pendientes.

1. **Registrar el alcance en #83.** Repositorio `agora_mid`. La rama de trabajo se
creará desde la rama de referencia `feature/issue-79/implementacion-endpoints-registro-proveedores` (PR #7 abierto). La crea el equipo, no este plan. Luego, inventario y estimación.
2. **Proposal por historia.** Qué cambia, por qué, qué se reutiliza, qué queda fuera de alcance y la decisión pendiente que bloquea la implementación. Ejemplo: `registrar-proveedor-natural/proposal.md`.
3. **Specs por capacidad.** Cada capacidad nueva con escenarios WHEN/THEN. Distinguir el resultado del CRUD del resultado que recibe el consumidor. Ejemplo: `specs/registro-proveedor-natural/spec.md`.
4. **Design.** Ubicación de la coordinación, configuración de hosts, timeout, cancelación, tratamiento de errores, estado HTTP y qué ocurre si una escritura remota no devuelve respuesta. Ejemplo: `registrar-proveedor-natural/design.md`, que dedica una sección a las ramas de decisión investigadas.
5. **Resolver las decisiones abiertas antes de Apply.** En el registro de proveedores, la decisión entre crear tercero y tercero existente sin identificación activa se resolvió con investigación y quedó documentada en `design.md` y `tasks.md` antes de implementar.
6. **Tasks con escenarios verificables.** Cada tarea cita el escenario que cubre. Incluir una matriz de casos por llamada: con un `httptest.NewServer` por CRUD, registrar método, ruta y cuerpo de cada llamada, y verificar el número de escrituras. Ver la matriz de `tasks.md` del registro de proveedores.
7. **Apply y verificación.** `go build ./...`, `go test` de los paquetes del cambio y `go vet`.
8. **Archivar y actualizar specs.** Mover el cambio a `archive/` y publicar la spec en `openspec/specs/`.
9. **Cerrar la historia en GitHub.** Actualizar la issue con endpoints, pruebas y pendientes, sin marcar como integrado lo que no se probó contra el CRUD.

Para el MF no existe OpenSpec. Se usan las tareas de la historia y la matriz de pruebas del componente o servicio afectado.

## 6. Pruebas

- **Unitarias de la coordinación.** Con clientes simulados. Cubren las ramas de decisión y la composición de respuesta.
- **Integración MID-CRUD.** Con un CRUD real en base aislada, siguiendo el entorno de #66 (dos PostgreSQL, CRUD y MID). Datos sintéticos. El test debe impedir que las escrituras salgan del entorno.
- **Fallos.** Caída de cada dependencia en cada etapa, respuesta no decodificable, dato inexistente, acceso cruzado entre proveedores y reintento tras éxito parcial.
- **Lectura posterior.** Después de cada escritura, leer el recurso y comparar las relaciones en la base.
- **MF.** Pruebas del `SolicitudesServiceHttp` con `HttpTestingController`. Verificar que la pantalla no cambia al reemplazar el servicio.

## 7. Reglas de contrato que se deben cumplir

- Un GET fallido no es ausencia de registro. Se verifica que la consulta fue exitosa antes de crear.
- Solo se propagan IDs de respuestas confirmadas. Nunca se usa `0`.
- Una escritura parcial no se presenta como éxito. Cada etapa reporta su estado.
- Una escritura confirmada no se repite automáticamente.
- En creación y actualización, el MF envía el objeto completo y todos los valores son finales e intencionales, incluidas la cadena vacía (`""`) y `null` (regla de objeto completo, reunión del 2 de diciembre, que reemplaza la regla de omisión). El CRUD de cotizaciones reemplaza el registro en cada `PUT` y no tiene `PATCH`; el MID persiste el objeto completo recibido.
- La respuesta indica qué registros se crearon, reutilizaron o actualizaron.
- `Numero` de documento se maneja como string.
- Valores numéricos con precisión (`valor_unitario`, `iva`, `porcentaje_pago`) no se redondean en el MID.
- El MID no crea parámetros ni duplica datos de terceros o proveedores.
- El `PUT` del CRUD acepta cambiar `UsuarioCreacionId`. Verificado el 3 de diciembre: un `PUT` con `UsuarioCreacionId: 99` sobre un registro creado por el usuario 7 lo dejó en 99, tanto con el cliente del MID como por HTTP directo. El cliente de transporte no lo impide. La coordinación debe leer el registro, conservar `UsuarioCreacionId` y enviar el objeto completo. Ver `commentarios/verificacion/verificacion_03-12-2026.md`.
- Las rutas de proveedores del MID usan plural (`/v1/proveedores/...`). El cliente del MF
  llamaba `/v1/proveedor/consulta` (singular), que no existe en el router. El commit `5cfece0`
  de `gestion_proveedores_cotizaciones_mf` lo cambió al plural.

## 8. Riesgos y decisiones abiertas

| Tema | Riesgo | Decisión requerida |
|---|---|---|
| Origen de necesidad, CDP y presupuesto | Resuelto: el MF lee SICAPITAL y entrega los datos. El CDP no se persiste. | Ninguna para la historia 1. |
| Fallo a mitad de escrituras de un borrador | Reencuadrado (2 de diciembre): el id confirma existencia. La raíz y el histórico se crean primero y, si fallan, no dejan estado. Si un registro falla, el MID responde fallo al MF, sin reintentos. | Política de huérfanos entre los hijos, con el id ya conocido. |
| `forma_pago` | Resuelto (2 de diciembre): el plan de pagos se registra completo desde el inicio, con validación de 100 %. | Ninguna para la historia 1. |
| Notificaciones | Imposible correlacionar invitaciones y decisiones. | Modelo de correlación. |
| Ruta de #78 | Sin PR integrado, el contrato puede cambiar. | Esperar integración o fijar el commit de referencia. |
| Subsanaciones y estudios | Sin persistencia. | Historia 9. |
| Nager.Date | Dependencia pública que el MF llama directo. | Se queda en el MF (decisión del 1 de diciembre). El MID no consulta festivos. |
| Búsqueda libre del listado (bloqueante) | El CRUD no tiene OR entre campos. Verificado el 3 de diciembre: `__in` aceptaba un solo valor. Desde el 4 de diciembre (cambio pendiente), `|` es OR dentro de un mismo campo. | Revisar con el equipo: consultas por campo en el MID, búsqueda solo por título o campo combinado en el CRUD. Ver `historia_1/payloads.md`, §4.3. |
| Filtro de bien o servicio del listado | Resuelto (9 de diciembre): el MID escribe la clasificación en el maestro (8213, 8214 u 8215) al registrar detalles. | Pendiente en la historia 1: implementar la escritura de la clasificación y su prueba de integración. |

## 9. Referencias

- Issue de destino: [#83](https://github.com/udistrital/agora_documentacion/issues/83).
- Modelo y reglas: #34, #73 y #78.
- Cliente y entregas: #44, #51, #56, #62 y #74.
- Registro de proveedores, patrón de referencia: #65, #66, #75, #79, #81 y #85.
- Specs del registro de proveedores (rama de referencia `feature/issue-79/implementacion-endpoints-registro-proveedores`): `agora_mid:openspec/specs/registro-proveedor-natural/spec.md` y `agora_mid:openspec/specs/gestion-proveedores-crud-cliente/spec.md`.
- Modelo del CRUD (rama `feature/78-nuevo-modelo`): `cotizaciones_crud:database/agora_cotizaciones.dbml`. Un subconjunto generado de la misma fuente está en `esquemas/agora_cotizaciones.dbml`.
