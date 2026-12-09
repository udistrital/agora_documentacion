# Tasks

Los cambios se hacen en `cotizaciones_mid`, sobre la rama base `feature/issue-92/primeros-endpoints-solicitud-cotizacion` (`e621bcd`). La rama de trabajo de #93 debe partir de esa base. Los endpoints del CRUD se consumen sin cambios.

Cada grupo sigue el mismo orden:

- **A. Escribir las pruebas.** Describen el comportamiento del grupo: validaciones, flujo de escritura, errores y pertenencia.
- **B. Ejecutar las pruebas y confirmar que fallan.** Deben fallar por la razón esperada (función sin implementar, respuesta distinta). Un error de compilación no cuenta. Cada prueba nueva lleva un comentario marcador de prueba pendiente en el código, y el marcador se quita cuando la prueba pasa.
- **C. Implementar.** Escribir solo el código necesario para pasar las pruebas del grupo. Documentar en línea según la skill `inline-documentation`.
- **D. Ejecutar las pruebas y confirmar que pasan.** Pasan las pruebas del grupo, `go build ./...`, `go vet ./...` y la suite completa de `cotizaciones_mid`. Cualquier fallo ajeno se informa por nombre.

Los grupos se ejecutan en orden. Cada grupo deja el repositorio compilando.

## Grupo 0: prerrequisitos y confirmaciones

- [x] 0.1 Rama de trabajo `feature/issue-93/items-solicitud` creada desde `e621bcd`, base de #92. El usuario cambió el HEAD. Verificado en solo lectura: la rama está en `e621bcd`, el árbol está limpio y `e621bcd` es ancestro del HEAD.
- [ ] 0.2 Confirmar que las escrituras (POST, PUT y DELETE) solo aplican a la versión vigente en Borrador (D0). Verificación: la respuesta queda anotada en `design.md`.
- [ ] 0.3 Confirmar O3 de `design.md`: el `Id` de la respuesta de `POST /v1/solicitud` es el de la versión creada. Verificación: decisión anotada en `design.md`.
- [ ] 0.4 Confirmar O2 de `design.md`: si los artefactos de OpenSpec deben duplicarse en `cotizaciones_mid`. Verificación: decisión anotada en `design.md`.
- [ ] 0.5 Confirmar en la rama del CRUD que existen `hist_det_solicitud_cotizacion` (POST, PUT, DELETE), `rel_hist_mst_det_solicitud_cotizacion` (POST, PUT, DELETE) y `hist_mst_solicitud_cotizacion` (GET, PUT). Verificación: `grep` de las rutas en `routers/router.go` del CRUD, con el resultado anotado.
- [ ] 0.6 Confirmar que hay una instancia local del CRUD de cotizaciones en `localhost:8085` disponible para la verificación en vivo (grupo 8). Verificación: `GET` de una `hist_mst_solicitud_cotizacion` existente responde 200. Hoy el contenedor `cotizaciones_db` está activo, pero el CRUD no escucha en `8085`.

## Grupo 0b: cambio previo en #92 (`GET` y `PUT /v1/solicitud/:id` por `hist_mst`)

Se hace antes del grupo 1 y en la misma rama. Sigue el mismo orden de A a D.

- [ ] 0b.A Pruebas con CRUD simulado (como `services/solicitud_test.go` de #92): `GET /v1/solicitud/:id` con un `hist_mst` existente devuelve la solicitud de esa versión. Con un `hist_mst` inexistente o inactivo responde 404. `PUT /v1/solicitud/:id` sobre una versión no vigente responde 409 y no escribe. `PUT` sobre una versión vigente en Borrador conserva el comportamiento actual. Los `mst_solicitud_cotizacion.id` ya no se aceptan en la ruta.
- [ ] 0b.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 0b.C Implementar la resolución por id de versión en `Obtener` y `Actualizar`, reemplazando `cargarVersionVigente` en esas dos operaciones. `Crear` queda sin cambios hasta resolver O3.
- [ ] 0b.D Ejecutar las pruebas y la suite de #92. Pasan. Las pruebas de #92 que usan `mst_solicitud_cotizacion.id` en la ruta se actualizan en el mismo cambio y se anota cada una.

## Grupo 1: resolución de la versión y del ítem (D0)

- [ ] 1.A Pruebas con CRUD simulado (como `services/solicitud_test.go` de #92): `{id}` inexistente responde 404. Una versión inactiva responde 404. Una solicitud inactiva responde 404. La consulta acepta una versión no vigente. Una escritura sobre una versión no vigente responde 409. Un `{detalleId}` sin `rel` activo desde `{id}` responde 404. Un identificador no positivo responde 400. Un CRUD que no responde responde 502.
- [ ] 1.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 1.C Implementar `resolverVersionPorID` (consulta nueva por `hist_mst`), usar `verificarMaestroActivo` y `resolverBorrador` de #92 sin copiarlos, y `buscarRelActivo`.
- [ ] 1.D Ejecutar las pruebas y la suite. Pasan.

## Grupo 2: validación de entrada y configuración

- [ ] 2.A Pruebas de validación (D8) con `decodificarCuerpo`: `TipoBienServicioId` distinto de 8213 y 8214 responde 400 sin consultar el CRUD. Nombre vacío, descripción vacía, cantidad cero o negativa, y cantidad con más de 12 dígitos enteros responden 400. `DetSolicitudCotizacionId` ausente o no positivo responde 400 en el POST. Un JSON con campos desconocidos responde 400.
- [ ] 2.B Pruebas de configuración (D9): `RegistroManual` se lee de `conf/app.conf`. Si la clave falta, la escritura responde 500 y no escribe nada.
- [ ] 2.C Ejecutar las pruebas. Confirmar que fallan.
- [ ] 2.D Implementar `models/detalle_solicitud.go`, la validación en el service, la lectura de `RegistroManual`, y agregar `RegistroManual = 1` y `RegistroCargueMasivo = 2` a `conf/app.conf` con el comentario `PROVISIONAL` de D9.
- [ ] 2.E Ejecutar las pruebas y la suite. Pasan.

## Grupo 3: consulta de ítems (GET)

- [ ] 3.A Pruebas: la consulta devuelve los `hist_det` activos ligados a `{id}` por `rel` activo (D5). Sin ítems devuelve lista vacía. La consulta funciona para una versión no vigente y no exige Borrador. Dos `rel` activos con el mismo identificador responden 409. Una versión que no existe responde 404.
- [ ] 3.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 3.C Implementar `Listar`, el controlador `DetalleSolicitudController.GetAll` con `@router /solicitud/:id/detalle [get]`, y el registro en `routers/router.go` con `NSInclude`.
- [ ] 3.D Ejecutar las pruebas y la suite. Pasan.

## Grupo 4: registro o reemplazo de un ítem (POST)

- [ ] 4.A Pruebas: el POST crea el `hist_det` con `registro_actual=true`, `tipo_registro` de `RegistroManual` y el `rel` hacia `{id}` (D1, pasos 2 y 3). Si la versión ya tiene un `rel` activo con el mismo `DetSolicitudCotizacionId`, el POST marca inactivo ese `rel` y no modifica el `hist_det` anterior (D1, paso 1). El mismo identificador en otra solicitud no provoca error (D6). Un estado distinto de Borrador responde 409. Un fallo al crear el `rel` responde 502.
- [ ] 4.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 4.C Implementar `Crear` y `DetalleSolicitudController.Post` con `@router /solicitud/:id/detalle [post]`.
- [ ] 4.D Ejecutar las pruebas y la suite. Pasan.

## Grupo 5: actualización de un ítem (PUT, sin crear historial)

- [ ] 5.A Pruebas: el PUT actualiza en el lugar el `hist_det` con `Id = {detalleId}` (D2). No crea ningún `hist_det` ni `rel`, y no marca inactivos otros registros. `tipo_registro` no cambia. Si el `hist_det` tiene otro `rel` activo de otra versión, responde 409 y no escribe. Sin Borrador responde 409 y no escribe.
- [ ] 5.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 5.C Implementar `Actualizar` y `DetalleSolicitudController.Put` con `@router /solicitud/:id/detalle/:detalleId [put]`.
- [ ] 5.D Ejecutar las pruebas y la suite. Pasan.

## Grupo 6: eliminación de un ítem (DELETE)

- [ ] 6.A Pruebas: el DELETE marca inactivo el `rel` de `{id}` hacia `{detalleId}` (D3). Marca inactivo el `hist_det` solo si ningún otro `rel` activo lo usa. Un `{detalleId}` sin `rel` activo desde `{id}` responde 404 sin escribir. La consulta posterior no lo lista. Sin Borrador responde 409.
- [ ] 6.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 6.C Implementar `Eliminar` y `DetalleSolicitudController.Delete` con `@router /solicitud/:id/detalle/:detalleId [delete]`.
- [ ] 6.D Ejecutar las pruebas y la suite. Pasan.

## Grupo 7: clasificación de la solicitud (tipo_bien_servicio_id)

- [ ] 7.A Pruebas de D7: sin ítems activos, NULL; solo 8213, 8213; solo 8214, 8214; mezcla, 8215. El PUT del `hist_mst` envía el objeto completo con el campo actualizado. Un fallo del PUT responde 502 después de las escrituras de ítems. La regla se aplica después de POST, PUT y DELETE.
- [ ] 7.B Ejecutar las pruebas. Confirmar que fallan.
- [ ] 7.C Implementar `recalcularClasificacion` y llamarla después de POST, PUT y DELETE.
- [ ] 7.D Ejecutar las pruebas y la suite. Pasan.

## Grupo 8: documentación y verificación

- [ ] 8.1 Anotaciones de Swagger en el controlador nuevo, con los códigos 400, 404, 409 y 502 de cada ruta. Documentar que `{id}` es `hist_mst_solicitud_cotizacion.id` y `{detalleId}` es `hist_det_solicitud_cotizacion.id`.
- [ ] 8.2 Documentación en línea de cada función nueva, según la skill `inline-documentation`.
- [ ] 8.3 Suite completa: `go build ./...`, `go vet ./...` y `go test ./... -count=1` en `cotizaciones_mid`. Verificación: todo pasa, o cada fallo ajeno se informa por nombre.
- [ ] 8.4 Verificación en vivo contra `localhost:8085` con datos propios. Casos: crear un ítem, editarlo sin crear historial, reemplazarlo con el mismo `DetSolicitudCotizacionId`, eliminarlo, consultar, cambiar la clasificación entre bien, servicio y mixta, y probar 404 con un `hist_mst` inexistente. Verificación: los resultados se registran en `commentarios/verificacion/` con fecha nueva.
- [ ] 8.5 Restaurar los registros modificados durante la verificación y anotar cada restauración (regla de datos de `ENTRYPOINT.md`).

## Grupo 9: documentación de la issue

- [ ] 9.1 Actualizar `docs/integracion-mid/README.md` con el estado de #93, el enlace a este plan y la base sobre #92.
- [ ] 9.2 Actualizar `commentarios/` solo con un comentario nuevo. Los comentarios externos no se modifican.

## Seguimiento de Git

- Crear la rama, hacer commits y abrir el PR a `develop` requieren las confirmaciones del grupo 0. Kiro no ejecuta esos comandos sin ellas.
- #92 no está integrado en `develop`. Si se integra antes de implementar #93, la base se actualiza y se anota en `design.md`.
