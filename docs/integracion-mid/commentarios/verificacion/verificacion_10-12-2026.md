# Verificación de los grupos 1 y 2 de registro-items-solicitud, 10 de diciembre de 2026

Registro de la verificación de los grupos 1 y 2 del change `registro-items-solicitud` de `cotizaciones_mid`. Cubre la resolución de la clasificación por código (`TIP_NEC_COT`) y la carga de los valores provisionales de `tipo_registro`. Es un segundo intento: el primero no logró contactar Parámetros ni el CRUD local.

## Alcance

- Grupo 1: resolución de `BIEN`, `SERVICIO` y `BIENES_SERVICIOS` por código en Parámetros.
- Grupo 2: valores provisionales `RegistroManual` (1) y `RegistroCargueMasivo` (2), y validación de arranque.

Los grupos 1 y 2 no exponen endpoints. La verificación en vivo se limita a Parámetros y al arranque del proceso.

## Entorno

| Elemento | Estado |
|---|---|
| Parámetros de pruebas (`PARAMETROS_SERVICE`) | Responde. El puerto 8510 acepta conexiones. El primer intento había fallado por tiempo de espera, y en este intento respondió. |
| CRUD de cotizaciones local (`cotizaciones_crud`, puerto 8085 según su `.env`) | Levantado para esta verificación desde un binario compilado fuera del repositorio. Responde `GET /v1/hist_mst_solicitud_cotizacion/` con 200 y conecta a `cotizaciones_db`. Queda en ejecución. |
| Base `cotizaciones_db` | Acepta conexiones. Esquema `cotizaciones` presente. |
| Puerto 8082 (valor de `.env.example` del MID para el CRUD) | Sin proceso. El CRUD local está en 8085. Ver pendiente. |

## Consulta de catálogo en Parámetros

Lectura de `parametro` con filtro `TipoParametroId.CodigoAbreviacion:TIP_NEC_COT,Activo:true`:

| Id | Código | Nombre | Tipo |
|---:|---|---|---|
| 8213 | `BIEN` | Bien | `TIP_NEC_COT` (Id 223) |
| 8214 | `SERVICIO` | Servicio | `TIP_NEC_COT` (Id 223) |
| 8215 | `BIENES_SERVICIOS` | Bienes y servicios | `TIP_NEC_COT` (Id 223) |

Coincide con la issue #90 (comentario del 9 de diciembre).

## Resolvedor del MID contra Parámetros real

Prueba temporal de lectura, ejecutada una vez y eliminada después:

- `NewResolvedorClasificacion(NewParametroResolver()).Resolver(...)` devuelve `Bien=8213`, `Servicio=8214`, `Mixta=8215`.
- Resultado: PASS.

## Pruebas automatizadas

| Verificación | Resultado |
|---|---|
| Pruebas de resolución de clasificación (4) fallaron por aserción antes de implementar | Confirmado |
| Pruebas de resolución de clasificación pasan después de implementar | `go test ./services/... -count=1` en verde |
| Pruebas de configuración de registro (3) fallaron por aserción antes de implementar | Confirmado |
| Pruebas de configuración de registro pasan después de implementar | `go test ./config/... -count=1` en verde |
| Suite completa | `go build ./...`, `go vet ./...`, `gofmt -l` sin salida y `go test ./... -count=1` en verde |

## Arranque del proceso

| Escenario | Resultado |
|---|---|
| `COTIZACIONES_REGISTRO_MANUAL=0` | El proceso termina con código 1 y el mensaje `config: configuración RegistroManual: se esperaba un entero positivo, se obtuvo "0"`. No abre el puerto. |
| Sin variables de registro | El servidor queda en ejecución y escucha en el puerto de prueba 8099 (prueba cortada por `timeout` después de 6 segundos). |

## Pendiente

- El puerto del CRUD en `.env.example` del MID (8082) no coincide con el CRUD local (8085). Confirmar cuál debe usar el MID. Lo ve el grupo 12.
- Los grupos 3 en adelante no tienen verificación en vivo todavía. Se hará cuando existan endpoints.

## Datos

Solo hubo lecturas. No se modificaron registros del CRUD ni de la base, y no hubo restauraciones.


---

# Verificación en vivo de los grupos 6 a 8 de registro-items-solicitud, 10 de diciembre de 2026 (segunda parte)

Verificación en vivo de los endpoints de ítems implementados en los grupos 6 a 8 del change `registro-items-solicitud` de `cotizaciones_mid`: listado (`GET`), registro (`POST`) y la validación del cuerpo que comparten con el `PUT`. El `PUT` y el `DELETE` son de los grupos 9 y 10 y no se verificaron.

## Entorno

| Elemento | Estado |
|---|---|
| CRUD de cotizaciones | `localhost:8085`, responde. Las cinco tablas de la solicitud estaban vacías (`Total: 0`) antes de empezar. |
| Base | Contenedor `cotizaciones_db`, base `postgres`, esquema `cotizaciones`. Línea base: 0 filas en `mst_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion_estado_hist`, `hist_det_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion`. |
| Parámetros | `pruebasapi.intranetoas.udistrital.edu.co:8510`, responde. |
| MID | Binario compilado desde `cotizaciones_mid` (rama `feature/issue-93/items-solicitud`, con los cambios de los grupos 6 a 8 sin commitear), puerto 8084, con `COTIZACIONES_CRUD_SERVICE=http://localhost:8085/v1`. El `.env.example` del MID sigue en 8082, como se indica en Pendiente. |

## Datos de prueba

| Dato | Valor | Origen |
|---|---|---|
| Versión de la solicitud | `hist_mst_solicitud_cotizacion.id` 257, en Borrador (`EstadoId` 8194) | Creada con `POST /v1/solicitud` del MID |
| Maestro de la versión | `mst_solicitud_cotizacion.id` 1033 | Mismo `POST` |
| Estado Borrador | 8194 (`BORRADOR`, `EST_SOL_COT`) | Parámetros, consulta en vivo |
| Clasificación | `BIEN` 8213, `SERVICIO` 8214, `BIENES_SERVICIOS` 8215 (`TIP_NEC_COT`) | Parámetros, consulta en vivo |
| Unidad de medida | `UND` (Id 8216, "UNIDAD", activa) | Parámetros, consulta en vivo |

## Resultados

| Caso | Petición | Resultado | Lectura |
|---|---|---|---|
| L0 | `GET` listado sin ítems | 200, `Data: []` | Lista vacía, no `null` |
| L1, L2, L3 | `GET` con versión inexistente, `0` y `abc` | 404, 400, 400 | Como se diseñó |
| V1, V2 | `Nombre` ausente y con solo espacios | 400 `Nombre es obligatorio` | Regla nueva, sin consultar el CRUD |
| V12 | `Descripcion` ausente | 400 `Descripcion es obligatoria` | Regla nueva: el CRUD exige la columna no vacía |
| V3 | `TipoBienServicioId` 8215 | 400 | El tipo mixto no es de un ítem |
| V4 a V7 | Cantidad 0, `1.234`, `1000000000000`, `"5"` | 400 en los cuatro | Reglas de cantidad |
| V8 | `UnidadMedidaId` 999999999 | 400 | Parámetros no la encuentra |
| V9, V10 | `DetSolicitudCotizacionId` ausente; campo `Estado` | 400 en ambos | Cuerpo |
| V11 | `POST` a versión 999999 | 404 | Versión inexistente |
| H1 | Ítem A: bien, `DetSolicitudCotizacionId` 7, cantidad 12.5 | 201 (ítem 75), relación 37 activa, `tipo_bien_servicio_id` de la versión 8213 | Camino feliz |
| H2 | Listado tras H1 | 200 con el ítem 75 | Lista |
| H3 | Ítem B: servicio, `DetSolicitudCotizacionId` 8 | 201 (ítem 76), la versión pasa a 8215 (mixta) | Recálculo de la clasificación |
| H5 | Reemplazo: `DetSolicitudCotizacionId` 7 otra vez | 201 (ítem 77). Relación 37 inactiva, relación 39 activa. El ítem 75 no cambia | Reemplazo sin modificar el ítem anterior |
| H6 | Listado tras H5 | 200 con los ítems 76 y 77 | El reemplazado no aparece |
| F1 | `POST` con la versión en `EstadoId` 8195 (cambio temporal, ver Datos) | 409 `no está en estado Borrador`, sin escrituras | Escritura fuera de Borrador |
| F2 | Listado con la versión en 8195 | 200 | La lectura no exige Borrador |
| D1 | `POST` válido con Parámetros caído (instancia temporal) | 502 | Sin escrituras |
| D2 | `GET` listado con el CRUD caído (instancia temporal) | 502 | Como se diseñó |
| D3 | `POST` válido con el CRUD caído (instancia temporal) | 502 | Sin escrituras |

## Hallazgos y correcciones

1. **El `POST` no enviaba `MstSolicitudCotizacionId`.** La columna `hist_det.mst_solicitud_cotizacion_id` es `NOT NULL` y llave foránea. El CRUD respondió 400 (`The request contains an incorrect data type or an invalid parameter`), y el MID lo tradujo a 502. Las pruebas con CRUD simulado no lo detectaron, porque el simulado acepta cualquier cuerpo. Se corrigió: el `POST` envía `{"Id": <maestro>}`, la forma de objeto relacionado que usa el CRUD. La prueba del registro ahora exige esa forma.
2. **`Descripcion` es obligatoria en el CRUD.** Se declara como `NOT NULL` y el CRUD rechaza vacíos. El MID la valida ahora con la misma regla que `Nombre`. Esto cambia la decisión 4 del reporte anterior: `Nombre` y `Descripcion` son obligatorias.
3. **`tipo_registro` se envía como texto.** El CRUD declara la columna como `text`. Verificado en la base: `tipo_registro = '1'`. Cualquier cambio de tipo requiere ajustar el envío y el contrato con el MF. Queda documentado en el código y en `design.md` como riesgo conocido.
4. **Riesgo conocido (decisión 8).** Si el `POST` inactiva la relación anterior y después falla la creación del ítem nuevo, la versión queda sin ese ítem hasta un reintento. No se verificó en vivo porque no se provocó ese fallo. Queda aceptado por el usuario y documentado en `design.md`.

## Pendiente

- El `PUT` (grupo 9) y el `DELETE` (grupo 10) no están implementados. No se verificó la edición sin historial ni la eliminación.
- Una versión no vigente con `RegistroActual=false` en Borrador no se probó en vivo. Las pruebas unitarias sí la cubren.
- La cancelación de la petición del cliente durante una llamada al CRUD no se probó en vivo. Las pruebas unitarias sí la cubren.
- El `.env.example` del MID sigue con `COTIZACIONES_CRUD_SERVICE=http://localhost:8082/v1`. El CRUD local está en 8085. Pendiente de decisión.
- Quedan en la base secuencias avanzadas (ids de hist_det 75 a 77, relación 37 a 39, versión 257). Las filas se borraron; los ids no se reutilizan.

## Datos

- **Creados y restaurados.** La verificación creó un maestro (1033), una versión (257), su estado (35), tres ítems (75, 76, 77) y tres relaciones (37, 38, 39). Al terminar se borraron con `DELETE` por id, en una transacción. Conteos después de restaurar: 0 en las cinco tablas, igual que la línea base.
- **Modificado y restaurado.** La versión 257 cambió `EstadoId` de 8194 a 8195 con un `PUT` del CRUD para la prueba F1, y volvió a 8194 con un segundo `PUT`. Ambos son objetos completos. La fila se borró después, así que la restauración no deja rastro.
- **Ninguna escritura en el CRUD o la base fuera de estos registros.** Los casos D1 a D3 se ejecutaron con dependencias caídas y no escribieron.

## Registro de peticiones

Cada entrada muestra la petición, el cuerpo, el código HTTP y la respuesta tal como llegó. Las entradas de un intento fallido se conservan (H1, primer intento, 502 por el defecto 1).

### L0 Listado inicial de la versión 257 (sin ítems)
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": []}`

### L1 Versión inexistente en listado
- Petición: `GET /solicitud/999999/detalle`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### L2 Identificador no positivo
- Petición: `GET /solicitud/0/detalle`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "El identificador de la versión de la solicitud debe ser un entero positivo", "Data": null}`

### L3 Identificador no numérico
- Petición: `GET /solicitud/abc/detalle`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "El identificador de la versión de la solicitud debe ser un entero positivo", "Data": null}`

### V1 Nombre ausente (regla nueva)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Nombre es obligatorio", "Data": null}`

### V2 Nombre solo con espacios (regla nueva)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"   ","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Nombre es obligatorio", "Data": null}`

### V3 Tipo mixto (8215) no válido para un ítem
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8215,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "TipoBienServicioId debe ser el Id del tipo de bien o del tipo de servicio", "Data": null}`

### V4 Cantidad cero
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":0}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Cantidad debe ser mayor que cero, con hasta 12 dígitos enteros y 2 decimales", "Data": null}`

### V5 Cantidad con tres decimales
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1.234}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Cantidad debe ser mayor que cero, con hasta 12 dígitos enteros y 2 decimales", "Data": null}`

### V6 Cantidad con 13 dígitos enteros
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1000000000000}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Cantidad debe ser mayor que cero, con hasta 12 dígitos enteros y 2 decimales", "Data": null}`

### V7 Cantidad como texto
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":"5"}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Cantidad debe ser mayor que cero, con hasta 12 dígitos enteros y 2 decimales", "Data": null}`

### V8 Unidad inexistente en Parámetros
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":999999999,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "UnidadMedidaId debe ser una unidad de medida activa", "Data": null}`

### V9 DetSolicitudCotizacionId ausente
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "DetSolicitudCotizacionId debe ser un entero positivo", "Data": null}`

### V10 Campo desconocido
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1,"Estado":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "La petición no es un JSON válido o contiene campos no permitidos", "Data": null}`

### V11 Versión inexistente
- Petición: `POST /solicitud/999999/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### H1 Registro del ítem A (bien)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel","Descripcion":"Carta 75 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 502
- Respuesta: `{"Success": false, "Status": "502", "Message": "No fue posible registrar el ítem de la solicitud de cotización", "Data": null}`

### H2 Listado tras registrar A
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": []}`

## Reinicio del MID tras corregir MstSolicitudCotizacionId y Descripcion obligatoria
### V12 Descripcion ausente (regla nueva)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Descripcion es obligatoria", "Data": null}`

### H1 Registro del ítem A (bien)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel","Descripcion":"Carta 75 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 502
- Respuesta: `{"Success": false, "Status": "502", "Message": "No fue posible registrar el ítem de la solicitud de cotización", "Data": null}`

## Reinicio tras enviar MstSolicitudCotizacionId como objeto {Id}
### H1 Registro del ítem A (bien), reintento tras corrección
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel","Descripcion":"Carta 75 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 75, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel", "Descripcion": "Carta 75 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 12.5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### H2 Listado tras registrar A
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 75, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel", "Descripcion": "Carta 75 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 12.5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`

### H3 Registro del ítem B (servicio) con DetSolicitudCotizacionId 8
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":8,"Nombre":"Mantenimiento de equipos","Descripcion":"Servicio anual","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 76, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### H4 Clasificación esperada mixta tras B: revisión en listado
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 75, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel", "Descripcion": "Carta 75 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 12.5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}, {"Id": 76, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`

### H5 Reemplazo: nuevo ítem con DetSolicitudCotizacionId 7 (ya activo en la versión)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel reemplazo","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":3}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 77, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel reemplazo", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 3, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### H6 Listado tras reemplazo
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 76, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}, {"Id": 77, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel reemplazo", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 3, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`

antes EstadoId= 8194 RegistroActual= True
PUT CRUD success= True status= 200 EstadoId ahora= 8195
### F1 POST con la versión fuera de Borrador (EstadoId 8195 de prueba)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"Intento fuera de Borrador","Descripcion":"no debe escribirse","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 409
- Respuesta: `{"Success": false, "Status": "409", "Message": "La solicitud de cotización no está en estado Borrador", "Data": null}`

### F2 Listado con la versión fuera de Borrador (lectura permitida)
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 76, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}, {"Id": 77, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel reemplazo", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 3, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`

antes EstadoId= 8195
PUT CRUD success= True status= 200 EstadoId ahora= 8194
## Instancias temporales: Parámetros caído (8086) y CRUD caído (8087)
### D1 Parámetros caído: POST válido (puerto 8086)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 000
- Respuesta: ``

### D2 CRUD caído: listado (puerto 8087)
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 000
- Respuesta: ``

### D3 CRUD caído: POST válido (puerto 8087)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 000
- Respuesta: ``

## Instancias temporales: Parámetros caído (8086, CRUD sano) y CRUD caído (8087, Parámetros sanos)
### D1 Parámetros caído: POST válido (puerto 8086)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 502
- Respuesta: `{"Success": false, "Status": "502", "Message": "No fue posible consultar la clasificación de la solicitud en Parámetros", "Data": null}`

### D2 CRUD caído: listado (puerto 8087)
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 502
- Respuesta: `{"Success": false, "Status": "502", "Message": "No fue posible consultar la solicitud de cotización", "Data": null}`

### D3 CRUD caído: POST válido (puerto 8087)
- Petición: `POST /solicitud/257/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 502
- Respuesta: `{"Success": false, "Status": "502", "Message": "No fue posible consultar la solicitud de cotización", "Data": null}`

### E1 Listado final de la versión 257 antes de restaurar
- Petición: `GET /solicitud/257/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 76, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}, {"Id": 77, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel reemplazo", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 3, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`



---

# Verificación en vivo de los grupos 9 a 11 de registro-items-solicitud, 10 de diciembre de 2026 (tercera parte)

Verificación en vivo de la edición (`PUT /v1/solicitud/{id}/detalle/{detalleId}`), el retiro (`DELETE` de la misma ruta) y el comportamiento ante repetición de peticiones. Se ejecutó contra el MID compilado desde `cotizaciones_mid` (rama `feature/issue-93/items-solicitud`), puerto 8084, con el CRUD en `localhost:8085` y Parámetros de pruebas.

## Datos de prueba

| Dato | Valor |
|---|---|
| Versión 258 (maestro 1034), en Borrador | Ítems A (id 78, bien, `DetSolicitudCotizacionId` 7) y B (id 79, servicio, `DetSolicitudCotizacionId` 8) |
| Versión 259 (maestro 1035), en Borrador | Segunda versión. Se le enlazó el ítem A con una relación creada directamente en el CRUD (preparación, paso P1) |
| Unidad de medida | `UND` (8216) |

## Resultados

| Caso | Petición | Resultado | Lectura |
|---|---|---|---|
| U1 | `PUT` del ítem A sin cambiar el tipo | 200 | El ítem cambia en su lugar. No se crean filas. `tipo_registro` sigue en `"1"` |
| U2b | `PUT` del ítem A a servicio | 200. Versión 258: `tipo_bien_servicio_id` 8214 | Recálculo hacia servicio |
| U3b | `PUT` del ítem A de vuelta a bien | 200. Versión 258: 8215 | Recálculo hacia mixta |
| E1 | `PUT` a un ítem no relacionado con la versión | 404 | |
| E2 | `Nombre` vacío | 400 `Nombre es obligatorio` | Sin escrituras |
| E3 | `DetSolicitudCotizacionId` en el cuerpo del `PUT` | 400 | Campo no permitido en la edición |
| E4, E5, E6 | Versión `0`, ítem `abc`, versión inexistente | 400, 400, 404 | Identificadores y existencia |
| (base) | Foto antes y después de E1 a E6 | Sin cambios | Los errores no escriben |
| X1 | `PUT` del ítem A desde la versión 258, usado también por la 259 | 409 `relación activa con otra versión` | Sin escrituras |
| X2 | `DELETE` del ítem A desde la 258 (compartido) | 200. Relación 40 inactiva. Ítem 78 sigue activo. Versión 258 queda en servicio (8214) | Solo se borra la relación de la versión |
| X3 | Segundo `DELETE` del ítem A desde la 258 | 404 | Reintento: no encuentra relación activa |
| X4 | `PUT` del ítem A desde la 259 fuera de Borrador | 409 `no está en estado Borrador` | Ver Datos |
| X5 | `DELETE` del ítem A desde la 259 fuera de Borrador | 409 | Ver Datos |
| X6 | `DELETE` del último ítem B desde la 258 | 200. Relación 41 y ítem 79 inactivos. Versión 258 queda con NULL | El ítem se inactiva porque ninguna otra versión lo usa. Clasificación NULL sin ítems |
| X7 | Segundo `DELETE` del ítem B | 404 | Reintento |
| X8 | `PUT` del ítem B ya retirado | 404 | |
| X9 | `DELETE` con versión `0` | 400 | |

## Hallazgos

- Ningún defecto nuevo en estos grupos. Los casos de edición, retiro, ítem compartido y repetición se comportan como se diseñó.
- La edición conserva `tipo_registro` y `DetSolicitudCotizacionId`. Se confirmó en la base tras U1 a U3.

## Pendiente

- **Reintento de un `POST` cuyo resultado fue desconocido (11.1, primer caso).** No se reprodujo en vivo, porque requiere que el CRUD falle en el momento de escribir la relación. Lo cubren las pruebas con CRUD simulado y la mutación descrita en `tasks.md`.
- **Límite de tiempo por llamada al CRUD.** Sigue siendo trabajo futuro.

## Datos

- **Creados y restaurados.** Dos maestros (1034 y 1035), dos versiones (258 y 259), dos estados de versión (36 y 37), dos ítems (78 y 79) y tres relaciones (40, 41 y 42, esta última creada directamente en el CRUD para la prueba de ítem compartido). Se borraron por id en una transacción. Conteos después: 0 en las cinco tablas, igual que la línea base.
- **Modificado y restaurado.** `EstadoId` de la versión 259 pasó de 8194 a 8195 para X4 y X5, y volvió a 8194 antes de borrar la fila.

## Registro de peticiones

### S0 Crear solicitud de prueba (versión V)
- Petición: `POST /solicitud`
- Cuerpo: `{"UsuarioCreacionId":1,"Vigencia":2026,"UnidadEjecutoraId":1,"Titulo":"Verificacion grupos 9 a 11","NumeroNecesidad":"NEC-2026-9002","OrdenadorGastoId":1}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Solicitud de cotización registrada en Borrador", "Data": {"Id": 258, "SolicitudId": 1034, "VersionId": 258, "EstadoId": 8194, "Estado": "BORRADOR", "Solicitud": {"Activo": true, "AnteriorId": null, "Consecutivo": null, "CriterioSeleccion": null, "DependenciaDestinoId": null, "DependenciaSolicitanteId": null, "EstadoId": 8194, "FechaApertura": null, "FechaCierre": null, "FechaCreacion": "2026-12-10T23:56:18.969799403-05:00", "FechaModificacion": "2026-12-10T23:56:18.969866695-05:00", "FechaProcesamiento": null, "Id": 258, "JustificacionSeleccion": null, "MedioPagoId": null, "MetodoSeleccionId": null, "MstSolicitudCotizacionId": {"Id": 1034}, "NumeroNecesidad": 9002, "NumeroSolicitud": null, "Objetivo": null, "Observaciones": null, "OrdenadorGastoId": 1, "PlanAccion": null, "PlazoEjecucion": null, "RegistroActual": true, "Requisitos": null, "ResponsableTerceroId": 1, "TipoBienServicioId": null, "TipoContratoId": null, "Titulo": "Verificacion grupos 9 a 11", "UnidadEjecutoraId": 1, "UsuarioCreacionId": 1, "UsuarioModificacionId": null, "Vigencia": 2026}}}`

### R1 Registro ítem A (bien), DetSolicitudCotizacionId 7
- Petición: `POST /solicitud/258/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel","Descripcion":"Carta 75 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 78, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel", "Descripcion": "Carta 75 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 12.5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### R2 Registro ítem B (servicio), DetSolicitudCotizacionId 8
- Petición: `POST /solicitud/258/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":8,"Nombre":"Mantenimiento de equipos","Descripcion":"Servicio anual","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 79, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### U1 Edición del ítem A (78) sin cambiar el tipo
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 78, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### U2 Cambio del ítem A a servicio (8214): recálculo a servicio
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 78, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### U3 Cambio del ítem A de vuelta a bien (8213): recálculo a mixta
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 78, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### U2b Cambio del ítem A a servicio, comprobación de clasificación
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 78, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### U3b Ítem A de vuelta a bien
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 78, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### E1 Ítem 999999 no relacionado con la versión
- Petición: `PUT /solicitud/258/detalle/999999`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "El ítem no existe en la versión de la solicitud de cotización", "Data": null}`

### E2 Nombre vacío
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "Nombre es obligatorio", "Data": null}`

### E3 DetSolicitudCotizacionId en el PUT (campo no permitido)
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "La petición no es un JSON válido o contiene campos no permitidos", "Data": null}`

### E4 Identificador de versión 0
- Petición: `PUT /solicitud/0/detalle/78`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "El identificador de la versión de la solicitud debe ser un entero positivo", "Data": null}`

### E5 Identificador de ítem no numérico
- Petición: `PUT /solicitud/258/detalle/abc`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "El identificador del ítem debe ser un entero positivo", "Data": null}`

### E6 Versión inexistente
- Petición: `PUT /solicitud/999999/detalle/78`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### S1 Crear segunda solicitud de prueba (versión V2)
- Petición: `POST /solicitud`
- Cuerpo: `{"UsuarioCreacionId":1,"Vigencia":2026,"UnidadEjecutoraId":1,"Titulo":"Verificacion compartido","NumeroNecesidad":"NEC-2026-9003","OrdenadorGastoId":1}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Solicitud de cotización registrada en Borrador", "Data": {"Id": 259, "SolicitudId": 1035, "VersionId": 259, "EstadoId": 8194, "Estado": "BORRADOR", "Solicitud": {"Activo": true, "AnteriorId": null, "Consecutivo": null, "CriterioSeleccion": null, "DependenciaDestinoId": null, "DependenciaSolicitanteId": null, "EstadoId": 8194, "FechaApertura": null, "FechaCierre": null, "FechaCreacion": "2026-12-10T23:56:54.084120374-05:00", "FechaModificacion": "2026-12-10T23:56:54.084189461-05:00", "FechaProcesamiento": null, "Id": 259, "JustificacionSeleccion": null, "MedioPagoId": null, "MetodoSeleccionId": null, "MstSolicitudCotizacionId": {"Id": 1035}, "NumeroNecesidad": 9003, "NumeroSolicitud": null, "Objetivo": null, "Observaciones": null, "OrdenadorGastoId": 1, "PlanAccion": null, "PlazoEjecucion": null, "RegistroActual": true, "Requisitos": null, "ResponsableTerceroId": 1, "TipoBienServicioId": null, "TipoContratoId": null, "Titulo": "Verificacion compartido", "UnidadEjecutoraId": 1, "UsuarioCreacionId": 1, "UsuarioModificacionId": null, "Vigencia": 2026}}}`

### P1 Preparación (directa en el CRUD): relación del ítem 78 con la versión 259
- Petición: `POST /v1/rel_hist_mst_det_solicitud_cotizacion` (CRUD, no MID)
- Cuerpo: `{"MaestroId":{"Id":259},"DetalleId":{"Id":78},"Activo":true}`
- Resultado: HTTP 201
- Respuesta: `{"Data": {"Id": 42, "MaestroId": {"Id": 259, "MstSolicitudCotizacionId": null, "NumeroSolicitud": null, "Vigencia": null, "Consecutivo": null, "FechaProcesamiento": null, "EstadoId": 0, "UnidadEjecutoraId": null, "TipoBienServicioId": null, "Titulo": null, "FechaApertura": null, "FechaCierre": null,`

### X1 PUT del ítem A (78) desde la versión 258, usado también por la 259
- Petición: `PUT /solicitud/258/detalle/78`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 409
- Respuesta: `{"Success": false, "Status": "409", "Message": "El ítem tiene una relación activa con otra versión de la solicitud; para registrar un ítem nuevo use POST", "Data": null}`

### X2 DELETE del ítem A desde la versión 258 (compartido)
- Petición: `DELETE /solicitud/258/detalle/78`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem retirado de la solicitud de cotización", "Data": null}`

### X3 DELETE repetido del ítem A desde la versión 258 (reintento)
- Petición: `DELETE /solicitud/258/detalle/78`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "El ítem no existe en la versión de la solicitud de cotización", "Data": null}`

versión 259: EstadoId 8194 -> 8195 (CRUD status 200)
## Modificación temporal de EstadoId de la versión 259 a 8195 (CRUD)
### X4 PUT del ítem A desde la versión 259 fuera de Borrador
- Petición: `PUT /solicitud/259/detalle/78`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 409
- Respuesta: `{"Success": false, "Status": "409", "Message": "La solicitud de cotización no está en estado Borrador", "Data": null}`

### X5 DELETE del ítem A desde la versión 259 fuera de Borrador
- Petición: `DELETE /solicitud/259/detalle/78`
- Resultado: HTTP 409
- Respuesta: `{"Success": false, "Status": "409", "Message": "La solicitud de cotización no está en estado Borrador", "Data": null}`

versión 259: EstadoId 8195 -> 8194 (CRUD status 200)
## Restauración de EstadoId de la versión 259 a 8194 (CRUD)
### X6 DELETE del último ítem B (79) desde la versión 258
- Petición: `DELETE /solicitud/258/detalle/79`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem retirado de la solicitud de cotización", "Data": null}`

### X7 DELETE repetido del ítem B (79) (reintento)
- Petición: `DELETE /solicitud/258/detalle/79`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "El ítem no existe en la versión de la solicitud de cotización", "Data": null}`

### X8 PUT del ítem B (79) ya retirado
- Petición: `PUT /solicitud/258/detalle/79`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "El ítem no existe en la versión de la solicitud de cotización", "Data": null}`

### X9 DELETE con identificador de versión 0
- Petición: `DELETE /solicitud/0/detalle/79`
- Resultado: HTTP 400
- Respuesta: `{"Success": false, "Status": "400", "Message": "El identificador de la versión de la solicitud debe ser un entero positivo", "Data": null}`

