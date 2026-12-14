# Verificación en vivo del registro de usuario de auditoría en ítems, 14 de diciembre de 2026

Registro de la validación en vivo del change `auditoria-usuario-items-solicitud` de `cotizaciones_mid`. La prueba se hizo contra la API del MID, con peticiones que replican el contrato de escritura de ítems. No incluye la interfaz del MF.

## Entorno

| Servicio | Puerto | Uso en la prueba |
|---|---|---|
| `cotizaciones_mid` (build del change) | 8184 | Instancia temporal, iniciada para esta prueba y detenida al terminar |
| `cotizaciones_mid` (proceso existente) | 8084 | No se usó ni se reemplazó. Corre un build anterior al change |
| `cotizaciones_crud` | 8085 | CRUD de la prueba, usado por la instancia temporal |
| Base `cotizaciones_db` | 5432 | Lectura de columnas de auditoría y restauración |
| Parámetros (host de pruebas del MID) | 8510 | Catálogo de unidades de medida y tipos. Respondió 200 |

Versión usada: 277 (maestro 1048), en estado `BORRADOR` (8194). Tenía cuatro ítems activos (104 a 107) y cuatro relaciones activas.

## Resultados

| Caso | Petición | Payload | Esperado | Obtenido |
|---|---|---|---|---|
| 1. Alta con usuario | `POST /v1/solicitud/277/detalle` | `{"DetSolicitudCotizacionId":9001,"UsuarioCreacionId":4417,"Nombre":"Prueba auditoria","Descripcion":"Validacion en vivo","TipoBienServicioId":8213,"UnidadMedidaId":77,"Cantidad":1.5}` | 201, ítem y relación con `usuario_creacion_id` 4417 | 201. Ítem 108 y relación 71 con `usuario_creacion_id` 4417 |
| 2. Edición con usuario | `PUT /v1/solicitud/277/detalle/108` | `{"UsuarioModificacionId":5531,"Nombre":"Prueba auditoria editada","Descripcion":"Validacion en vivo","TipoBienServicioId":8213,"UnidadMedidaId":77,"Cantidad":2}` | 200, `usuario_modificacion_id` 5531, creación sin cambios | 200. `usuario_modificacion_id` 5531 y `usuario_creacion_id` 4417 |
| 3. Alta sin usuario | `POST /v1/solicitud/277/detalle` | `{"DetSolicitudCotizacionId":9002,"Nombre":"Sin usuario","Descripcion":"Validacion en vivo","TipoBienServicioId":8213,"UnidadMedidaId":77,"Cantidad":1}` | 400 sin escribir | 400, "UsuarioCreacionId debe ser un entero positivo". Sin filas nuevas |
| 4. Alta con usuario 0 | `POST /v1/solicitud/277/detalle` | `{"DetSolicitudCotizacionId":9002,"Nombre":"Sin usuario","Descripcion":"Validacion en vivo","TipoBienServicioId":8213,"UnidadMedidaId":77,"Cantidad":1,"UsuarioCreacionId":0}` | 400 sin escribir | 400, mismo mensaje. Sin filas nuevas |
| 5. Edición sin usuario | `PUT /v1/solicitud/277/detalle/108` | `{"Nombre":"x","Descripcion":"y","TipoBienServicioId":8213,"UnidadMedidaId":77,"Cantidad":1}` | 400 sin escribir | 400, "UsuarioModificacionId debe ser un entero positivo". Sin filas nuevas |

Después de los casos 3 a 5, el máximo de `hist_det_solicitud_cotizacion` seguía en 108 y el máximo de `rel_hist_mst_det_solicitud_cotizacion` seguía en 71. Solo había una fila nueva por tabla, la del caso 1.

## Restauración

- Se borraron el ítem 108 y la relación 71 en una transacción.
- Se devolvió `fecha_modificacion` de la versión 277 a su valor anterior. El recálculo del MID la había actualizado.
- Comparación contra la copia tomada antes de la prueba: la versión 277, las relaciones 67 a 70 y los ítems 104 a 107 quedaron iguales.
- Las secuencias de `hist_det_solicitud_cotizacion` y de `rel_hist_mst_det_solicitud_cotizacion` avanzaron. Ese avance no se revierte.

## Pendiente

- Las inactivaciones por `DELETE` (baja de ítems y reemplazo de relaciones en el alta) siguen sin usuario. Es la brecha que queda pendiente por decisión.
