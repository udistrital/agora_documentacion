# Design

## Alineación con el change (11 de diciembre)

Este documento describe el diseño inicial de #93. La fuente de verdad es el change de OpenSpec `registro-items-solicitud` en `cotizaciones_mid:openspec/changes/archive/2026-12-11-registro-items-solicitud/`, que refleja la implementación. Lo que cambió:

**Decisiones superadas** (se conservan abajo solo como historia):

- **D0, `cargarVersionPorID`.** No se usa. La resolución de la versión es `resolverVersion` más `verificarMaestroActivo`, en `services/detalle_solicitud.go`. Ese camino no exige `RegistroActual`. Ver la decisión 9 del change.
- **D8, `decodificarCuerpo`.** Se usa `decodificarItem`, un decodificador estricto con el mismo efecto: JSON válido, un solo objeto y campos desconocidos rechazados.
- **D12, valores de la clasificación en configuración.** Superada. `BIEN`, `SERVICIO` y `BIENES_SERVICIOS` se resuelven por código en Parámetros, dentro de `TIP_NEC_COT` (decisión 1 del change). No existen las variables `COTIZACIONES_TIPO_BIEN_SERVICIO_*`.
- **TBS-1 (Open Questions).** Superada por D12.

**Decisiones nuevas**, que no estaban en este documento:

- `Nombre` y `Descripcion` son obligatorios. El CRUD los declara como columnas `NOT NULL` que no aceptan vacíos.
- `mst_solicitud_cotizacion_id` (`MstSolicitudCotizacionId`) es `NOT NULL` y llave foránea. El POST lo envía como objeto `{"Id": n}`, la forma que usa el CRUD.
- `tipo_registro` se envía como texto (`"1"`), porque el CRUD declara la columna como `text`.
- El PUT del ítem rechaza `DetSolicitudCotizacionId`: el ítem se identifica por la ruta.
- `UnidadMedidaId` debe existir y estar activa en Parámetros.
- El POST inactiva la relación anterior antes de crear el ítem nuevo (decisión 8 del change).

**Riesgo conocido aceptado:** si el POST falla después de inactivar la relación anterior, la versión queda sin ese ítem hasta un reintento. Ver `Risks / Trade-offs` del change.

**Estado (11 de diciembre):** change completo, con 36 de 36 tareas, pruebas en verde y verificación en vivo. El máximo de identificadores (grupo 13) y la corrección de #92 (grupo 14) se verificaron ese día. `tipo_registro` quedó como valor libre (grupo 15). El change está archivado.

---

## Diseño inicial (historia)

> **Referencia.** La fuente de verdad de #93 es el change de OpenSpec `registro-items-solicitud` en `cotizaciones_mid:openspec/changes/archive/2026-12-11-registro-items-solicitud/`. Este documento queda como referencia y puede contener decisiones ya superadas.

## Context

Base: `cotizaciones_mid:feature/issue-93/items-solicitud`, HEAD `5d9ad1f`. La rama parte de `e621bcd` y contiene los commits de #92 `eea768f`, `a54e84e` y `5d9ad1f`. La rama `feature/issue-92/primeros-endpoints-solicitud-cotizacion` apunta al mismo commit.

Piezas de la base que este cambio reutiliza:

- `services/solicitud.go`: `SolicitudService` con `resolverBorrador` (estado Borrador por `ResolvedorEstado`), `verificarMaestroActivo` (existencia y actividad de `mst_solicitud_cotizacion`), `cargarVersionPorID` (carga una versión por `hist_mst_solicitud_cotizacion.id`), `errorSolicitud` y `SolicitudError`.
- `services/parametros_codigo.go`: `ParametroResolver`, con caché y resolución por tipo y código.
- `controllers/comun.go`: `decodificarCuerpo` (JSON estricto), `leerIDRuta`.
- `controllers/solicitud.go`: patrón de `SolicitudController` con `URLMapping`, anotaciones `@router` y `responderErrorSolicitud`.
- `utils/response.go` y `services/api_response.go`: envelope OAS y decodificación de listas.
- `main.go`: el `SolicitudService` se crea una vez, con `NewParametroResolver()`, y se inyecta en el controlador.

Lo que la base no tiene y este cambio agrega:

- Operaciones sobre `hist_det_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion`.
- Lectura de `RegistroManual` desde `conf/app.conf`.

Modelo de datos (`agora_documentacion:docs/integracion-mid/esquemas/agora_cotizaciones.dbml`):

- `hist_det_solicitud_cotizacion`: `det_solicitud_cotizacion_id`, `mst_solicitud_cotizacion_id`, `nombre`, `descripcion`, `tipo_bien_servicio_id` (NOT NULL), `unidad_medida_id` (NOT NULL), `cantidad numeric(14,2)`, `registro_actual` (NOT NULL), `tipo_registro` (text, NOT NULL) y auditoría.
- `rel_hist_mst_det_solicitud_cotizacion`: `maestro_id` (`hist_mst_solicitud_cotizacion.id`) y `detalle_id` (`hist_det_solicitud_cotizacion.id`).
- `hist_mst_solicitud_cotizacion`: `mst_solicitud_cotizacion_id`, `registro_actual`, `anterior_id`, `estado_id`, `tipo_bien_servicio_id` (nullable) y auditoría.

Notas del CRUD (`cotizaciones_crud`, rama `feature/issue-90/corregir-tipo-necesidad`, HEAD `638b30b`):

- Las rutas de `hist_det_solicitud_cotizacion`, `rel_hist_mst_det_solicitud_cotizacion` e `hist_mst_solicitud_cotizacion` existen en `routers/router.go`, con Post, GetOne, GetAll, Put y Delete en sus controladores (verificado el 10 de diciembre).
- En la verificación anterior, `DELETE` de `hist_det_solicitud_cotizacion` y de `rel_hist_mst_det_solicitud_cotizacion` se describió como lógico (`Activo=false`). Ese comportamiento no se revisó de nuevo en el código y queda por confirmar en la tarea 0.5.
- El `PUT` reemplaza el registro completo. El MID lee, fusiona y envía el objeto completo.

## Goals / Non-Goals

**Goals:**

- Las rutas de ítems identifican la versión con `hist_mst_solicitud_cotizacion.id` y el ítem con `hist_det_solicitud_cotizacion.id`.
- Las escrituras aplican a cualquier versión en Borrador, sea o no la vigente. En Borrador, PUT actualiza en el lugar y no crea historial.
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

**D0. Resolución de la versión y del ítem. (Superada: ver la alineación arriba.)**

- `{id}` es `hist_mst_solicitud_cotizacion.id`. El service lo carga con `cargarVersionPorID`, que verifica que la versión exista y esté activa, y que su maestro `mst_solicitud_cotizacion` esté activo.
  - No existe, está inactiva o su maestro no está activo: 404.
  - La consulta (GET) acepta cualquier versión activa, vigente o no. `RegistroActual` no es una condición.
- Las escrituras exigen que la versión esté en estado Borrador, sin importar `RegistroActual`. Todo lo que esté en Borrador se escribe, incluida una modificación propuesta (`RegistroActual=false`), y esa modificación no se trata como registro actual. Una escritura de ítem sobre un `hist_mst` que no esté en Borrador devuelve 409 con error.
- `{detalleId}` es `hist_det_solicitud_cotizacion.id`. Para operarlo debe existir un `rel` activo con `maestro_id = {id}` y `detalle_id = {detalleId}`. Si no, 404.

**D1. POST registra un ítem y quita la relación anterior.** El POST crea un `hist_det` con `registro_actual=true` y su `rel` hacia `{id}`. Si la versión `{id}` ya tiene un `rel` activo hacia un `hist_det` con el mismo `det_solicitud_cotizacion_id`, el POST marca inactivo solo ese `rel`. El `hist_det` anterior no se modifica.

**D2. PUT modifica en el lugar.** El PUT actualiza `nombre`, `descripcion`, `tipo_bien_servicio_id`, `unidad_medida_id` y `cantidad` del `hist_det` con `Id = detalleId`. No crea registros ni marca inactivos otros. Si el `hist_det` tiene un `rel` activo de otra versión, responde 409 y pide usar POST, porque cambiaría también la versión anterior.

**D3. DELETE quita el ítem de la versión.** El DELETE marca inactivo el `rel` de `{id}` hacia `{detalleId}`. Marca inactivo el `hist_det` solo si ningún otro `rel` activo de otra versión lo usa.

**D4. Todas las escrituras exigen Borrador de la versión `{id}`.** Responden 409 si la versión no está en Borrador. No se exige que la versión sea la vigente. La consulta no exige Borrador.

**D5. Un ítem activo por identificador en la versión.** Si la consulta encuentra dos `rel` activos de `{id}` con el mismo `det_solicitud_cotizacion_id`, responde 409.

**D6. Identificador de ítem por solicitud.** `det_solicitud_cotizacion_id` es un incremental local de cada solicitud. Lo asigna el MF como el máximo de los identificadores existentes de la solicitud más 1, incluidos los inactivos y los de todas sus versiones. Se repite entre solicitudes, así que el MID no valida unicidad global. Dentro de una versión, la unicidad se verifica con D5.

**D7. La clasificación se recalcula en cada escritura.** Después de POST, PUT o DELETE, el MID obtiene los ítems de la versión `{id}` como los `hist_det` activos unidos a `{id}` por un `rel` activo (`rel.maestro_id = {id}`, `rel.Activo = true`, `hist_det.Activo = true`). Con ese conjunto escribe `tipo_bien_servicio_id` con un PUT del objeto completo de `hist_mst`:

- Sin ítems activos: NULL.
- Todos bien (`TipoBienServicioBien`, 8213 por defecto): ese valor.
- Todos servicio (`TipoBienServicioServicio`, 8214 por defecto): ese valor.
- Mezcla de bien y servicio (`TipoBienServicioMixta`, 8215 por defecto): ese valor.

Los valores vienen de la configuración de D12. La escritura sigue el control de concurrencia de D13.

El `hist_mst` se lee justo antes del PUT.

**D8. Validación de entrada. (Superada en el decodificador: ver la alineación arriba.)** La entrada se decodifica con `decodificarCuerpo` (JSON estricto, como en #92).

- `Nombre`: obligatorio, sin espacios al inicio y al final, máximo 300 caracteres.
- `Descripcion`: obligatoria.
- `TipoBienServicioId`: bien o servicio, con los valores de D12.
- `UnidadMedidaId`: debe existir en Parámetros.
- `Cantidad`: mayor que cero, con hasta 12 dígitos enteros y 2 decimales.
- `DetSolicitudCotizacionId`: entero positivo, obligatorio en el POST.

**D9. `RegistroManual` desde configuración. (Superada el 11 de diciembre.)** `tipo_registro` es un valor libre del CRUD: `REGISTRO_MANUAL` para el registro manual y `CARGUE_MASIVO` para el cargue masivo, como constantes del código. Ya no se leen de configuración ni de Parámetros. El texto original queda como historial.

```
# PROVISIONAL: valores de tipo_registro hasta definir los definitivos.
COTIZACIONES_REGISTRO_MANUAL=1
COTIZACIONES_REGISTRO_CARGUE_MASIVO=2
```

```
RegistroManual = ${COTIZACIONES_REGISTRO_MANUAL}
RegistroCargueMasivo = ${COTIZACIONES_REGISTRO_CARGUE_MASIVO}
```

Si la variable está vacía, el código usa 1 para `RegistroManual` y 2 para `RegistroCargueMasivo`. El POST asigna el valor de `RegistroManual` como `tipo_registro`. Si la clave tiene un valor no positivo, el arranque falla con un error de configuración. El PUT no cambia `tipo_registro`.

**D10. Errores.** Se usa `SolicitudError` y `errorSolicitud` de #92. Los mensajes son públicos y neutros. Un fallo del CRUD responde 502 y no se reintenta.

**D11. Sin compensación automática.** Si una escritura falla a mitad de la secuencia, el MID responde 502 y no revierte los pasos anteriores. El MF reintenta la operación completa.

**D12. Valores de la clasificación desde configuración (TBS-1). (Superada: ver la alineación arriba.)** Los valores 8213 (bien), 8214 (servicio) y 8215 (mixta) no se fijan en el código. Se definen en `.env.example` y se cargan en `conf/app.conf` a través de variables de entorno:

```
COTIZACIONES_TIPO_BIEN_SERVICIO_BIEN=8213
COTIZACIONES_TIPO_BIEN_SERVICIO_SERVICIO=8214
COTIZACIONES_TIPO_BIEN_SERVICIO_MIXTA=8215
```

```
TipoBienServicioBien = ${COTIZACIONES_TIPO_BIEN_SERVICIO_BIEN}
TipoBienServicioServicio = ${COTIZACIONES_TIPO_BIEN_SERVICIO_SERVICIO}
TipoBienServicioMixta = ${COTIZACIONES_TIPO_BIEN_SERVICIO_MIXTA}
```

`app.conf` no admite valores por defecto con `${VAR}`: si la variable no existe, la clave queda vacía. Por eso el código aplica los mismos valores 8213, 8214 y 8215 cuando la clave está vacía, igual que `textoEnvODefecto` en `main.go`. D7 y D8 leen estos valores en lugar de los números literales. Si la clave tiene un valor no positivo, el arranque falla con un error de configuración.

**D13. Control de concurrencia por `FechaModificacion` (TBS-2).** El CRUD asigna `FechaModificacion` en el servidor en cada PUT de `hist_mst` (`cotizaciones_crud:controllers/hist_mst_solicitud_cotizacion.go`, líneas 228 y 269). Antes de escribir `hist_mst`, el MID hace lo siguiente:

1. Lee la versión y guarda su `FechaModificacion`.
2. Justo antes del PUT, vuelve a leer la versión y compara la `FechaModificacion`.
3. Si no coincide, repite la lectura y el cálculo una vez. Si vuelve a no coincidir, responde 409 y no escribe.

Este control se aplica en `Actualizar` de #92 y en el recálculo de #93 (D7). Límite: el CRUD no evalúa la condición en la base, así que queda una ventana pequeña entre la comparación y el PUT. Si esa ventana preocupa, la condición debe ir en el CRUD, y eso queda fuera de este plan.

**D14. Versión nueva de una modificación (TBS-3).** La `hist_mst` de una modificación se crea con `tipo_bien_servicio_id` NULL. Su clasificación se calcula cuando #93 escribe el primer ítem de esa versión (D7). Si la creación de la modificación copia `rel_hist_mst_det_solicitud_cotizacion`, esa operación debe recalcular la clasificación al terminar. Ese paso queda fuera de #93 y se define con la creación de la modificación.

## Cambio previo en #92

Estado: el cambio de identificadores está implementado en `eea768f` y sigue en HEAD `5d9ad1f`. Verificado en `services/solicitud.go` y `models/solicitud.go`:

- `GET /v1/solicitud/{id}` y `PUT /v1/solicitud/{id}` reciben `hist_mst_solicitud_cotizacion.id`.
- `POST /v1/solicitud` devuelve `Data.Id` como id de la versión, `Data.SolicitudId` como id de la raíz y `Data.VersionId` como alias de `Id`. Esto resuelve O3.

Corrección pendiente, decidida el 10 de diciembre. El código de #92 todavía exige `RegistroActual`, y eso contradice D0:

1. `cargarVersionPorID` responde 409 cuando `!hist.RegistroActual`. Debe dejar de exigirlo. Solo responde 404 si la versión no existe o no está activa, o si su maestro no está activo. La consulta acepta cualquier versión activa.
2. `Actualizar` fuerza `RegistroActual = true` en el cuerpo que envía al CRUD. Debe conservar el valor almacenado. Una modificación en Borrador tiene `RegistroActual=false` y no debe volverse vigente con un PUT.
3. La validación de estado Borrador de `Actualizar` no cambia. Responde 409 si la versión no está en Borrador.
4. `msgVersionNoVigente` deja de usarse y se elimina si no queda referencia.
5. Las pruebas de #92 que fijan `RegistroActual` (`services/solicitud_test.go`, en los casos de PUT y de versión no vigente) se actualizan y se anota cada una.
6. `Actualizar` aplica el control de D13: compara `FechaModificacion` antes del PUT, relee y reintenta una vez, y responde 409 si vuelve a cambiar.

Sin cambios en el CRUD ni en la base de datos.

## Arquitectura de código

- `models/detalle_solicitud.go`: `DetalleSolicitudCreacion` (POST), `DetalleSolicitudActualizacion` (PUT) y `DetalleSolicitudData` (representación), con `json` según la convención de #92.
- `services/detalle_solicitud.go`: `DetalleSolicitudService`. Recibe el `*SolicitudService` de #92 para llamar a `resolverBorrador`, `cargarVersionPorID` y `verificarMaestroActivo`, y recibe el `ResolvedorEstado` para validar unidades. Contiene `buscarRelActivo`, `recalcularClasificacion` y las operaciones `Listar`, `Crear`, `Actualizar` y `Eliminar`.
- `controllers/detalle_solicitud.go`: `DetalleSolicitudController` con `URLMapping`, registrado por `NSInclude` en `routers/router.go`, como `SolicitudController`. Usa `ConfigurarDetalleSolicitudService` desde `main.go`.
- `main.go`: crea el `SolicitudService` una sola vez y pasa esa misma instancia al `DetalleSolicitudService`.

## Algoritmos de escritura

Todas las escrituras empiezan con validación de IDs y cuerpo (400), la resolución de la versión (D0), la verificación de Borrador (D4) y la validación de `UnidadMedidaId` en Parámetros.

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

- **[Cambio en #92 con dependientes]** La corrección de `RegistroActual` cambia el comportamiento de `GET` y `PUT` de #92. → Mitigación: está en el grupo 0b de `tasks.md`, antes de #93, con sus pruebas, y el MF se integra en la misma entrega.
- **[Escritura sobre una modificación en Borrador]** D0 permite escribir una versión que no es la vigente. → Mitigación: los ítems se leen y escriben solo por la versión `{id}`, D2 impide cambiar un `hist_det` que otra versión usa, y el estado Borrador es la única condición.
- **[Falla dentro del POST]** Si marcar inactivo el `rel` anterior funciona y crear el nuevo falla, el ítem queda sin relación activa en la versión. → Mitigación: el MF reintenta el POST con el mismo `DetSolicitudCotizacionId`.
- **[`hist_det` sin `rel`]** Queda un registro sin relación si falla el paso 3, o si D1 deja un `hist_det` anterior sin relación activa. → Mitigación: la consulta solo muestra ítems con `rel` activo.
- **[Falla en el recálculo]** La clasificación queda desactualizada si el PUT de `hist_mst` falla. → Mitigación: 502 y reintento de la operación completa.
- **[PUT que borra campos]** → Mitigación: el PUT lee el `hist_det` antes de escribir y envía el objeto completo.

## Migration Plan

- Sin migración de base de datos.
- Desplegar `cotizaciones_mid` con los endpoints nuevos. El MF se integra en la misma entrega.
- Rollback: revertir el commit de despliegue. Los registros creados quedan en la base como cualquier escritura del MID, y se tratan con la regla de datos del `ENTRYPOINT.md`.

Los cambios de Git (rama, commit, push, PR) no los hace este plan. Se proponen al usuario con su comando exacto y requieren dos confirmaciones separadas (`git-safety.md`).

## Control de `tipo_bien_servicio_id`: cobertura de #92

Lo que #92 cubre (verificado en `eea768f` y `5d9ad1f`):

- `POST /v1/solicitud` no envía `TipoBienServicioId`, así que la versión nueva queda con NULL.
- `PUT /v1/solicitud/{id}` rechaza `TipoBienServicioId` en el cuerpo. `decodificarCuerpo` usa `DisallowUnknownFields`, y la prueba `TestActualizarSolicitudRechazaClasificacionBienServicio` lo verifica.
- `PUT` copia al objeto que envía al CRUD el valor almacenado de `TipoBienServicioId`. No lo calcula ni lo escribe.

Lo que #92 no cubre:

- El cálculo de la clasificación. Es responsabilidad de #93 (D7).
- Los valores 8213, 8214 y 8215 están fijados en el código (D7 y D8). El modelo extendido los liga a `parametros.parametro.id` (`agora_modelo_extendido.dbml`, referencia de `hist_det_solicitud_cotizacion.tipo_bien_servicio_id`). #96 indica que los Ids de Parámetros cambian entre ambientes. Ver TBS-1.
- La escritura de #92 y la de #93 leen el `hist_mst` y escriben el objeto completo. El CRUD no tiene control de concurrencia en `hist_mst` (no hay ETag ni campo de versión en la revisión). Dos escrituras intercaladas pueden perder un cambio. Ver TBS-2.
- Una modificación nueva (`hist_mst` con `RegistroActual=false`) queda fuera de #93. Su `tipo_bien_servicio_id` no tiene regla definida. Ver TBS-3.

## Open Questions

- **O2.** ¿Los artefactos de OpenSpec van también en `cotizaciones_mid`? La rama base ya incluye `openspec/config.yaml`, `openspec/changes/implementar-solicitud-cotizacion-borrador/` y `openspec/specs/solicitud-cotizacion/spec.md`. Este plan vive en `agora_documentacion`. Confirmar si hay que crear un change de OpenSpec para #93 en `cotizaciones_mid`.
- **Modificaciones abiertas en paralelo.** Se mencionaron en la planeación del 9 de diciembre y no está decidido si puede haber dos modificaciones en Borrador a la vez. No afecta a este cambio, porque las escrituras se hacen por `{id}`.
- **Puerto del CRUD local.** `.env.example` del HEAD define `COTIZACIONES_CRUD_SERVICE=http://localhost:8082/v1`. El usuario indicó 8085 como valor esperado. Confirmar cuál aplica (tarea 0.6).

### Resueltas

- **Configuración de `RegistroManual` (D9).** Confirmado el 10 de diciembre: pasa a variables de `.env.example` cargadas por `app.conf`, igual que D12.
- **O1.** Confirmado el 9 de diciembre: `/v1/solicitud/{id}` usa `hist_mst_solicitud_cotizacion.id` en #92 y en #93. Implementado en `eea768f`.
- **O3.** Confirmado el 10 de diciembre en el comentario de #92: el `Id` de `POST /v1/solicitud` es el de la versión y la raíz va en `SolicitudId`. Implementado en `eea768f`.
- **D0 (escrituras).** Confirmado el 10 de diciembre: todo lo que está en Borrador se escribe, incluidas las modificaciones propuestas. Una escritura de ítem sobre un `hist_mst` que no está en Borrador devuelve 409. No depende de `RegistroActual`.
- **TBS-1.** Confirmado el 10 de diciembre: valores en `.env.example`, cargados por `app.conf`, con los valores por defecto 8213, 8214 y 8215 (D12).
- **TBS-2.** Confirmado el 10 de diciembre: control por `FechaModificacion` (D13).
- **TBS-3.** Confirmado el 10 de diciembre: la `hist_mst` de una modificación nace con `tipo_bien_servicio_id` NULL (D14).

