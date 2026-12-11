# Verificación de servicios y puertos, 11 de diciembre de 2026 (segunda parte)

Registro de la verificación del entorno local antes de integrar el MF de Cotizaciones con el MID de solicitudes. Solo se hicieron lecturas: sondeos de puertos, peticiones `GET` y consultas `SELECT`. No se escribió en el CRUD, en el MID ni en la base.

## Entorno verificado

| Servicio | Puerto | Estado | Prueba | Resultado |
|---|---|---|---|---|
| Base `cotizaciones_db` (contenedor Docker) | 5432 | Abierto | `docker ps` y `SELECT version()` | Publica `0.0.0.0:5432->5432/tcp`. PostgreSQL 18.6 |
| Esquema `cotizaciones` | (base `postgres`) | Presente | `SELECT count(*)` sobre `information_schema.schemata` | 1 |
| `cotizaciones_crud` | 8085 | Abierto | `GET /v1/hist_mst_solicitud_cotizacion/?limit=1` | 200 |
| `cotizaciones_mid` | 8084 | Abierto | `GET /solicitud/999999/detalle` | 404 (versión inexistente, como se diseñó) |
| `gestion_cotizaciones_mf` | 4204 | Abierto | `GET /` | 200 |
| `agora_root_mf` | 4200 | Abierto | `GET /` | 200 |

## Configuración revisada

| Elemento | Valor | Observación |
|---|---|---|
| `gestion_cotizaciones_mf`, `src/environments/environment.ts`, `COTIZACIONES_MID_SERVICE` | `http://localhost:8084/v1` | Coincide con el puerto del MID |
| `cotizaciones_mid`, `.env.example`, `COTIZACIONES_CRUD_SERVICE` | `http://localhost:8082/v1` | No coincide con el CRUD (8085). Pendiente de corregir |
| Rama de `cotizaciones_mid` | `feature/issue-93/items-solicitud` | Consultada con `git branch --show-current` |
| Rama de `gestion_cotizaciones_mf` | `feature/issue-93/integracion-mid-detalle-solicitud` | Consultada con `git branch --show-current` |

## Rutas del MID disponibles

Según `cotizaciones_mid:routers/commentsRouter.go` en la rama indicada:

- `POST /solicitud` y `GET`/`PUT /solicitud/:id`.
- `GET`, `POST` en `/solicitud/:id/detalle`, y `PUT`, `DELETE` en `/solicitud/:id/detalle/:detalleId`.

El MID todavía no expone listado ni detalle de solicitudes del solicitante o del encargado.

## Estado de la integración en el MF

- `gestion_cotizaciones_mf` ya llama al MID para crear y actualizar la solicitud (`SolicitudCotizacionMidService`, con `crear` y `actualizar`).
- El listado, el detalle y los pasos posteriores siguen en la capa simulada (`SolicitudesServiceMock`).

## Pendiente

- Corregir `COTIZACIONES_CRUD_SERVICE` en `cotizaciones_mid/.env.example` a `8085`.
- Confirmar con el equipo si la integración de listado y detalle en el MF depende de rutas del MID que todavía no existen.

## Datos

No hubo escrituras. Ningún registro del CRUD ni de la base se creó, modificó ni borró en esta verificación.

## Verificación en vivo de los grupos 13 y 14 del MID (repetición de la tarde)

Se repitió la verificación del entorno con el mismo procedimiento de esta verificación y se hicieron las pruebas en vivo de 13.3 y de la parte de GET y PUT de 14.3. Se escribió en el CRUD local y en la base, solo con registros creados por esta prueba, y se restauraron al final.

### Entorno en la repetición

| Servicio | Puerto | Estado | Prueba | Resultado |
|---|---|---|---|---|
| Base `cotizaciones_db` | 5432 | Abierto | `SELECT count(*)` en las cinco tablas de la solicitud | 0 filas en cada tabla (línea base) |
| `cotizaciones_crud` | 8085 | Abierto | `GET /v1/hist_mst_solicitud_cotizacion/?limit=1` | 200 |
| `cotizaciones_mid` (proceso de desarrollo) | 8084 | Abierto | `GET /v1/solicitud/999999` | 404 |
| `cotizaciones_mid` (compilación de esta sesión) | 8094 | Temporal | Pruebas de esta sección | Detenido al terminar |
| Parámetros | 8510 (host de pruebas) | Respondió | `GET /v1/parametro?limit=1` | 200 en 0,26 s |
| `gestion_cotizaciones_mf` | 4204 | Abierto | `GET /` | 200 |
| `agora_root_mf` | 4200 | Abierto | `GET /` | 200 |

Al mediodía Parámetros no respondía. Por eso 13.3 y la parte de GET y PUT de 14.3 quedaron pendientes en la primera revisión.

El proceso de 8084 arrancó a las 12:37 y es anterior a la última modificación de `services/solicitud.go`. Para esta prueba se compiló el código actual y se levantó en 8094. El proceso de 8084 no se reinició.

### Grupo 13.3: máximo de identificadores

| Paso | Resultado esperado | Resultado obtenido |
|---|---|---|
| `POST /v1/solicitud` (solicitud A) | 201, estado Borrador | 201, `BORRADOR` |
| `POST /v1/solicitud/{A}/detalle` con `DetSolicitudCotizacionId` 1, 2 y 3 | 201 en los tres | 201 en los tres |
| `DELETE /v1/solicitud/{A}/detalle/{ítem 3}` | 200 | 200 |
| `GET /v1/solicitud/{A}` | `MaxDetSolicitudCotizacionId` = 3 (el ítem eliminado cuenta) | 3 |
| `POST /v1/solicitud` (solicitud B) y su ítem con `DetSolicitudCotizacionId` 50 | 201 | 201 |
| `GET /v1/solicitud/{A}` después de crear B | Sigue en 3 (el ítem 50 es de otra solicitud) | 3 |

### Grupo 14.3: GET y PUT de la versión

Las versiones 264 y 265 se crearon con `POST` directo al CRUD, con `RegistroActual=false`.

| Caso | Resultado esperado | Resultado obtenido |
|---|---|---|
| `GET` de una versión activa no vigente en Borrador | 200 | 200 |
| `PUT` de esa versión | 200, `RegistroActual` se conserva en `false` | 200; en la base `registro_actual` quedó en `f` y el título cambió |
| `GET` de una versión inactiva | 404 | 404 (tras el borrado lógico del CRUD) |
| `PUT` de una versión inactiva | 404 sin escribir | 404; el título no cambió |

Un PUT anterior a la inactivación actualizó el título de la versión 265. En ese momento seguía activa, porque el CRUD ignoró `Activo=false` al crearla (ver hallazgos).

La concurrencia de `FechaModificacion` no se probó en vivo. Las pruebas de `services/solicitud_vigencia_test.go` la cubren con el CRUD simulado.

### Hallazgos

- El CRUD `hist_mst_solicitud_cotizacion` ignora `Activo=false` en el `POST` y crea la versión activa. Para inactivar la versión de prueba se usó el `DELETE` lógico del CRUD.

### Datos de esta repetición

Registros creados:

- Maestros de solicitud: 1037 y 1038.
- Versiones: 262 y 263 (paso 1 por el MID), 264 y 265 (`POST` directo al CRUD).
- Historial de estado: 39 y 40.
- Ítems: 84, 85, 86 y 87.
- Relaciones de versión con ítem: 47, 48, 49 y 50.

Restauración: los registros se borraron por id, en una transacción, en orden de dependencia (relaciones, ítems, historial, versiones y maestros). Después, los conteos de las cinco tablas volvieron a 0 filas, igual que la línea base.

### Escenarios de recarga de la especificación (grupo 13)

Se verificaron en vivo los escenarios de «Recarga de la solicitud» de `specs/solicitud-cotizacion/spec.md`, con el MID de esta sesión en 8094 y el CRUD en 8085. Los datos se crearon con la API del MID y con el CRUD, solo para esta prueba.

| Escenario | Preparación | Esperado | Obtenido |
|---|---|---|---|
| Recarga exitosa | Versión vigente de la solicitud X | 200, `Data.Id` de la versión, `Data.SolicitudId` de la raíz, `Data.Solicitud` | 200, 266, 1039, presente |
| Máximo con ítems activos e inactivos | Ítems 3, 5 y 7; se eliminó el 7 | 7 | 7 |
| Versión no vigente | Versión 267 con `RegistroActual=false` | 200 | 200 |
| Máximo incluye ítems de otras versiones | Ítem 9 en la versión 267 | 9 en X | 9 |
| Ítems de otra solicitud no cuentan | Ítem 20 en la solicitud Z | X sigue en 9 | 9 |
| Solicitud sin ítems | Solicitud Y sin ítems | 0 | 0 |
| Versión inactiva | Borrado lógico de la versión de Y | 404 | 404 |
| Raíz inactiva | Borrado lógico del maestro de W | 404 | 404 |
| Recarga inexistente | `{id}` 999999999 | 404 | 404 |

Resultado: 12 de 12 comprobaciones en verde. Esta ronda no incluye la respuesta 502 por CRUD caído; la cubren las pruebas de `services/solicitud_maximo_test.go`.

Restauración: se borraron en una transacción las relaciones, ítems, historial, versiones y maestros creados (maestros 1039 a 1042, 5 versiones, 4 historiales de estado, 5 ítems y 5 relaciones). Los conteos de las cinco tablas volvieron a 0 filas.

### Grupo 15: `tipo_registro` como valor libre

Se verificó en vivo el arranque sin variables de registro y el registro de un ítem nuevo, con el MID compilado de esta sesión en 8094.

| Prueba | Esperado | Obtenido |
|---|---|---|
| Arranque sin `COTIZACIONES_REGISTRO_*` | El MID responde | Responde en 8094 |
| `POST /v1/solicitud` (solicitud de prueba) | 201 | 201 |
| `POST /v1/solicitud/{id}/detalle` (ítem 1) | 201, `TipoRegistro` = `REGISTRO_MANUAL` | 201, `REGISTRO_MANUAL` |
| Base `hist_det_solicitud_cotizacion.tipo_registro` del ítem | `REGISTRO_MANUAL` | `REGISTRO_MANUAL` |

Restauración: se borraron en una transacción el ítem, su relación, el historial, la versión y el maestro. Los conteos de las cinco tablas volvieron a 0 filas.

### Verificación en vivo tras la resolución del merge en `issue-93`

Se compiló el árbol resuelto del merge (rama `feature/issue-93/items-solicitud`, con #92 integrado) y se levantó en 8094 contra el CRUD local en 8085. Parámetros respondió 200.

| Prueba | Esperado | Obtenido |
|---|---|---|
| Ítem nuevo con `TipoRegistro` | `REGISTRO_MANUAL` | `REGISTRO_MANUAL` |
| `DELETE` de un ítem | 200 | 200 |
| `GET` de la recarga | 200 | 200 |
| `MaxDetSolicitudCotizacionId` con el ítem 7 eliminado | 7 | 7 |
| `GET` de una versión no vigente | 200 | 200 |
| `PUT` de una versión no vigente | 200 | 200, `RegistroActual` conservado en `false` |
| `MaxDetSolicitudCotizacionId` con ítem de otra versión | 9 | 9 |
| `GET` de una versión inactiva | 404 | 404 |
| `PUT` de una versión inactiva | 404 | 404 |
| `GET` de un `{id}` inexistente | 404 | 404 |

Resultado: 10 de 10 comprobaciones. Los registros creados se borraron en una transacción y los conteos de las cinco tablas volvieron a 0 filas.
