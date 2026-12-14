# Resultado de decisión — Issue #86

## 1. Referencia del modelo

El modelo extendido de la Issue #73 define el campo:

`cotizaciones.decision_solicitante.resultado_id`

La referencia apunta a `parametros.parametro.id`.

La matriz de Cotizaciones relaciona este campo con el atributo de origen:

`respuesta_cotizacion_solicitant.resultado`

Esta correspondencia identifica el origen y destino técnico, pero no define por sí sola los valores del catálogo.

## 2. Evidencia funcional disponible

El análisis documentado de la Issue #18 identifica tres resultados de respuesta por proveedor:

- `APROBADO`
- `RECHAZADO`
- `RECOTIZAR`

Estos valores corresponden a resultados de respuesta del proveedor. La evidencia disponible no demuestra que sean los valores del catálogo requerido por `decision_solicitante.resultado_id`.

La matriz aporta Aprobado y Rechazado como ejemplos, pero no constituye una definición funcional aprobada ni una lista definitiva.

## 3. Evidencia del contrato Swagger

El contrato `cotizaciones_mid/docs/contratos/cotizaciones_crud/swagger.yml` define la entidad `models.DecisionSolicitante` con los siguientes atributos relevantes:

- `ResultadoId`: identificador entero del resultado.
- `RelSolicitudCotizacionProveedorId`: relación con `models.RelSolicitudCotizacionProveedor`.
- `MensajeAProveedor`: mensaje dirigido al proveedor.
- `Activo`: indicador de activación del registro.

La entidad relacionada `models.RelSolicitudCotizacionProveedor` contiene:

- `MstSolicitudCotizacionId`: relación con la solicitud de cotización.
- `ProveedorId`: identificador del proveedor.
- `NotificacionId`: relación con la notificación.

Esta estructura evidencia que la decisión está asociada a una relación entre solicitud de cotización y proveedor.

El contrato no documenta los códigos, descripciones ni reglas funcionales de los posibles resultados.

La búsqueda realizada en `cotizaciones_crud` y `agora_mid` no encontró una implementación Go ni una definición SQL de `DecisionSolicitante`. La evidencia localizada corresponde al contrato Swagger.

## 4. Distinción funcional

No se debe equiparar automáticamente `decision_solicitante.resultado_id` con `respuesta_cotizacion_solicitante.resultado`.

La Issue #18 identifica `APROBADO`, `RECHAZADO` y `RECOTIZAR` como resultados de respuesta del proveedor. No existe evidencia suficiente para trasladar esos valores al catálogo de resultados de decisión del solicitante.

## 5. Pendientes de validación

1. Confirmar el significado funcional de cada resultado de decisión.
2. Identificar los códigos y descripciones aprobados.
3. Confirmar si existe un catálogo institucional reutilizable.
4. Determinar si los resultados de respuesta del proveedor y los resultados de decisión comparten catálogo o son independientes.
5. Confirmar la implementación física de la entidad y su referencia a Parámetros.

## 6. Estado de los scripts

- `01_insert.sql`: plantilla pendiente de definición funcional e institucional.
- `02_rollback.sql`: pendiente de la implementación del INSERT.
- `03_verification.sql`: pendiente de definir los valores esperados.

No ejecutar estos archivos mientras permanezcan sin implementación.

## 7. Conclusión

La documentación disponible identifica la referencia técnica y algunos ejemplos, pero no permite establecer con seguridad los valores del catálogo de resultado de decisión.

La implementación SQL queda pendiente de confirmación funcional e institucional. No se deben insertar automáticamente `APROBADO`, `RECHAZADO` ni `RECOTIZAR` en este catálogo.
