# Verificación 21-12-2026-01: apertura de modificación (issue 107, grupo 2)

Cambio: `cotizaciones_mid:openspec/changes/crear-modificacion-solicitud/`, tarea 2.7.
Entorno: MID en 8084 con recarga en caliente, CRUD en 8085, Parámetros remoto (requiere VPN).
Solicitud de prueba: maestro 1588, versión vigente 388 (estado 8202, distinto de Borrador 8194), con cuatro ítems activos (127 a 130, detalles 1 a 4) de clasificación mixta (8215).

## Resultados

| Caso | Petición | Respuesta | Estado en CRUD |
|---|---|---|---|
| Id no numérico | `POST /v1/solicitud/modificar/abc` | 400 | Sin cambios |
| Usuario ausente | `POST .../1588` con `{}` | 400 | Sin cambios |
| Maestro inexistente | `POST .../999999` | 404 | Sin cambios |
| Vigente en Borrador | `POST .../1585` (versión 385 en `BORRADOR_COT`) | 409 | Sin cambios |
| Apertura | `POST .../1588` | 201, `Id` 389 (primera prueba) | Versión 389: `RegistroActual` false, `EstadoId` 8194, `AnteriorId` 388, `TipoBienServicioId` 8215. Historial `BORRADOR_COT`. Cuatro relaciones (75 a 78) hacia los ítems 127 a 130 |
| Segunda apertura con una abierta | `POST .../1588` | 409 | Sin cambios |
| Apertura tras corregir la respuesta | `POST .../1588` | 201, `Id` 390 | Versión 390 con los mismos datos. Relaciones 79 a 82. Historial 60 |
| Repetir con 390 abierta | `POST .../1588` | 409 | Sin cambios |
| Lectura por el MID | `GET /v1/solicitud/390` | 200, `Estado` BORRADOR_COT, cuatro ítems | Sin cambios |

Ítems 127 a 130 y relaciones 70 a 73 de la versión 388: sin cambios antes y después de cada apertura (mismo `FechaModificacion`).

## Defectos encontrados y corregidos

1. `Solicitud.AnteriorId` llegaba como objeto expandido del CRUD. Ahora se responde `{Id: 388}`, como `MstSolicitudCotizacionId`.
2. `Solicitud.TipoBienServicioId` llegaba `null`, porque la respuesta era el eco del `POST` anterior al recálculo. Ahora la respuesta lee la versión guardada, con la clasificación escrita (8215).

Cada defecto tiene una prueba en `services/` que falló antes de la corrección y pasa después.

## Restauración

Versión 389 (y su historial 59 y relaciones 75 a 78) restaurada entre las dos aperturas. Versión 390 (historial 60, relaciones 79 a 82) restaurada al final. Todas las restauraciones fueron borrados lógicos (`DELETE` del CRUD, respuesta 200). Después de restaurar, la solicitud 1588 tiene sólo la versión 388 vigente y ninguna modificación activa.

Registro observado sin tocar: el ítem `hist_det_solicitud_cotizacion` 131 (detalle 5, `REGISTRO_MANUAL`, inactivo) pertenece a la solicitud 1588 y ya estaba así antes de esta prueba.

## Pruebas automatizadas

`go test ./services/ -count=1` y `go test ./... -count=1` en verde tras las correcciones.

## Verificación en vivo: edición y eliminación en una modificación (grupo 3)

Cambio: `cotizaciones_mid:openspec/changes/crear-modificacion-solicitud/`, tarea 3.5.
Entorno: MID en 8084 con recarga en caliente y CRUD en 8085, ejecutado el 21 de diciembre de 2026.
Solicitud de prueba: maestro 1588, versión vigente 388 con los ítems activos 127 a 130.

### Payload usado para abrir la modificación

```json
{"UsuarioCreacionId":6635}
```

Petición: `POST http://127.0.0.1:8084/v1/solicitud/modificar/1588`

Resultado: `201`. Se creó la modificación 391 con `RegistroActual=false`, `EstadoId=8194`, `AnteriorId.Id=388` y relaciones activas 83 a 86 hacia los ítems 127 a 130. El historial 61 quedó con estado `BORRADOR_COT`.

### Payload usado para editar el ítem compartido

El ítem 127 es compartido por las versiones 388 y 391.

```json
{
  "Nombre": "Bien de prueba 1 - edición modificación live",
  "Descripcion": "ABCDEFGHIJKLMNO",
  "TipoBienServicioId": 8213,
  "UnidadMedidaId": 8216,
  "Cantidad": 10,
  "UsuarioModificacionId": 6635
}
```

Petición: `PUT http://127.0.0.1:8084/v1/solicitud/detalle/391/127`

Resultado: `200`. El MID creó el ítem copia 132 con `TipoRegistro=REGISTRO_MANUAL`, `DetSolicitudCotizacionId=1` y la relación activa 87 entre la modificación 391 y el ítem 132.

### Payload usado para eliminar

No se envió `body`.

Petición: `DELETE http://127.0.0.1:8084/v1/solicitud/detalle/391/128`

Resultado: `200`. La relación activa de 391 con el ítem 128 quedó inactiva y el ítem 128 permaneció activo. El ítem 128 dejó de aparecer al consultar `GET /v1/solicitud/detalle/391`.

## Comprobaciones del grupo 3

| Caso | Resultado observado |
|---|---|
| Edición de ítem compartido | Se devolvió `200`, con el nuevo ítem 132. |
| Original 127 | Conservó nombre `"Bien de prueba 1"`, cantidad `10`, `TipoRegistro=CARGUE_MASIVO` y `Activo=true`. |
| Relación original 127 | Continuó activa con la versión vigente 388 mediante la relación 70. |
| Copia 132 | Se creó activa, `REGISTRO_MANUAL`, detalle `1`, y relacionada con 391 mediante la relación 87. |
| Eliminación 128 | Se devolvió `200`; el ítem 128 siguió activo y su relación con 391 dejó de aparecer como activa. |
| Lectura de 391 después de editar y eliminar | La tabla ya no mostró 128 ni 127 y mostró 129, 130 y 132. |

## Restauración del grupo 3

Se restauraron mediante borrados lógicos del CRUD:

- Versión 391: inactiva.
- Historial de estado 61: eliminado.
- Ítem temporal 132: inactivo.
- Relaciones temporales 85, 86 y 87: inactivas.

Las relaciones 83 y 84 ya habían sido inactivadas por las operaciones:

- Relación 83: inactivada al editar el compartido 127.
- Relación 84: inactivada al eliminar el ítem 128.

Comprobaciones posteriores:

- `GET /v1/hist_mst_solicitud_cotizacion/391` respondió con `Activo=false`.
- `GET /v1/hist_det_solicitud_cotizacion/132` respondió con `Activo=false`.
- `GET /v1/hist_det_solicitud_cotizacion/128` respondió con `Activo=true`.
- `GET /v1/hist_mst_solicitud_cotizacion?query=MstSolicitudCotizacionId.Id:1588,RegistroActual:false,Activo:true&limit=10` devolvió `Data=[]`.

La solicitud 1588 volvió a quedar sin modificaciones activas y la versión vigente 388 no cambió.

## Verificación del cargue masivo en una modificación (grupo 4)

Cambio: `cotizaciones_mid:openspec/changes/crear-modificacion-solicitud/`, tareas 4.1 y 4.2.
Entorno: MID en 8084 con recarga en caliente y CRUD en 8085, ejecutado el 21 de diciembre de 2026.
Solicitud de prueba: maestro 1588, versión vigente 388.

### Pruebas automatizadas

| Prueba | Resultado |
|---|---|
| `TestCargueMasivoModificacionResponde409AntesDeLeerArchivo` | Paso en verde después de implementar la precondición. |
| `go test ./services/... -count=1` | Paso; paquete `services` sin fallos. |
| `go test ./... -count=1` | Paso; todos los paquetes del MID sin fallos. |

La prueba roja anterior devolvió `400` porque el archivo se procesaba antes de consultar la versión. Después de la corrección, resolvió la versión primero y respondió `409` sin escrituras.

### Verificación viva

No había modificaciones activas antes de esta prueba.

Payload usado para abrir la modificación temporal:

```json
{"UsuarioCreacionId":6635}
```

Petición: `POST http://127.0.0.1:8084/v1/solicitud/modificar/1588`

Resultado: `201`, modificación temporal 392 con `RegistroActual=false`, `EstadoId=8194` y `AnteriorId.Id=388`. La apertura creó las relaciones temporales 88 a 91 hacia los ítems 127 a 130 y el historial 62.

Payload usado para el cargue masivo:

```json
{
  "base64data": "UEsDBA==",
  "enlace_plantilla": "https://plantilla.example/prueba.xlsx",
  "UsuarioCreacionId": 6635
}
```

Petición: `POST http://127.0.0.1:8084/v1/solicitud/detalle/cargue-masivo/392`

Resultado: `409`, con mensaje `La solicitud de cotización no está en estado Borrador`. El mensaje se mantuvo por la convención actual del servicio; el resultado esperado del grupo 4 es rechazar una modificación antes de leer el archivo.

Comprobaciones posteriores:

- `GET /v1/solicitud/detalle/392` devolvió los cuatro ítems originales copiados por la apertura. No apareció un ítem nuevo.
- La consulta de `cargue_masivo` para la modificación 392 devolvió `Data=[]`. No se creó ningún registro de cargue.

### Restauración del grupo 4

Se restauraron mediante borrados lógicos del CRUD:

- Versión 392: inactiva.
- Historial de estado 62: eliminado.
- Relaciones temporales 88, 89, 90 y 91: inactivas.

Comprobaciones posteriores:

- `GET /v1/hist_mst_solicitud_cotizacion/392` respondió con `Activo=false`.
- `GET /v1/hist_mst_solicitud_cotizacion?query=MstSolicitudCotizacionId.Id:1588,RegistroActual:false,Activo:true&limit=10` devolvió `Data=[]`.
- La consulta de `cargue_masivo` para la modificación 392 devolvió `Data=[]`.

La solicitud 1588 volvió a quedar sin modificaciones activas y sin registros temporales de cargue.
