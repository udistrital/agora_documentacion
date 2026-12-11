# Tasks

> **Referencia.** La fuente de verdad de #93 es el change de OpenSpec `registro-items-solicitud` en `cotizaciones_mid:openspec/changes/archive/2026-12-11-registro-items-solicitud/`. Este documento queda como referencia y puede contener decisiones ya superadas.

Los cambios se hacen en `cotizaciones_mid`, en la rama de trabajo `feature/issue-93/items-solicitud` (HEAD `5d9ad1f` antes de los cambios de #93). Los endpoints del CRUD se consumen sin cambios.

Cada grupo sigue el mismo orden:

- **A. Escribir las pruebas.** Describen el comportamiento del grupo: validaciones, flujo de escritura, errores y pertenencia.
- **B. Ejecutar las pruebas y confirmar que fallan.** Deben fallar por la razón esperada (función sin implementar, respuesta distinta). Un error de compilación no cuenta. Cada prueba nueva lleva un comentario marcador de prueba pendiente en el código, y el marcador se quita cuando la prueba pasa.
- **C. Implementar.** Escribir solo el código necesario para pasar las pruebas del grupo. Documentar en línea según la skill `inline-documentation`.
- **D. Ejecutar las pruebas y confirmar que pasan.** Pasan las pruebas del grupo, `go build ./...`, `go vet ./...` y la suite completa de `cotizaciones_mid`. Cualquier fallo ajeno se informa por nombre.

Los grupos se ejecutan en orden. Cada grupo deja el repositorio compilando.

## Estado al 11 de diciembre

Las casillas reflejan el código de `cotizaciones_mid` en la rama `feature/issue-93/items-solicitud`. Una tarea se marca como realizada solo si su criterio se cumple en el código o en la verificación registrada. Las que el change superó se marcan como superadas y tienen su nota. El change de OpenSpec tiene su propia numeración de grupos (1 a 14), que no corresponde uno a uno con la de este plan.

## Grupo 0: prerrequisitos y confirmaciones

- [x] 0.1 Rama de trabajo `feature/issue-93/items-solicitud` creada desde `e621bcd`. Su HEAD actual es `5d9ad1f`, que incluye los commits de #92 (`eea768f`, `a54e84e`, `5d9ad1f`). Verificado en solo lectura el 10 de diciembre: árbol limpio y `e621bcd` es ancestro del HEAD.
- [x] 0.2 Confirmado el 10 de diciembre: todo lo que esté en estado Borrador se escribe (POST, PUT y DELETE de ítems), incluidas las modificaciones propuestas (`RegistroActual=false`). Una escritura sobre un `hist_mst` que no esté en Borrador devuelve 409. No depende de `RegistroActual`. Anotado en `design.md`, D0.
- [x] 0.3 O3 resuelto: el `Id` de `POST /v1/solicitud` es el de la versión y la raíz va en `SolicitudId`. Implementado en `eea768f`. Anotado en `design.md`.
- [ ] 0.4 Confirmar O2 de `design.md`: si los artefactos de OpenSpec deben crearse también en `cotizaciones_mid`. Verificación: decisión anotada en `design.md`. **Estado al 11 de diciembre:** pendiente. No hay decisión registrada.
- [x] 0.5 Rutas del CRUD verificadas en `cotizaciones_crud:routers/router.go` y sus controladores, rama `feature/issue-90/corregir-tipo-necesidad` (HEAD `638b30b`): `hist_det_solicitud_cotizacion` (Post, GetOne, GetAll, Put, Delete), `rel_hist_mst_det_solicitud_cotizacion` (Post, GetOne, GetAll, Put, Delete) e `hist_mst_solicitud_cotizacion` (Post, GetOne, GetAll, Put, Delete). **Estado al 11 de diciembre:** confirmado en el código y en vivo que el `DELETE` de `hist_det` y de `rel` es lógico (`Activo=false`).
- [ ] 0.6 Confirmar el puerto del CRUD local. `.env.example` del HEAD define `COTIZACIONES_CRUD_SERVICE=http://localhost:8082/v1`, y el usuario indicó 8085 como valor esperado. Verificación: el CRUD local responde 200 al `GET` de una `hist_mst_solicitud_cotizacion` existente, y el puerto queda anotado en `design.md`. **Estado al 11 de diciembre:** pendiente. El CRUD local responde en 8085 y `.env.example` sigue en 8082.
- [x] 0.7 Decididos el 10 de diciembre: TBS-1 (valores en `.env.example`, cargados por `app.conf`, con valores por defecto 8213, 8214 y 8215; D12), TBS-2 (control por `FechaModificacion`; D13) y TBS-3 (`tipo_bien_servicio_id` NULL en la versión de una modificación; D14). Anotado en `design.md`. **Estado al 11 de diciembre:** TBS-1 superado. La clasificación se resuelve por código en Parámetros (`TIP_NEC_COT`), no por variables de entorno. Ver `design.md`, alineación. TBS-2 y TBS-3 se mantienen.

## Grupo 0b: corrección de #92 sobre RegistroActual

El cambio de identificadores de #92 ya está en la base (`eea768f`). La corrección sobre `RegistroActual` decidida el 10 de diciembre falta. Ver `design.md`, "Cambio previo en #92".

- [x] 0b.A Pruebas de #92 para `GET` y `PUT /v1/solicitud/:id` por `hist_mst`. Implementado en `eea768f`. Nota: algunas pruebas asumen `RegistroActual`; se corrigen en 0b.E y 0b.H.
- [x] 0b.B Pruebas de #92 en verde antes de esta corrección. Verificado el 10 de diciembre: `go build ./...`, `go vet ./...` y `go test ./... -count=1` pasan en `5d9ad1f`.
- [x] 0b.C Resolución por id de versión en `Obtener` y `Actualizar` (`cargarVersionPorID`). Implementado en `eea768f`.
- [ ] 0b.E Pruebas de la corrección: **Estado al 11 de diciembre:** pendiente.
  - `GET` acepta una versión activa con `RegistroActual=false`.
  - `PUT` sobre una versión en Borrador con `RegistroActual=false` se permite, y el cuerpo enviado al CRUD conserva `RegistroActual=false`.
  - `PUT` sobre una versión activa que no está en Borrador responde 409 y no escribe.
  - Versión inexistente, inactiva o con maestro inactivo responde 404.
  - `Actualizar` detecta un cambio de `FechaModificacion` entre la lectura y el PUT: relee, reintenta una vez, y responde 409 si vuelve a cambiar (D13).
- [ ] 0b.F Ejecutar las pruebas nuevas. Confirmar que fallan por la razón esperada (409 por `RegistroActual`, o `RegistroActual` forzado a `true`). **Estado al 11 de diciembre:** pendiente.
- [ ] 0b.G Implementar la corrección: quitar la exigencia de `RegistroActual` en `cargarVersionPorID`, dejar de forzar `RegistroActual=true` en `Actualizar`, y eliminar `msgVersionNoVigente` si queda sin uso. **Estado al 11 de diciembre:** pendiente. La corrección de #92 no se inició y queda para una etapa posterior, condicionada a verificar con sus encargados.
- [ ] 0b.H Ejecutar las pruebas de #92 y la suite. Actualizar las pruebas que fijaban `RegistroActual`, y anotar cada una. Pasan `go build ./...`, `go vet ./...` y `go test ./... -count=1`. **Estado al 11 de diciembre:** pendiente.

## Grupo 1: resolución de la versión y del ítem (D0)

- [x] 1.A Pruebas con CRUD simulado (como `services/solicitud_test.go` de #92): `{id}` inexistente responde 404. Una versión inactiva responde 404. Una solicitud inactiva responde 404. La consulta acepta una versión activa aunque no sea la vigente. Una escritura sobre una versión en Borrador que no es la vigente (modificación propuesta) se permite. Una escritura sobre una versión que no está en Borrador responde 409. Un `{detalleId}` sin `rel` activo desde `{id}` responde 404. Un identificador no positivo responde 400. Un CRUD que no responde responde 502. **Estado al 11 de diciembre:** realizado en `services/detalle_solicitud_test.go`.
- [x] 1.B Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado. Fallaron por aserción antes de implementar.
- [x] 1.C Implementar la resolución de versión con `cargarVersionPorID` de #92, ya corregido en 0b.G, sin copiarlo, y `buscarRelActivo`. No se crea una consulta paralela por `hist_mst`. **Estado al 11 de diciembre:** realizado con `resolverVersion` y `buscarRelActivo`. No se usa `cargarVersionPorID`, como indica la decisión 9 del change (superada la parte de 0b.G, que no se hizo).
- [x] 1.D Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** realizado.

## Grupo 2: validación de entrada y configuración

- [x] 2.A Pruebas de validación (D8) con `decodificarCuerpo`: `TipoBienServicioId` distinto de 8213 y 8214 responde 400 sin consultar el CRUD. Nombre vacío, descripción vacía, cantidad cero o negativa, y cantidad con más de 12 dígitos enteros responden 400. `DetSolicitudCotizacionId` ausente o no positivo responde 400 en el POST. Un JSON con campos desconocidos responde 400. **Estado al 11 de diciembre:** realizado. Usa `decodificarItem`, un decodificador estricto propio con la misma semántica que `decodificarCuerpo`. `Nombre` y `Descripcion` son obligatorios.
- [ ] 2.B Pruebas de configuración (D9 y D12): `RegistroManual` y `RegistroCargueMasivo` se leen de `conf/app.conf`, que toma las variables `COTIZACIONES_REGISTRO_MANUAL` y `COTIZACIONES_REGISTRO_CARGUE_MASIVO`. Si la variable está vacía, se usan 1 y 2. Los valores de clasificación se leen de las variables `COTIZACIONES_TIPO_BIEN_SERVICIO_*`; si están vacías, se usan 8213, 8214 y 8215. Si un valor no es positivo, el arranque falla. **Estado al 11 de diciembre:** parcial. La parte de `tipo_registro` está realizada. La parte de clasificación está superada: no hay variables `COTIZACIONES_TIPO_BIEN_SERVICIO_*`.
- [x] 2.C Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado. Las pruebas de configuración de `tipo_registro` fallaron por aserción antes de implementar.
- [ ] 2.D Implementar `models/detalle_solicitud.go`, la validación en el service y la lectura de la configuración de D9 y D12. Agregar a `.env.example` las variables `COTIZACIONES_REGISTRO_MANUAL=1`, `COTIZACIONES_REGISTRO_CARGUE_MASIVO=2` (con el comentario `PROVISIONAL`), `COTIZACIONES_TIPO_BIEN_SERVICIO_BIEN=8213`, `COTIZACIONES_TIPO_BIEN_SERVICIO_SERVICIO=8214` y `COTIZACIONES_TIPO_BIEN_SERVICIO_MIXTA=8215`. Agregar a `conf/app.conf` las claves `RegistroManual`, `RegistroCargueMasivo`, `TipoBienServicioBien`, `TipoBienServicioServicio` y `TipoBienServicioMixta` con `${VAR}`. **Estado al 11 de diciembre:** parcial. Realizado: `models/detalle_solicitud.go`, la validación y las claves `RegistroManual` y `RegistroCargueMasivo`. Superado: las variables y claves `TipoBienServicio*`.
- [ ] 2.E Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** pendiente de la parte superada de 2.B y 2.D. La suite sí pasa.

## Grupo 3: consulta de ítems (GET)

- [x] 3.A Pruebas: la consulta devuelve los `hist_det` activos ligados a `{id}` por `rel` activo (D5). Sin ítems devuelve lista vacía. La consulta funciona para una versión que no es la vigente y no exige Borrador. Dos `rel` activos con el mismo identificador responden 409. Una versión que no existe responde 404. **Estado al 11 de diciembre:** realizado en `services/detalle_solicitud_listar_test.go`.
- [x] 3.B Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado.
- [x] 3.C Implementar `Listar`, el controlador `DetalleSolicitudController.GetAll` con `@router /solicitud/:id/detalle [get]`, y el registro en `routers/router.go` con `NSInclude`. **Estado al 11 de diciembre:** realizado.
- [x] 3.D Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** realizado.

## Grupo 4: registro o reemplazo de un ítem (POST)

- [x] 4.A Pruebas: el POST crea el `hist_det` con `registro_actual=true`, `tipo_registro` de `RegistroManual` y el `rel` hacia `{id}` (D1, pasos 2 y 3). Si la versión ya tiene un `rel` activo con el mismo `DetSolicitudCotizacionId`, el POST marca inactivo ese `rel` y no modifica el `hist_det` anterior (D1, paso 1). El mismo identificador en otra solicitud no provoca error (D6). Un estado distinto de Borrador responde 409. Un fallo al crear el `rel` responde 502. El POST sobre una modificación en Borrador se permite. **Estado al 11 de diciembre:** realizado en `services/detalle_solicitud_registro_test.go`.
- [x] 4.B Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado.
- [x] 4.C Implementar `Crear` y `DetalleSolicitudController.Post` con `@router /solicitud/:id/detalle [post]`. **Estado al 11 de diciembre:** realizado. Se envía `MstSolicitudCotizacionId` como objeto `{"Id"}`, porque la columna es `NOT NULL`.
- [x] 4.D Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** realizado.

## Grupo 5: actualización de un ítem (PUT, sin crear historial)

- [x] 5.A Pruebas: el PUT actualiza en el lugar el `hist_det` con `Id = {detalleId}` (D2). No crea ningún `hist_det` ni `rel`, y no marca inactivos otros registros. `tipo_registro` no cambia. Si el `hist_det` tiene otro `rel` activo de otra versión, responde 409 y no escribe. Sin Borrador responde 409 y no escribe. **Estado al 11 de diciembre:** realizado en `services/detalle_solicitud_edicion_test.go`.
- [x] 5.B Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado.
- [x] 5.C Implementar `Actualizar` y `DetalleSolicitudController.Put` con `@router /solicitud/:id/detalle/:detalleId [put]`. **Estado al 11 de diciembre:** realizado.
- [x] 5.D Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** realizado.

## Grupo 6: eliminación de un ítem (DELETE)

- [x] 6.A Pruebas: el DELETE marca inactivo el `rel` de `{id}` hacia `{detalleId}` (D3). Marca inactivo el `hist_det` solo si ningún otro `rel` activo lo usa. Un `{detalleId}` sin `rel` activo desde `{id}` responde 404 sin escribir. La consulta posterior no lo lista. Sin Borrador responde 409. **Estado al 11 de diciembre:** realizado en `services/detalle_solicitud_eliminar_test.go`.
- [x] 6.B Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado.
- [x] 6.C Implementar `Eliminar` y `DetalleSolicitudController.Delete` con `@router /solicitud/:id/detalle/:detalleId [delete]`. **Estado al 11 de diciembre:** realizado.
- [x] 6.D Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** realizado.

## Grupo 7: clasificación de la solicitud (tipo_bien_servicio_id)

- [x] 7.A Pruebas de D7: sin ítems activos, NULL; solo bien, valor de `TipoBienServicioBien`; solo servicio, valor de `TipoBienServicioServicio`; mezcla, valor de `TipoBienServicioMixta`. Con los valores por defecto, esos son 8213, 8214 y 8215. El PUT del `hist_mst` envía el objeto completo con el campo actualizado. Un fallo del PUT responde 502 después de las escrituras de ítems. La regla se aplica después de POST, PUT y DELETE. Un cambio de `FechaModificacion` entre la lectura y el PUT hace que el recálculo relea y reintente una vez; un segundo cambio responde 409 sin escribir (D13). Una versión nueva sin ítems queda en NULL (D14). **Estado al 11 de diciembre:** realizado en `services/clasificacion_test.go` y `services/clasificacion_recalculo_test.go`. Los valores se resuelven por código en Parámetros, no por variables de entorno (superado en la parte de configuración).
- [x] 7.B Ejecutar las pruebas. Confirmar que fallan. **Estado al 11 de diciembre:** realizado.
- [x] 7.C Implementar `recalcularClasificacion` y llamarla después de POST, PUT y DELETE. **Estado al 11 de diciembre:** realizado en `services/clasificacion.go`.
- [x] 7.D Ejecutar las pruebas y la suite. Pasan. **Estado al 11 de diciembre:** realizado.

## Grupo 8: documentación y verificación

- [x] 8.1 Anotaciones de Swagger en el controlador nuevo, con los códigos 400, 404, 409 y 502 de cada ruta. Documentar que `{id}` es `hist_mst_solicitud_cotizacion.id` y `{detalleId}` es `hist_det_solicitud_cotizacion.id`. **Estado al 11 de diciembre:** realizado en `controllers/detalle_solicitud.go`.
- [x] 8.2 Documentación en línea de cada función nueva, según la skill `inline-documentation`. **Estado al 11 de diciembre:** realizado.
- [x] 8.3 Suite completa: `go build ./...`, `go vet ./...` y `go test ./... -count=1` en `cotizaciones_mid`. Verificación: todo pasa, o cada fallo ajeno se informa por nombre. **Estado al 11 de diciembre:** realizado. Pasan `go vet ./...` y `go test -race ./...`.
- [x] 8.4 Verificación en vivo contra el CRUD local, en el puerto confirmado en 0.6, con datos propios. Casos: crear un ítem, editarlo sin crear historial, reemplazarlo con el mismo `DetSolicitudCotizacionId`, eliminarlo, consultar, cambiar la clasificación entre bien, servicio y mixta, probar 404 con un `hist_mst` inexistente, y probar la escritura sobre una modificación en Borrador. Verificación: los resultados se registran en `commentarios/verificacion/` con fecha nueva. **Estado al 11 de diciembre:** realizado. Registrado en `verificacion_10-12-2026.md` (partes 1 a 4) y en `verificacion_11-12-2026.md`, que cubre la escritura sobre una modificación en Borrador. El reintento de un POST con resultado desconocido no se reprodujo en vivo; lo cubren las pruebas con CRUD simulado.
- [x] 8.5 Restaurar los registros modificados durante la verificación y anotar cada restauración (regla de datos de `ENTRYPOINT.md`). **Estado al 11 de diciembre:** realizado. Cada restauración quedó registrada por id.

## Grupo 9: documentación de la issue

- [x] 9.1 Actualizar `docs/integracion-mid/README.md` con el estado de #93, el enlace a este plan y la base sobre #92. **Estado al 11 de diciembre:** realizado.
- [ ] 9.2 Actualizar `commentarios/` solo con un comentario nuevo. Los comentarios externos no se modifican. **Estado al 11 de diciembre:** pendiente. No se redactó comentario nuevo.

## Seguimiento de Git

- Crear commits, abrir el PR a `develop` o cambiar de rama requieren las dos confirmaciones separadas de `git-safety.md`. Kiro no ejecuta esos comandos sin ellas.
- Commit `2eb0043` con los grupos 6 a 8 del change (autor `MrPocketMonsters`, 10 de diciembre). Su origen no está confirmado. Los grupos 9 a 11 del change no tienen commit.
- #92 no está integrado en `develop`. El MF de #92 tiene la PR `gestion_cotizaciones_mf` #3. La PR del MID de #92 no se verificó en esta actualización.
- El grupo 0b corrige código de #92 dentro de la rama de #93. Si #92 se integra antes de terminar #93, la base se actualiza y se anota en `design.md`.

## Trabajo futuro (fuera de este plan)

- Límite de tiempo por llamada al CRUD, con su valor, alcance y efecto sobre escrituras con resultado desconocido. Ver `design.md`, "Trabajo futuro".
