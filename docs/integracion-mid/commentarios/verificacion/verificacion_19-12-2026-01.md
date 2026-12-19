# Verificación 19-12-2026-01: estados de cotización (issue-124)

Cambio: `issue-124/impl-estados-cotizacion`. Proyecto: `cotizaciones_crud`.
Entorno: PostgreSQL en 5432, servicio en 8085 con hot reload.

## Pruebas automatizadas

Línea base (antes de cambiar código): 39 fallas en `tests/integracion`, todas en `HistMstCotizacion` y `RelHistMstDetCotizacion`. Causa: la base ya tenía `estado_id NOT NULL` y los modelos no lo enviaban.

Después de los cambios y de regenerar con los scripts:

| Comando | Resultado |
|---|---|
| `go build ./...` | OK |
| `go vet ./...` | OK |
| `go test ./scripts/... -count=1` | OK (corregir_auditoria, corregir_filtros, corregir_paginacion, corregir_sort) |
| `go test ./tests/unitarias/... -count=1` | OK (controladores y modelos) |
| `go test ./tests/integracion/... -count=1` | OK. `HistMstCotizacion` y su tabla nueva: 55 pruebas PASS, 0 FAIL, 0 SKIP |

Nota sobre la línea base: las 39 fallas desaparecieron antes de regenerar porque el helper de pruebas enviaba `EstadoId: 0`, que `validarObligatorios` acepta. La regeneración cambió el helper a `EstadoId: 1` y añadió pruebas de obligatoriedad (`TestHistMstCotizacionPostSinEstadoId`).

Efecto colateral de la regeneración: los scripts también generaron pruebas nuevas para `Documento.Nombre` (`TestDocumentoNombreOpcionalOmitido` y `TestDocumentoNombreOpcionalNulo`) y actualizaron pruebas de `documento`. El código de `documento` no cambió; los archivos de prueba commiteados estaban desactualizados.

## Verificación en vivo (servicio en 8085)

| Caso | Petición | Respuesta |
|---|---|---|
| POST `hist_mst_cotizacion` sin `EstadoId` | POST con fechas, soporte y `RegistroActual`, sin `EstadoId` | 400, "the field EstadoId is required and cannot be null" |
| POST `hist_mst_cotizacion` con `EstadoId: null` | POST con `"EstadoId": null` | 400, mismo mensaje |
| POST `hist_mst_cotizacion` con `EstadoId: 1` | POST completo | 201, `EstadoId` guardado como 1 (verificado con GET) |
| PUT `hist_mst_cotizacion` con `EstadoId: 2` | PUT con `Id` del registro | 200, GET posterior muestra `"EstadoId": 2` |
| PUT `hist_mst_cotizacion` sin `EstadoId` | PUT sin el campo | 400, "the field EstadoId is required and cannot be null" |
| POST `hist_mst_cotizacion_estado_hist` válido | `HistMstCotizacionId` existente | 201, GET devuelve el registro con su padre |
| POST `hist_mst_cotizacion_estado_hist` con llave foránea inexistente | `HistMstCotizacionId.Id = 999999999` | 400, "The request contains an incorrect data type or an invalid parameter" |
| POST `hist_mst_cotizacion_estado_hist` con `Justificacion` vacía | `Justificacion: ""` | 400, "the field Justificacion cannot be empty" |
| PUT `hist_mst_cotizacion_estado_hist` | Cambio de `ResponsableTerceroId`, `Justificacion` y `EstadoHistId` | 200, GET posterior muestra los valores nuevos |
| DELETE `hist_mst_cotizacion_estado_hist` | Id del registro | 200 |
| DELETE `hist_mst_cotizacion` | Id del registro | 200 |

El DELETE es lógico: el controlador marca `Activo` en falso. Quedan en la base de desarrollo, inactivos, los registros `hist_mst_cotizacion` 195, 196 y 197, y `hist_mst_cotizacion_estado_hist` 35. El 195 se creó en la primera prueba y no se borró.

## Regeneración de rutas y documentación

- `bee generate routers`: `routers/commentsRouter.go` agrega 45 líneas (sin contar espacios) para `HistMstCotizacionEstadoHistController`. El resto del diff es reformato de `bee`.
- `GOROOT=/usr/local/go bee generate docs`: `swagger/swagger.json` y `swagger/swagger.yml` incluyen la tabla nueva.
