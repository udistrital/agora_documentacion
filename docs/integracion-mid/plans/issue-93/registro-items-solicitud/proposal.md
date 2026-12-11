# Proposal

> **Alineación (11 de diciembre).** Este documento es el propuesto al inicio. El change de OpenSpec `cotizaciones_mid:openspec/changes/registro-items-solicitud/` es la fuente de verdad. Diferencias principales: la clasificación se resuelve por código en Parámetros y no por variables de entorno; `Nombre` y `Descripcion` son obligatorios; y los grupos 1 a 11 del change están implementados. Ver `design.md`, sección de alineación.

> **Referencia.** La fuente de verdad de #93 es el change de OpenSpec `registro-items-solicitud` en `cotizaciones_mid:openspec/changes/registro-items-solicitud/`. Este documento queda como referencia y puede contener decisiones ya superadas.

## Why

La issue [#93](https://github.com/udistrital/agora_documentacion/issues/93) pide que el MF registre, edite y elimine los ítems de una solicitud de cotización, y que la consulta posterior refleje esos cambios.

Los ítems se guardan en `hist_det_solicitud_cotizacion` y se ligan a una versión de `hist_mst_solicitud_cotizacion` por medio de `rel_hist_mst_det_solicitud_cotizacion`. Las decisiones generales sobre estados, control de versiones y modificaciones están en `docs/integracion-mid/README.md`, sección "Decisiones del 9 de diciembre", y su precisión del 10 de diciembre en `design.md`, D0.

La clasificación de la solicitud (bien, servicio o mixta) se escribe en `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id`. Esa escritura depende de los ítems, así que este cambio la incluye.

La base de trabajo es `cotizaciones_mid:feature/issue-93/items-solicitud`, HEAD `5d9ad1f`. Esa rama parte de `e621bcd` y contiene los commits de #92 (`eea768f`, `a54e84e`, `5d9ad1f`). La rama `feature/issue-92/primeros-endpoints-solicitud-cotizacion` apunta al mismo commit. La solicitud de #92 es prerrequisito de este cambio. Los documentos requeridos (#96) están fuera de este alcance: los toma otro responsable y se usan solo como referencia.

## Arquitectura

La arquitectura sigue la de la solicitud de #92. El comportamiento de este plan no cambia. Se reutiliza lo siguiente de la base:

- `SolicitudService`: resolución del estado Borrador (`resolverBorrador`), verificación del maestro activo (`verificarMaestroActivo`) y carga de una versión por su Id (`cargarVersionPorID`).
- `ResolvedorEstado` y `ParametroResolver`: consulta de Parámetros por código.
- `SolicitudError` y `errorSolicitud`: errores de dominio con código HTTP.
- `decodificarCuerpo`, `leerIDRuta` (`controllers/comun.go`) y `utils.WriteSuccess` / `utils.WriteError` (envelope OAS).
- Rutas por `NSInclude` con anotaciones `@router`, como `SolicitudController`.

Lo nuevo es el service y el controlador de ítems, la lectura de `RegistroManual` desde `conf/app.conf`, y las operaciones sobre `hist_det` y `rel`. La corrección de #92 sobre `RegistroActual` (ver `design.md`, "Cambio previo en #92") se hace antes, en el grupo 0b.

## Identificadores de las rutas

- **`/v1/solicitud/{id}/detalle`**: `{id}` es `hist_mst_solicitud_cotizacion.id`.
- **`/v1/solicitud/{id}/detalle/{detalleId}`**: `{detalleId}` es `hist_det_solicitud_cotizacion.id`.
- **`det_solicitud_cotizacion_id`** viaja en el cuerpo del POST. Lo asigna el MF como incremental local de cada solicitud.

**Cambio en #92 ya implementado.** Por decisión del 9 de diciembre, `GET` y `PUT /v1/solicitud/:id` usan `hist_mst_solicitud_cotizacion.id`. El `Id` de `POST /v1/solicitud` es el de la versión, y el de la raíz va en `SolicitudId` (O3 resuelto). Quedan dos correcciones sobre `RegistroActual`, descritas en `design.md`.

## What Changes

- **Consultar ítems.** `GET /v1/solicitud/{id}/detalle` lista los ítems activos ligados a la versión `{id}` por sus `rel` activos. Puede consultar cualquier versión activa, vigente o no, y no exige Borrador.
- **Registrar un ítem.** `POST /v1/solicitud/{id}/detalle` crea un `hist_det_solicitud_cotizacion` y su `rel` hacia la versión `{id}`. Si la versión ya tiene un ítem activo con el mismo `det_solicitud_cotizacion_id`, el POST marca inactivo solo el `rel` de esa versión. El `hist_det` anterior no se modifica.
- **Actualizar un ítem sin crear historial.** `PUT /v1/solicitud/{id}/detalle/{detalleId}` modifica en el lugar el `hist_det` con `Id = detalleId`. No crea registros.
- **Eliminar un ítem.** `DELETE /v1/solicitud/{id}/detalle/{detalleId}` marca inactivo el `rel` de la versión `{id}`. Marca inactivo el `hist_det` solo si ninguna otra versión activa lo usa.
- **Alcance de escritura.** Las escrituras aplican a cualquier versión en estado Borrador, incluida una modificación propuesta (`RegistroActual=false`). No aplican a una versión en otro estado. Responden 409 en ese caso.
- **Recalcular la clasificación.** Después de cada POST, PUT o DELETE, el MID actualiza `tipo_bien_servicio_id` de la versión `{id}`: 8213 si todos los ítems activos son bien, 8214 si todos son servicio, 8215 si hay mezcla, y NULL si no hay ítems activos.
- **Validar la entrada.** Solo se aceptan `TipoBienServicioId` 8213 u 8214. La unidad de medida debe existir en Parámetros. `Cantidad` debe ser mayor que cero y caber en `numeric(14,2)`.
- **Asignar `tipo_registro`.** El POST asigna el valor de `RegistroManual` de `conf/app.conf`. El valor es provisional.

Quedan fuera de este cambio la creación de la `hist_mst` de una modificación, la copia de sus `rel_hist_mst_det_solicitud_cotizacion`, los documentos requeridos (#96), el cargue masivo y las cotizaciones de proveedores.

**BREAKING**: ninguno para clientes existentes, porque los endpoints son nuevos. El MF debe integrar los endpoints nuevos en esta misma entrega.

## Capabilities

### New Capabilities

Ninguna. El cambio no crea capacidades nuevas en `openspec/specs`.

### Modified Capabilities

Ninguna. Este plan no mantiene specs, igual que `plans/issue-90/correcciones-crud-cotizaciones`. El contrato queda descrito en este proposal y en `design.md`.

Este plan no incluye `.openspec.yaml` en `agora_documentacion`, porque ese repositorio no tiene raíz de OpenSpec. La rama base de `cotizaciones_mid` sí incluye `openspec/config.yaml` y `openspec/changes/implementar-solicitud-cotizacion-borrador/` (ver `design.md`, O2).

## Impact

- **Código del MID:** `cotizaciones_mid:models/detalle_solicitud.go` (cuerpos de entrada y representación), `cotizaciones_mid:services/detalle_solicitud.go` (service de ítems), `cotizaciones_mid:controllers/detalle_solicitud.go` (controlador NSInclude), `cotizaciones_mid:routers/router.go` (registro del controlador), `cotizaciones_mid:main.go` (cableado con el mismo `SolicitudService` y `ParametroResolver`), y `cotizaciones_mid:conf/app.conf` (`RegistroManual` y `RegistroCargueMasivo`).
- **Cambios sobre #92 en la base:** corrección de la exigencia de `RegistroActual` en la carga de versiones y en `Actualizar` (ver `design.md`, "Cambio previo en #92"). Las pruebas de #92 que asumen `RegistroActual` se actualizan en el mismo cambio.
- **CRUD de cotizaciones:** sin cambios previstos. Se usan `hist_det_solicitud_cotizacion` (POST, PUT, DELETE), `rel_hist_mst_det_solicitud_cotizacion` (POST, PUT, DELETE) y `hist_mst_solicitud_cotizacion` (GET, PUT).
- **Base de datos:** ninguna migración.
- **Clientes:** el MF de Cotizaciones integra los endpoints nuevos y envía el `DetSolicitudCotizacionId` en el POST.
- **Fuera de alcance:** la creación de la `hist_mst` de una modificación, la generación de sus `rel_hist_mst_det_solicitud_cotizacion`, los documentos requeridos (#96), el cargue masivo y las cotizaciones de proveedores.
