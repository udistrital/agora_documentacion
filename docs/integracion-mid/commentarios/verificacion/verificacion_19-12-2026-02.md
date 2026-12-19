# Verificación 19-12-2026-02: rutas con parámetros al final (MID)

Cambio: `cotizaciones_mid:openspec/changes/refactor-rutas-parametros-final`. Proyecto: `cotizaciones_mid`.
Entorno: CRUD `cotizaciones_crud` en 8085, catálogos de Parámetros y Terceros de la red de pruebas. Una instancia del MID con el código de este cambio en un puerto temporal, y otra con el código de HEAD del repositorio, también en un puerto temporal.

## Pruebas automatizadas

| Comando | Resultado |
|---|---|
| `go test ./... -count=1` | OK en `cotizaciones_mid`, `config`, `controllers`, `models`, `routers`, `services` y `utils` |
| `go vet ./...` | OK |
| `gofmt -l` sobre `controllers`, `models`, `routers`, `services`, `utils`, `config` y `main.go` | Sin archivos pendientes |

Paquete `routers` (nuevo, `routers/router_test.go`):

- `TestRutasNuevasValidanIdentificadorAntesDelCRUD`: seis rutas nuevas existen con su método y responden 400 con identificador 0.
- `TestRutasAnterioresNoExisten`: seis rutas anteriores responden 404.
- `TestCargueMasivoSinIdentificadorNoLlegaAlCRUD`: `POST /v1/solicitud/detalle/cargue-masivo` responde 400 y no se confunde con la ruta de registro.
- `TestRutasNuevasPasanParametrosAlServicio` y `TestCargueMasivoNuevaRutaPasaVersionAlServicio`: el servicio recibe la versión y el ítem en el orden de la ruta.

Antes de implementar, las tres primeras pruebas fallaron por la causa esperada: las rutas nuevas respondían 404 y las anteriores respondían 400. La prueba de mapeo se escribió después de implementar. Para comprobar que detecta un error, se invirtió temporalmente el orden de `:id` y `:detalleId` en `routers/commentsRouter.go`. La prueba falló con el mensaje "servicio recibió ... versión=9 ítem=7". Después se restauró el archivo y volvió a pasar.

Generación de rutas: `bee generate routers` regeneró `routers/commentsRouter.go`. Se aplicó `gofmt` y se restauró el orden original de dos entradas de `SolicitudListadoController`. El diff del archivo tiene 10 líneas de rutas cambiadas.

## Verificación en vivo: peticiones de rechazo y de versión inexistente

Se comparó la ruta anterior, servida desde HEAD, con la ruta nueva, servida desde el código del cambio. Ninguna de estas peticiones escribió en el CRUD.

| Operación | Ruta anterior | Ruta nueva | Código anterior | Código nuevo | Mensaje |
|---|---|---|---|---|---|
| Listar, identificador 0 | `GET /v1/solicitud/0/detalle` | `GET /v1/solicitud/detalle/0` | 400 | 400 | Identificador no positivo |
| Listar, versión 999999 | `GET /v1/solicitud/999999/detalle` | `GET /v1/solicitud/detalle/999999` | 404 | 404 | La versión no existe |
| Registrar sin cuerpo | `POST /v1/solicitud/999999/detalle` | `POST /v1/solicitud/detalle/999999` | 400 | 400 | `DetSolicitudCotizacionId` no positivo |
| Editar sin cuerpo | `PUT /v1/solicitud/999999/detalle/1` | `PUT /v1/solicitud/detalle/999999/1` | 400 | 400 | `UsuarioModificacionId` no positivo |
| Eliminar versión 999999 | `DELETE /v1/solicitud/999999/detalle/1` | `DELETE /v1/solicitud/detalle/999999/1` | 404 | 404 | La versión no existe |
| Cargue sin archivo | `POST /v1/solicitud/999999/detalle/cargue-masivo` | `POST /v1/solicitud/detalle/cargue-masivo/999999` | 400 | 400 | `base64data` obligatorio |
| Cancelar sin cuerpo | `POST /v1/solicitud/999999/cancelar` | `POST /v1/solicitud/cancelar/999999` | 400 | 400 | `UsuarioModificacionId` no positivo |

Casos adicionales sobre la instancia nueva:

| Petición | Código | Mensaje |
|---|---|---|
| `POST /v1/solicitud/detalle/cargue-masivo/0` | 400 | Identificador de la versión no positivo, sin leer el archivo |
| `POST /v1/solicitud/cancelar/0` | 400 | Identificador no positivo |
| `POST /v1/solicitud/0/detalle/cargue-masivo` (ruta anterior) | 404 | Ruta inexistente |
| `GET /v1/solicitud/0/detalle` (ruta anterior) | 404 | Ruta inexistente |
| `POST /v1/solicitud/0/cancelar` (ruta anterior) | 404 | Ruta inexistente |

## Verificación en vivo: escrituras exitosas

Se creó una solicitud en Borrador con `POST /v1/solicitud`, con el mismo tipo de cuerpo que usan las verificaciones del 10 y del 11 de diciembre. Resultado: HTTP 201, versión `VersionId` 385, solicitud `SolicitudId` 1585, estado BORRADOR_COT. Después se ejecutaron las escrituras sobre la versión 385 con las rutas nuevas. El usuario de auditoría fue 6635, el mismo de las verificaciones de cargue del 16 y del 17 de diciembre.

| Paso | Petición | Código | Resultado |
|---|---|---|---|
| 1 | `GET /v1/solicitud/detalle/385` | 200 | Lista vacía |
| 2 | `POST /v1/solicitud/detalle/385`, `DetSolicitudCotizacionId` 1, bien, unidad 8216 (UNIDAD), cantidad 2 | 201 | Ítem `Id` 112 creado, `TipoRegistro` REGISTRO_MANUAL |
| 3 | `GET /v1/solicitud/detalle/385` | 200 | Lista con el ítem 112 |
| 4 | `PUT /v1/solicitud/detalle/385/112`, nombre y cantidad cambiados | 200 | Ítem 112 con nombre "Monitor 27 IPS editado" y cantidad 3 |
| 5 | `GET /v1/solicitud/detalle/385` | 200 | Lista con los valores editados |
| 6 | `DELETE /v1/solicitud/detalle/385/112` | 200 | Ítem retirado |
| 7 | `GET /v1/solicitud/detalle/385` | 200 | Lista vacía |
| 8 | `POST /v1/solicitud/detalle/cargue-masivo/385` con `test_01_valido_completo.xlsx` (archivo de `verificacion_16-12-2026-01`) | 201 | Cuatro ítems creados, `Erróneos` vacío. Ítems `Id` 113 a 116 (dos bienes y dos servicios) |
| 9 | `GET /v1/solicitud/detalle/385` | 200 | Lista con los cuatro ítems del cargue |
| 10 | `DELETE /v1/solicitud/detalle/385/{113,114,115,116}` | 200 | Cuatro ítems retirados |
| 11 | `GET /v1/solicitud/detalle/385` | 200 | Lista vacía |

Los pasos 2 y 4 cubren el registro y la edición de ítems por las rutas nuevas, el paso 6 la eliminación, y el paso 8 el cargue masivo.

## Estado del CRUD después de las pruebas

| Tabla | Registros | Estado |
|---|---|---|
| `mst_solicitud_cotizacion` | 1 | Activo. Solicitud 1585 |
| `hist_mst_solicitud_cotizacion` | 1 | Activo. Versión 385 en BORRADOR_COT, dejada así porque el CRUD no tiene endpoint para borrar versiones |
| `hist_det_solicitud_cotizacion` | 5 | Inactivos. Ítems 112 a 116 |
| `rel_hist_mst_det_solicitud_cotizacion` | 5 | Inactivas. Relaciones de esos ítems con la versión 385 |
| `cargue_masivo` | 1 | Registro del lote del paso 8. Queda como historial |

Los registros de la solicitud 1585, la versión 385 y el lote de cargue quedan en la base de desarrollo. El entorno es descartable, según `ENTRYPOINT.md`, y estos registros se anotan aquí para que se puedan limpiar.

## Limitaciones

- No se ejecutó la cancelación con datos válidos. La ruta nueva se verificó solo con rechazos.
- La cobertura de los pasos 2 a 10 es sobre el entorno de desarrollo. Las pruebas automatizadas de `routers/router_test.go` verifican el mapeo de parámetros con un servicio falso, no el resultado con datos reales.

## Estado de los procesos

- Las instancias temporales de esta verificación se detuvieron al terminar: 8087 con el código de HEAD y 8086 con el código nuevo.
- El proceso que escucha en 8084 cambió de PID durante la sesión (de 143562 a 154608). Ya responde con las rutas nuevas. Esta sesión no lo reinició ni lo detuvo; no se conoce quién lo reinició.
