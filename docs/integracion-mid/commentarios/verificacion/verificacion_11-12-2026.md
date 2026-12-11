# Verificación final del change registro-items-solicitud (grupo 12), 11 de diciembre de 2026

Registro de la verificación final de #93: la suite de `cotizaciones_mid` (tarea 12.1) y la verificación en vivo de los endpoints de ítems (tarea 12.2) y la restauración de los registros (tarea 12.3).

## 12.1 Suite de cotizaciones_mid

Ejecutado en la rama `feature/issue-93/items-solicitud` con los cambios de los grupos 1 a 11 del change, sin caché (`-count=1`):

| Comando | Resultado |
|---|---|
| `go build ./...` | Pasa |
| `go vet ./...` | Pasa |
| `go test ./... -count=1` | Pasan `config`, `controllers` y `services`. Sin fallos ajenos |
| `gofmt -l .` | Sin salida |

## 12.2 Verificación en vivo

Se usó el CRUD local en `localhost:8085` y la base `cotizaciones_db` (esquema `cotizaciones`), con el MID compilado desde `cotizaciones_mid` en el puerto 8084. Línea base antes de empezar: 0 filas en las cinco tablas.

Cobertura, con los casos de la tarea 12.2:

| Caso de 12.2 | Dónde se verifica |
|---|---|
| Crear un ítem | A2, A3 (versión 260) y B1 (modificación 261). Respuestas en el registro |
| Editarlo sin crear historial | A5, B2. Foto de la base antes y después: sin filas nuevas |
| Reemplazarlo con el mismo `DetSolicitudCotizacionId` | A8. La relación anterior queda inactiva y el ítem nuevo se relaciona |
| Eliminarlo | A9, A10. Relación e ítem inactivos |
| Consultar | A1, A4, A12, B3 |
| Cambiar la clasificación entre bien, servicio y mixta | A4 (mixta, 8215), A6 (servicio, 8214), A7 (mixta), A9 (bien, 8213), A10 (NULL) |
| 404 con un `hist_mst` inexistente | A13 a A16 (GET, POST, PUT, DELETE). Sin cambios en la base |
| Escritura sobre una modificación en Borrador | B1 a B3. Versión 261 con `RegistroActual=false` y `EstadoId` 8194 |

Observaciones de la verificación:

- Tras el reemplazo (A8), el ítem anterior queda activo pero sin relación activa. Es el estado que prevé el diseño: el ítem queda oculto para las consultas y no afecta a la clasificación.
- La escritura sobre la modificación en Borrador recalcula la clasificación de la modificación (8213), y la versión vigente 260 no cambia.
- Los reintentos responden 404 y no escriben (A11, A16).

## 12.3 Restauración

Se borraron por id, en una transacción, los registros creados por la verificación: relaciones 43 a 46, ítems 80 a 83, versiones 260 y 261, estado 38 y maestro 1036. Conteos después: 0 filas en las cinco tablas, igual que la línea base.

La versión 261 no se modificó después de crearla: se creó en el CRUD como copia de la versión 260 con `RegistroActual=false` (paso P1, preparación).

## Registro de peticiones

### S0 Crear solicitud de prueba (versión V)
- Petición: `POST /solicitud`
- Cuerpo: `{"UsuarioCreacionId":1,"Vigencia":2026,"UnidadEjecutoraId":1,"Titulo":"Verificacion grupo 12","NumeroNecesidad":"NEC-2026-9004","OrdenadorGastoId":1}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Solicitud de cotización registrada en Borrador", "Data": {"Id": 260, "SolicitudId": 1036, "VersionId": 260, "EstadoId": 8194, "Estado": "BORRADOR", "Solicitud": {"Activo": true, "AnteriorId": null, "Consecutivo": null, "CriterioSeleccion": null, "DependenciaDestinoId": null, "DependenciaSolicitanteId": null, "EstadoId": 8194, "FechaApertura": null, "FechaCierre": null, "FechaCreacion": "2026-12-11T00:13:50.073592941-05:00", "FechaModificacion": "2026-12-11T00:13:50.07367681-05:00", "FechaProcesamiento": null, "Id": 260, "JustificacionSeleccion": null, "MedioPagoId": null, "MetodoSeleccionId": null, "MstSolicitudCotizacionId": {"Id": 1036}, "NumeroNecesidad": 9004, "NumeroSolicitud": null, "Objetivo": null, "Observaciones": null, "OrdenadorGastoId": 1, "PlanAccion": null, "PlazoEjecucion": null, "RegistroActual": true, "Requisitos": null, "ResponsableTerceroId": 1, "TipoBienServicioId": null, "TipoContratoId": null, "Titulo": "Verificacion grupo 12", "UnidadEjecutoraId": 1, "UsuarioCreacionId": 1, "UsuarioModificacionId": null, "Vigencia": 2026}}}`

### P1 Preparación (CRUD directo): modificación propuesta en Borrador (copia de la versión 260 con RegistroActual=false)
- Petición: `POST /v1/hist_mst_solicitud_cotizacion` (CRUD, no MID)
- Resultado: HTTP 201 | Id nuevo: 261 | RegistroActual: False | EstadoId: 8194

### A1 Listado de la versión 260 sin ítems
- Petición: `GET /solicitud/260/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": []}`

### A2 Registro ítem A (bien, DetSolicitudCotizacionId 7)
- Petición: `POST /solicitud/260/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel","Descripcion":"Carta 75 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":12.5}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 80, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel", "Descripcion": "Carta 75 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 12.5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### A3 Registro ítem B (servicio, DetSolicitudCotizacionId 8)
- Petición: `POST /solicitud/260/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":8,"Nombre":"Mantenimiento de equipos","Descripcion":"Servicio anual","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 81, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### A4 Listado tras registrar A y B
- Petición: `GET /solicitud/260/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 80, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel", "Descripcion": "Carta 75 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 12.5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}, {"Id": 81, "DetSolicitudCotizacionId": 8, "Nombre": "Mantenimiento de equipos", "Descripcion": "Servicio anual", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 1, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`

### A5 Edición de A sin cambio de tipo (sin historial nuevo)
- Petición: `PUT /solicitud/260/detalle/80`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 80, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### A6 Edición de A a servicio (recálculo)
- Petición: `PUT /solicitud/260/detalle/80`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8214,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 80, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8214, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### A7 Edición de A de vuelta a bien (recálculo a mixta)
- Petición: `PUT /solicitud/260/detalle/80`
- Cuerpo: `{"Nombre":"Resma de papel premium","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":20}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 80, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel premium", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 20, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### A8 Reemplazo: nuevo ítem con DetSolicitudCotizacionId 7
- Petición: `POST /solicitud/260/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":7,"Nombre":"Resma de papel reemplazo","Descripcion":"Carta 90 g","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":3}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 82, "DetSolicitudCotizacionId": 7, "Nombre": "Resma de papel reemplazo", "Descripcion": "Carta 90 g", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 3, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### A9 Retiro del ítem B (servicio)
- Petición: `DELETE /solicitud/260/detalle/81`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem retirado de la solicitud de cotización", "Data": null}`

### A10 Retiro del ítem nuevo (N=82): clasificación NULL
- Petición: `DELETE /solicitud/260/detalle/82`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem retirado de la solicitud de cotización", "Data": null}`

### A11 Reintento del retiro de N
- Petición: `DELETE /solicitud/260/detalle/82`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "El ítem no existe en la versión de la solicitud de cotización", "Data": null}`

### A12 Listado tras los retiros (sin ítems activos)
- Petición: `GET /solicitud/260/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": []}`

### A13 GET con versión inexistente
- Petición: `GET /solicitud/999999/detalle`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### A14 POST con versión inexistente
- Petición: `POST /solicitud/999999/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### A15 PUT con versión inexistente
- Petición: `PUT /solicitud/999999/detalle/80`
- Cuerpo: `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":1}`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### A16 DELETE con versión inexistente
- Petición: `DELETE /solicitud/999999/detalle/80`
- Resultado: HTTP 404
- Respuesta: `{"Success": false, "Status": "404", "Message": "La versión de la solicitud de cotización no existe", "Data": null}`

### B1 Registro de ítem C en la modificación en Borrador (261)
- Petición: `POST /solicitud/261/detalle`
- Cuerpo: `{"DetSolicitudCotizacionId":9,"Nombre":"Insumo de modificación","Descripcion":"Propuesta","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":2}`
- Resultado: HTTP 201
- Respuesta: `{"Success": true, "Status": "201", "Message": "Ítem registrado en la solicitud de cotización", "Data": {"Id": 83, "DetSolicitudCotizacionId": 9, "Nombre": "Insumo de modificación", "Descripcion": "Propuesta", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 2, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### B2 Edición de C en la modificación en Borrador (261)
- Petición: `PUT /solicitud/261/detalle/83`
- Cuerpo: `{"Nombre":"Insumo de modificación revisado","Descripcion":"Propuesta","TipoBienServicioId":8213,"UnidadMedidaId":8216,"Cantidad":5}`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítem actualizado en la solicitud de cotización", "Data": {"Id": 83, "DetSolicitudCotizacionId": 9, "Nombre": "Insumo de modificación revisado", "Descripcion": "Propuesta", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}}`

### B3 Listado de la modificación 261
- Petición: `GET /solicitud/261/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": [{"Id": 83, "DetSolicitudCotizacionId": 9, "Nombre": "Insumo de modificación revisado", "Descripcion": "Propuesta", "TipoBienServicioId": 8213, "UnidadMedidaId": 8216, "Cantidad": 5, "RegistroActual": true, "TipoRegistro": "1", "Activo": true}]}`

### B4 Listado de la versión vigente 260 (sin ítems activos, no cambió)
- Petición: `GET /solicitud/260/detalle`
- Resultado: HTTP 200
- Respuesta: `{"Success": true, "Status": "200", "Message": "Ítems activos de la solicitud de cotización", "Data": []}`

