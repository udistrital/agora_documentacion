# Design

## Context

Base: `cotizaciones_mid:feature/issue-92/primeros-endpoints-solicitud-cotizacion`, commit `e621bcd`. Es la rama de la solicitud de #92, que este cambio necesita como prerrequisito.

Piezas de la base que este cambio reutiliza:

- `services/solicitud.go`: `SolicitudService` con `resolverBorrador` (estado Borrador por `ResolvedorEstado`), `verificarMaestroActivo` (existencia y actividad de `mst_solicitud_cotizacion`), `errorSolicitud` y `SolicitudError`.
- `services/parametros_codigo.go`: `ParametroResolver`, con caché y resolución por tipo y código.
- `controllers/comun.go`: `decodificarCuerpo` (JSON estricto), `leerIDRuta`.
- `controllers/solicitud.go`: patrón de `SolicitudController` con `URLMapping`, anotaciones `@router` y `responderErrorSolicitud`.
- `utils/response.go` y `services/api_response.go`: envelope OAS y decodificación de listas.
- `main.go`: el `SolicitudService` se crea una vez, con `NewParametroResolver()`, y se inyecta en el controlador.

Lo que la base no tiene y este cambio agrega:

- Consulta de una versión por `hist_mst_solicitud_cotizacion.id`. La base solo busca la versión vigente por `mst_solicitud_cotizacion.id` (`cargarVersionVigente`).
- Operaciones sobre `hist_det_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion`.

Modelo de datos (`agora_documentacion:docs/integracion-mid/esquemas/agora_cotizaciones.dbml`):

- `hist_det_solicitud_cotizacion`: `det_solicitud_cotizacion_id`, `mst_solicitud_cotizacion_id`, `nombre`, `descripcion`, `tipo_bien_servicio_id` (NOT NULL), `unidad_medida_id` (NOT NULL), `cantidad numeric(14,2)`, `registro_actual` (NOT NULL), `tipo_registro` (text, NOT NULL) y auditoría.
- `rel_hist_mst_det_solicitud_cotizacion`: `maestro_id` (`hist_mst_solicitud_cotizacion.id`) y `detalle_id` (`hist_det_solicitud_cotizacion.id`).
- `hist_mst_solicitud_cotizacion`: `mst_solicitud_cotizacion_id`, `registro_actual`, `anterior_id`, `estado_id`, `tipo_bien_servicio_id` (nullable) y auditoría.

Notas del CRUD (`cotizaciones_crud`, rama observada `feature/issue-90/corregir-tipo-necesidad`):

- `DELETE` de `hist_det_solicitud_cotizacion` y de `rel_hist_mst_det_solicitud_cotizacion` es lógico: pone `Activo=false`.
- El `PUT` reemplaza el registro completo. El MID lee, fusiona y envía el objeto completo.

## Goals / Non-Goals

**Goals:**

- Las rutas de ítems identifican la versión con `hist_mst_solicitud_cotizacion.id` y el ítem con `hist_det_solicitud_cotizacion.id`.
- En Borrador, PUT actualiza en el lugar y no crea historial.
- Una versión tiene como máximo un ítem activo por `det_solicitud_cotizacion_id`.
- Ninguna operación modifica un registro de otra versión, salvo lo indicado en D3.
- `tipo_bien_servicio_id` de la versión coincide con sus ítems activos.
- La arquitectura de código es la de #92: mismo tipo de service, controlador NSInclude, errores y envelope.

**Non-Goals:**

- No se crea la `hist_mst` de una modificación ni sus `rel_hist_mst_det_solicitud_cotizacion`.
- No se cambian los documentos requeridos (#96).
- No se implementa el cargue masivo.
- No se cambia el CRUD de cotizaciones.

## Decisions

**D0. Resolución de la versión y del ítem.**

- `{id}` es `hist_mst_solicitud_cotizacion.id`. El service consulta esa versión, toma su `mst_solicitud_cotizacion_id` y verifica el maestro con `verificarMaestroActivo`.
  - No existe o está inactiva: 404.
  - La consulta (GET) acepta cualquier versión existente.
  - Las escrituras exigen que la versión sea la vigente (`RegistroActual` verdadero) y que esté en Borrador. Si no lo es: 409. Esta regla es un supuesto pendiente de confirmar (tarea 0.2).
- `{detalleId}` es `hist_det_solicitud_cotizacion.id`. Para operarlo debe existir un `rel` activo con `maestro_id = {id}` y `detalle_id = {detalleId}`. Si no, 404.

**D1. POST registra un ítem y quita la relación anterior.** El POST crea un `hist_det` con `registro_actual=true` y su `rel` hacia `{id}`. Si la versión `{id}` ya tiene un `rel` activo hacia un `hist_det` con el mismo `det_solicitud_cotizacion_id`, el POST marca inactivo solo ese `rel`. El `hist_det` anterior no se modifica.

**D2. PUT modifica en el lugar.** El PUT actualiza `nombre`, `descripcion`, `tipo_bien_servicio_id`, `unidad_medida_id` y `cantidad` del `hist_det` con `Id = detalleId`. No crea registros ni marca inactivos otros. Si el `hist_det` tiene un `rel` activo de otra versión, responde 409 y pide usar POST, porque cambiaría también la versión anterior.

**D3. DELETE quita el ítem de la versión.** El DELETE marca inactivo el `rel` de `{id}` hacia `{detalleId}`. Marca inactivo el `hist_det` solo si ningún otro `rel` activo de otra versión lo usa.

**D4. Todas las escrituras exigen Borrador de la versión vigente.** Responden 409 si la versión no cumple. La consulta no exige Borrador.

**D5. Un ítem activo por identificador en la versión.** Si la consulta encuentra dos `rel` activos de `{id}` con el mismo `det_solicitud_cotizacion_id`, responde 409.

**D6. Identificador de ítem por solicitud.** `det_solicitud_cotizacion_id` es un incremental local de cada solicitud. Lo asigna el MF como el máximo de los identificadores existentes de la solicitud más 1, incluidos los inactivos y los de todas sus versiones. Se repite entre solicitudes, así que el MID no valida unicidad global. Dentro de una versión, la unicidad se verifica con D5.

**D7. La clasificación se recalcula en cada escritura.** Después de POST, PUT o DELETE, el MID obtiene los ítems de la versión `{id}` como los `hist_det` activos unidos a `{id}` por un `rel` activo (`rel.maestro_id = {id}`, `rel.Activo = true`, `hist_det.Activo = true`). Con ese conjunto escribe `tipo_bien_servicio_id` con un PUT del objeto completo de `hist_mst`:

- Sin ítems activos: NULL.
- Todos 8213: 8213.
- Todos 8214: 8214.
- Mezcla de 8213 y 8214: 8215.

El `hist_mst` se lee justo antes del PUT.

**D8. Validación de entrada.** La entrada se decodifica con `decodificarCuerpo` (JSON estricto, como en #92).

- `Nombre`: obligatorio, sin espacios al inicio y al final, máximo 300 caracteres.
- `Descripcion`: obligatoria.
- `TipoBienServicioId`: 8213 u 8214.
- `UnidadMedidaId`: debe existir en Parámetros.
- `Cantidad`: mayor que cero, con hasta 12 dígitos enteros y 2 decimales.
- `DetSolicitudCotizacionId`: entero positivo, obligatorio en el POST.

**D9. `RegistroManual` desde configuración.** `conf/app.conf` define valores provisionales:

```
# PROVISIONAL: valores de tipo_registro hasta definir los definitivos.
RegistroManual = 1
RegistroCargueMasivo = 2
```

El POST asigna el valor de `RegistroManual` como `tipo_registro`. Si la clave no existe, responde 500 y no escribe. El PUT no cambia `tipo_registro`.

**D10. Errores.** Se usa `SolicitudError` y `errorSolicitud` de #92. Los mensajes son públicos y neutros. Un fallo del CRUD responde 502 y no se reintenta.

**D11. Sin compensación automática.** Si una escritura falla a mitad de la secuencia, el MID responde 502 y no revierte los pasos anteriores. El MF reintenta la operación completa.

## Cambio previo en #92

Confirmado el 9 de diciembre: `{id}` en `/v1/solicitud/{id}` es `hist_mst_solicitud_cotizacion.id` en todo el MID. La base de #92 usa `mst_solicitud_cotizacion.id` en `GET` y `PUT`. Ese cambio se hace en #92 antes de implementar #93, y tiene sus pruebas propias.

Alcance:

- `GET /v1/solicitud/:id` y `PUT /v1/solicitud/:id` reciben `hist_mst_solicitud_cotizacion.id`. El service consulta esa versión, toma su `mst_solicitud_cotizacion_id` y verifica el maestro con `verificarMaestroActivo`.
- Hoy `Obtener` y `Actualizar` reciben `mst_solicitud_cotizacion.id` y buscan la versión vigente con `cargarVersionVigente`. Esa búsqueda se reemplaza por la consulta por id de versión, que también se usa en #93 (D0).
- `PUT` exige que la versión sea la vigente y esté en Borrador. Si no lo es, responde 409, con la misma regla de D0.
- El `Id` que devuelve `POST /v1/solicitud` (`Crear`) pasa a ser el de la versión (O3).

## Arquitectura de código

- `models/detalle_solicitud.go`: `DetalleSolicitudCreacion` (POST), `DetalleSolicitudActualizacion` (PUT) y `DetalleSolicitudData` (representación), con `json` según la convención de #92.
- `services/detalle_solicitud.go`: `DetalleSolicitudService`. Recibe el `*SolicitudService` de #92 para llamar a `resolverBorrador` y a `verificarMaestroActivo`, y recibe el `ResolvedorEstado` para validar unidades. Contiene `resolverVersionPorID`, `buscarRelActivo`, `recalcularClasificacion` y las operaciones `Listar`, `Crear`, `Actualizar` y `Eliminar`.
- `controllers/detalle_solicitud.go`: `DetalleSolicitudController` con `URLMapping`, registrado por `NSInclude` en `routers/router.go`, como `SolicitudController`. Usa `ConfigurarDetalleSolicitudService` desde `main.go`.
- `main.go`: crea el `SolicitudService` una sola vez y pasa esa misma instancia al `DetalleSolicitudService`.

## Algoritmos de escritura

Todas las escrituras empiezan con validación de IDs y cuerpo (400), la resolución de la versión (D0), la verificación de escritura (D4) y la validación de `UnidadMedidaId` en Parámetros.

**POST** (`{id}`, cuerpo con `DetSolicitudCotizacionId`):

1. Buscar en `{id}` un `rel` activo cuyo `hist_det` tenga ese `det_solicitud_cotizacion_id`. Si existe, marcarlo inactivo (D1).
2. Crear el `hist_det` con `mst_solicitud_cotizacion_id`, `registro_actual=true`, `tipo_registro` de `RegistroManual` y los campos validados.
3. Crear el `rel` con `maestro_id = {id}` y `detalle_id` igual al `Id` del `hist_det` del paso 2.
4. Recalcular `tipo_bien_servicio_id` (D7).
5. Responder con el ítem creado.

**PUT** (`{id}`, `{detalleId}`, cuerpo):

1. Verificar el `rel` activo de `{id}` hacia `{detalleId}`. Si no existe, responder 404.
2. Si el `hist_det` tiene otro `rel` activo de otra versión, responder 409 (D2).
3. Leer el `hist_det`, actualizar sus campos editables y enviarlo completo con PUT.
4. Recalcular `tipo_bien_servicio_id` (D7).
5. Responder con el ítem actualizado.

**DELETE** (`{id}`, `{detalleId}`):

1. Verificar el `rel` activo de `{id}` hacia `{detalleId}`. Si no existe, responder 404.
2. Marcar inactivo el `rel`. Marcar inactivo el `hist_det` solo si ningún otro `rel` activo lo usa (D3).
3. Recalcular `tipo_bien_servicio_id` (D7).
4. Responder con el ítem eliminado.

**GET** (`{id}`): leer los `rel` activos de `{id}` y sus `hist_det` activos. Si dos `rel` activos tienen el mismo `det_solicitud_cotizacion_id`, responder 409 (D5).

## Risks / Trade-offs

- **[Cambio en #92 con dependientes]** Cambiar `GET` y `PUT /v1/solicitud/:id` a `hist_mst` afecta a los clientes de #92. → Mitigación: el cambio está en el grupo 0 de `tasks.md`, antes de #93, y el MF se integra en la misma entrega.
- **[Falla dentro del POST]** Si marcar inactivo el `rel` anterior funciona y crear el nuevo falla, el ítem queda sin relación activa en la versión. → Mitigación: el MF reintenta el POST con el mismo `DetSolicitudCotizacionId`.
- **[`hist_det` sin `rel`]** Queda un registro sin relación si falla el paso 3, o si D1 deja un `hist_det` anterior sin relación activa. → Mitigación: la consulta solo muestra ítems con `rel` activo.
- **[Falla en el recálculo]** La clasificación queda desactualizada si el PUT de `hist_mst` falla. → Mitigación: 502 y reintento de la operación completa.
- **[Escrituras sobre versiones no vigentes]** D0 bloquea esas escrituras. → Mitigación: 409, y la confirmación de la tarea 0.2.
- **[PUT que borra campos]** → Mitigación: el PUT lee el `hist_det` antes de escribir y envía el objeto completo.

## Migration Plan

- Sin migración de base de datos.
- Desplegar `cotizaciones_mid` con los endpoints nuevos. El MF se integra en la misma entrega.
- Rollback: revertir el commit de despliegue. Los registros creados quedan en la base como cualquier escritura del MID, y se tratan con la regla de datos del `ENTRYPOINT.md`.

Los cambios de Git (rama, commit, push, PR) no los hace este plan. Se proponen al usuario con su comando exacto y requieren dos confirmaciones separadas (`git-safety.md`).

## Open Questions

- **O2.** ¿Los artefactos de OpenSpec van también en `cotizaciones_mid`? La rama base incluye `openspec/config.yaml` y `openspec/changes/`. Este plan vive en `agora_documentacion`. Confirmar si hay que duplicar un change de OpenSpec en `cotizaciones_mid`.
- **O3.** ¿Qué devuelve `POST /v1/solicitud` como `Id`? Con el cambio previo, las rutas de versión usan el id de `hist_mst`. Propuesta: el `Id` de la respuesta es el de la versión creada, y el de la solicitud (`mst_solicitud_cotizacion.id`) va en un campo aparte, por ejemplo `SolicitudId`. Confirmar antes del cambio previo.
- **D0 (escrituras).** Confirmar que las escrituras solo aplican a la versión vigente en Borrador.

### Resueltas

- **O1.** Confirmado el 9 de diciembre: `/v1/solicitud/{id}` usa `hist_mst_solicitud_cotizacion.id` en #92 y en #93. Ver "Cambio previo en #92".
