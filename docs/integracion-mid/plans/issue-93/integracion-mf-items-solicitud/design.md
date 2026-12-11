# Diseño: integración del MF con los ítems de la solicitud

## 1. Alcance y orden de ejecución

El plan tiene dos partes, en este orden:

1. **Cambio en el MID.** Agregar `MaxDetSolicitudCotizacionId` a la respuesta de `GET /v1/solicitud/{hist_mst_id}`. Va primero. Su texto se registrará en el delta de `solicitud-cotizacion` del change abierto del MID (`cotizaciones_mid:openspec/changes/registro-items-solicitud/`) cuando se termine este plan, según el flujo de OpenSpec. Este documento describe el comportamiento; no actualiza el change del MID.
2. **Integración del MF.** Solo ítems (detalles). Las demás pestañas siguen en mock.

## 2. Identificadores

- `mst_id` es `mst_solicitud_cotizacion.id`: identificador único de la solicitud.
- `hist_mst_id` es `hist_mst_solicitud_cotizacion.id`: identificador de una versión concreta de esa solicitud.
- El `{id}` de las rutas de ítems es `hist_mst_id`. El MID obtiene la raíz desde ese registro.
- Cada ítem se identifica con `hist_det_solicitud_cotizacion.id` como `{detalleId}`.
- El MF no envía `mst_id` en ninguna operación de ítems. El `hist_det` copia el `mst_solicitud_cotizacion_id` desde la versión de la ruta.

## 3. Cambio en el MID: `MaxDetSolicitudCotizacionId`

Decisión cerrada (opción B).

- `GET /v1/solicitud/{hist_mst_id}` agrega `Data.MaxDetSolicitudCotizacionId`.
- Su valor es el máximo de `det_solicitud_cotizacion_id` de todos los `hist_det` con el mismo `mst_solicitud_cotizacion_id` que la versión consultada.
- No filtra por relaciones activas, por estado del ítem ni por versión. Sin ítems vale 0.
- El MF lo usa para asignar `DetSolicitudCotizacionId` de un ítem nuevo como `MaxDetSolicitudCotizacionId + 1`. Lo lee antes del primer `POST` del ítem. Los reintentos de ese mismo ítem reutilizan el identificador (sección 10).

## 4. Estado actual del MF

Repositorio `gestion_cotizaciones_mf`, rama `feature/issue-93/integracion-mid-detalle-solicitud`, HEAD `ee5ddde`, igual a `develop`, árbol limpio. Las líneas son aproximadas.

| Pieza | Archivo | Rol actual |
|---|---|---|
| Ruta de la pestaña | `src/app/modules/cotizaciones/solicitante/pages/detalle-solicitud/detalle-solicitud-routing.module.ts` | Ruta `items` dentro de `solicitudes/:id`. |
| Resolver | `.../resolvers/solicitud.resolver.ts` | Llama `SolicitudesService.obtenerPorId(id)`. |
| Store | `.../detalle-solicitud/solicitud-detalle.store.ts` | Guarda el `SolicitudDetalle` para las pestañas. |
| Pestaña de ítems | `.../detalle-solicitud/pestanas/items/pestana-items.component.ts` | Lee `solicitud.items` y filtra, busca y pagina en cliente. |
| Mock de lectura | `src/app/modules/cotizaciones/services/solicitudes.service.ts`, `SolicitudesServiceMock.obtenerPorId` | Busca la fila por id tipo `SOL-2026-XXXX`. |
| Ítems del mock | mismo archivo, `itemsSolicitud()` (~2896) y `ITEMS_MOCK` | Devuelve 18 ítems para borradores con expediente. |
| Armado del detalle | mismo archivo, `comoDetalle()` (~4583) y `datosEdicionDesdeDetalle()` (~4375) | Toma `items` del mock o de la edición. |
| Paso 3 | `.../asistente-solicitud/paso-3-items/paso-items.component.ts` | `agregarItem()` (~414), `editarItem()` (~492), `eliminarItem()` (~482), `cargarItems()` (~588). Solo modifican el formulario local. |
| Catálogo de unidades | `paso-items.component.ts` (~206) | `obtenerCatalogoParametro("U_COMERCIO")`. |
| Sincronización con MID | `.../asistente-solicitud/asistente-solicitud.component.ts` | `continuar()` (~1467), `sincronizarPaso1()` y `sincronizarPaso2()` (~1500 a 1570) llaman `mid.crear` y `mid.actualizar`. No hay llamada para ítems. |
| Versión en el asistente | mismo archivo | `versionId` (~206) y `aplicarRespuestaMid()` (~1660). La fila del listado guarda `mid: { versionId, solicitudId }` (~1871). |
| Cliente MID existente | `src/app/modules/cotizaciones/services/solicitud-cotizacion-mid.service.ts` | `crear` y `actualizar`. Usa `COTIZACIONES_MID_SERVICE` y exige `https` o `localhost`. |
| Modelo de ítem | `src/app/modules/cotizaciones/models/items.model.ts` | `ItemSolicitud` con `id` de texto, `tipo`, `nombre`, `descripcion`, `unidad`, `unidadId?` (U_COMERCIO), `cantidad`. `resumirItems` calcula el resumen de los ítems en el MF. |

## 5. Contrato del MID para ítems

Fuente: `cotizaciones_mid:openspec/changes/registro-items-solicitud/specs/items-solicitud-cotizacion/spec.md`, con la verificación en vivo de los grupos 6 a 11.

| Operación | Ruta | Cuerpo | Respuesta de éxito |
|---|---|---|---|
| Listar | `GET /v1/solicitud/{hist_mst_id}/detalle` | Ninguno | `200`, lista de ítems activos de la versión |
| Registrar | `POST /v1/solicitud/{hist_mst_id}/detalle` | `DetSolicitudCotizacionId`, `Nombre`, `Descripcion`, `TipoBienServicioId`, `UnidadMedidaId`, `Cantidad` | `201`, ítem creado |
| Editar | `PUT /v1/solicitud/{hist_mst_id}/detalle/{detalleId}` | `Nombre`, `Descripcion`, `TipoBienServicioId`, `UnidadMedidaId`, `Cantidad` (sin `DetSolicitudCotizacionId`) | `200`, ítem actualizado |
| Eliminar | `DELETE /v1/solicitud/{hist_mst_id}/detalle/{detalleId}` | Ninguno | `200` |
| Máximo de identificadores | `GET /v1/solicitud/{hist_mst_id}` | Ninguno | `200`, incluye `MaxDetSolicitudCotizacionId` (cambio de la sección 3) |

Reglas que el MF debe respetar:

- Las escrituras solo se aceptan en versiones en Borrador. Otra respuesta es `409`.
- `Nombre` y `Descripcion` son obligatorios y no pueden ser solo espacios.
- `Cantidad` es mayor que cero, con hasta 12 enteros y 2 decimales.
- `TipoBienServicioId` acepta solo 8213 (bien) o 8214 (servicio). No acepta 8215 (mixta).
- En `PUT` y `DELETE`, un `404` significa que el ítem no tiene relación activa con esa versión.
- El MID asigna `TipoRegistro`. El MF no lo envía.

## 6. Mapeo entre el MF y el MID

| Campo del MF (`ItemSolicitud`) | Campo del MID | Regla |
|---|---|---|
| `id` | `Id` (respuesta) | Id de `hist_det`. Solo existe después de guardar. |
| `tipo` `bien` | `TipoBienServicioId` 8213 | Id del parámetro `BIEN` de `TIP_NEC_COT`, resuelto por código en Parámetros. No se fija en código. |
| `tipo` `servicio` | `TipoBienServicioId` 8214 | Id del parámetro `SERVICIO` de `TIP_NEC_COT`. |
| `nombre` | `Nombre` | Texto, obligatorio. |
| `descripcion` | `Descripcion` | Texto plano, obligatorio. |
| `unidadId` | `UnidadMedidaId` | Id del catálogo `U_COMERCIO`, consumido directo de Parámetros por el formulario. |
| `cantidad` | `Cantidad` | Número mayor que cero. |
| `unidad` (texto) | Solo lectura | El MID no devuelve el nombre. Se resuelve con el catálogo `U_COMERCIO`. |
| `iconoNota`, `valorUnitarioTecho` | No existen en el MID | No se envían ni se muestran desde el MID. |
| `DetSolicitudCotizacionId` | `DetSolicitudCotizacionId` | `MaxDetSolicitudCotizacionId + 1`, sección 3. |

Decisión pendiente: la tabla de esta sección pide resolver los ids de tipo por código en Parámetros, pero el grupo 2.1 de `tasks.md` fija 8213 y 8214 en código. El MID ya los resuelve por código en `cotizaciones_mid:services/clasificacion.go`. El código del MF usa las constantes de `tasks.md` (`TIPO_BIEN_SERVICIO_MID`). Hay que decidir cuál enfoque se usa antes del commit.

Brecha conocida: el MID valida `UnidadMedidaId` solo por existencia y estado activo en Parámetros. No valida el tipo de parámetro. Se acepta porque el formulario solo ofrece ids del catálogo `U_COMERCIO`.

## 7. Cliente HTTP

- Servicio nuevo `SolicitudItemsMidService` en `services/`. Usa `COTIZACIONES_MID_SERVICE` y la misma validación de URL que `SolicitudCotizacionMidService`.
- Métodos: `listar(histMstId)`, `registrar(histMstId, item)`, `editar(histMstId, histDetId, item)`, `eliminar(histMstId, histDetId)` y `maximoDetalle(histMstId)`, que lee `MaxDetSolicitudCotizacionId` de `GET /v1/solicitud/{hist_mst_id}`.
- Desenvuelve el envelope `Success`, `Status`, `Message`, `Data`, `MetaData` igual que el cliente existente. Los errores pasan a un tipo de error del MF con el código HTTP y el mensaje del MID.
- El mapeo vive en un módulo puro (`models/items-mid.mapper.ts`), sin dependencias de Angular.

## 8. Lectura en la pestaña "Ítems"

- La pestaña muestra los ítems de la versión `hist_mst_id`. El id llega en `Solicitud.mid.versionId`, campo que el asistente agrega a la fila del listado al crear el borrador. Esa fila se copia al detalle sin cambios.
- Fuente: `GET /v1/solicitud/{hist_mst_id}/detalle`, a través de `SolicitudItemsMidService`.
- El resolver sigue resolviendo la solicitud desde `SolicitudesService`. Los ítems se piden aparte, sin cambiar el contrato de `obtenerPorId` de las demás pestañas.
- Sin `hist_mst_id`, la pestaña muestra su estado vacío y no llama al MID. Las solicitudes de demostración sin versión ya no muestran ítems simulados.
- Un error de carga (por ejemplo, 502) muestra un mensaje en la pestaña; no hay reintento automático.

## 9. Escritura en el paso 3

- Cada alta, edición o baja escribe en el MID de inmediato. No hay ítems locales.
- Si la versión no tiene `hist_mst_id` (borrador sin guardar por primera vez), la acción no llama al MID y muestra una ventana de error que indica guardar el borrador primero.
- Cada escritura exitosa actualiza la tabla con la respuesta del MID.
- El modo de registro masivo queda deshabilitado en esta entrega. Un borrador guardado en modo masivo se restaura en modo individual.
- Al entrar al paso 3 con versión, la lista se reemplaza por la que devuelve el MID. Así los identificadores de la tabla son los del MID y las ediciones y bajas pueden enviarse. El asistente pasa la versión al paso con la entrada `versionId`.

## 10. Errores

| Código del MID | Acción en el MF |
|---|---|
| `400` | Mostrar el mensaje del MID junto al campo o como aviso. No reintentar. |
| `404` en `PUT` o `DELETE` | Recargar la lista de la versión y mostrar que el ítem ya no existe. |
| `409` (no Borrador) | Bloquear las acciones de escritura y mostrar el estado de la versión. |
| `502` | Mostrar que la operación pudo no completarse. Recargar la lista antes de reintentar. |
| Sin respuesta de red | Tratar como resultado desconocido. Recargar la lista antes de reintentar. |

Riesgo aceptado el 10 de diciembre: si un `POST` reemplaza un ítem y la creación del nuevo falla, la versión queda sin ese ítem hasta un reintento.

Un error de escritura muestra un solo aviso. Si además falla la recarga de la lista, el aviso incluye que tampoco fue posible recargarla. Así el resultado desconocido no queda reemplazado por otro aviso.

Reintento tras `502` o error de red en un `POST`: el ítem pudo crearse. El MF recarga la lista de la versión antes de reintentar. Si la lista contiene un ítem con el `DetSolicitudCotizacionId` del intento, el MF no reenvía el `POST`. Si no lo contiene, el MF reenvía el `POST` con el mismo identificador. El MID inactiva la relación activa que tenga ese identificador en la versión y crea la nueva, así que la versión queda con una sola relación activa para ese identificador.

## 11. Estado y concurrencia

- El MID es la fuente de verdad. El MF no conserva ítems que el MID no confirmó.
- No hay control de concurrencia en ítems. Se asume un solo usuario por solicitud.

## 12. Configuración

- `COTIZACIONES_MID_SERVICE` ya apunta a `http://localhost:8084/v1` en `environment.ts`. Se reutiliza.
- No se agregan variables nuevas.

## 13. Pruebas

Las pruebas se escriben antes de cada implementación y se confirma que fallan por la causa esperada.

- Mapeo puro: conversiones de tipo, unidad, cantidad y descripción, con pruebas de límites.
- Cliente: `200`, `201`, `400`, `404`, `409`, `502`, error de red y envelope inválido, con `HttpTestingController`.
- Cálculo de `DetSolicitudCotizacionId`: `MaxDetSolicitudCotizacionId + 1`, con respuesta sin el campo tratada como error.
- Pestaña "Ítems": carga desde MID, estado vacío sin `hist_mst_id`, error de carga.
- Paso 3: alta, edición y baja con MID; ventana de error sin `hist_mst_id`; `409` y `502`; cargue masivo deshabilitado.

Las pruebas de integración con el MID se hacen en vivo (grupo de verificación del plan).

## 14. Verificación en vivo

- MID en 8084, CRUD en 8085, base en 5432, MF bajo `agora_root_mf` en 4200.
- Flujo completo: crear solicitud, completar pasos 1 y 2, agregar un bien y un servicio, editar, eliminar, revisar la pestaña "Ítems".
- Caso sin borrador guardado: ventana de error y sin escritura.
- Caso `409`: cambiar el estado de la versión y comprobar que el paso 3 queda bloqueado.
- Caso de dependencia caída: detener Parámetros y comprobar el `502` en la interfaz.
- Registrar resultados en `commentarios/verificacion/` con fecha, y restaurar los datos creados al terminar.
