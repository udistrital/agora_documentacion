# Estados del historial de solicitud — Issue #86

## 1. Referencia del modelo

El modelo extendido de la Issue #73 define el campo:

`cotizaciones.hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id`

La referencia apunta a `parametros.parametro.id`.

Esta relación identifica el destino técnico, pero no define por sí sola los valores del catálogo ni su semántica funcional.

## 2. Fuente funcional consultada

Se revisó la Issue #34, «Definición de reglas, estados, roles y permisos para el módulo de Cotizaciones».

En sus anexos se documentan los siguientes estados de solicitud:

- Borrador.
- Enviada a Proveedores.
- En Aprobación.
- Enviada a Proveedores con Modificaciones.
- En Evaluación de Ofertas.
- Adjudicada.
- Desierta.
- Cancelada.

También se documentan ocho estados de postulaciones ofertadas:

- Borrador.
- Enviada.
- Pendiente de Ajuste.
- Excluida.
- Aceptada.
- Rechazada.
- Declina.
- Vencida.

La Issue #34 incluye una matriz de transiciones con estado de origen, evento, estado de destino y responsable.

## 3. Evidencia del contrato Swagger

El contrato `cotizaciones_mid/docs/contratos/cotizaciones_crud/swagger.yml` define la entidad `models.HistMstSolicitudCotizacionEstadoHist` con los siguientes atributos:

- `EstadoHistId`: identificador entero del estado histórico.
- `HistMstSolicitudCotizacionId`: relación con `models.HistMstSolicitudCotizacion`.
- `Justificacion`: texto de justificación asociado al registro.
- `ResponsableTerceroId`: identificador del responsable.
- `Activo`: indicador de activación.
- `FechaCreacion` y `FechaModificacion`: fechas de auditoría.

El contrato también documenta operaciones CRUD para el recurso `hist_mst_solicitud_cotizacion_estado_hist`.

La estructura es consistente con el registro de un estado asociado al historial de una solicitud, acompañado de justificación y responsable. Sin embargo, el contrato no define los códigos, descripciones ni reglas funcionales de los valores de `EstadoHistId`.

La búsqueda realizada en los repositorios revisados localizó el recurso y el modelo en Swagger, pero no una implementación Go ni una definición SQL de la entidad.

## 4. Distinción funcional pendiente



Los estados anteriores describen los ciclos de vida de la solicitud y de las postulaciones.

No se encontró una definición explícita que establezca que estos valores constituyen el catálogo independiente requerido por `estado_hist_id`.

Por tanto, no se deben insertar automáticamente en este campo ni reutilizar sin confirmación los valores de `estado_id`.

## 5. Estado de los scripts

- `01_insert.sql`: pendiente de definición del catálogo y sus valores.
- `02_rollback.sql`: pendiente de la implementación del INSERT.
- `03_verification.sql`: pendiente de la definición del catálogo esperado.

No ejecutar estos archivos como scripts de inserción mientras permanezcan sin implementación.

## 6. Pendiente de definición funcional

Se requiere confirmar:

1. Qué representa funcionalmente `estado_hist_id`.
2. Si almacena el estado resultante de cada transición o si corresponde a otro catálogo.
3. Si reutiliza los estados de solicitud o requiere un catálogo independiente.
4. Cuáles son los códigos institucionales y sus descripciones.
5. Si existe un catálogo previo que deba reutilizarse.

## 7. Conclusión

La Issue #34 aporta evidencia funcional de los estados y transiciones de solicitudes y postulaciones. Sin embargo, no demuestra la equivalencia entre esos estados y el catálogo referenciado por `estado_hist_id`.

La implementación SQL queda pendiente de confirmación funcional e institucional.


## 8. Contraste con la implementación disponible

Se revisó el repositorio `cotizaciones_crud`:

- El único archivo SQL encontrado fue `database/agora_cotizaciones.sql`.
- En dicho archivo no se encontró la tabla `hist_mst_solicitud_cotizacion_estado_hist` ni referencias textuales a estructuras de historial de estados.
- La búsqueda en archivos Go, SQL y YAML tampoco encontró `HistMstSolicitudCotizacionEstadoHist`, `EstadoHistId` ni `estado_hist_id`.
- El contrato Swagger disponible en `cotizaciones_mid` sí documenta el recurso y sus atributos.

Esta diferencia evidencia que el contrato API no está respaldado por una definición SQL o un modelo Go local identificable en el repositorio revisado. No demuestra que la tabla no exista en otros componentes o ambientes.

La referencia de la matriz a `relacion_estado_solicitud_modif.estado_solicitud` se conserva como antecedente de migración del modelo anterior, pendiente de correspondencia con el modelo vigente.

## 9. Decisión para los scripts de Issue #86

No implementar INSERT ni ROLLBACK mientras no se confirme:

1. La existencia y definición física de la tabla actual.
2. La correspondencia entre la matriz antigua y el modelo vigente.
3. El significado funcional de `estado_hist_id`.
4. Los códigos y valores del catálogo.
5. Si debe reutilizarse un catálogo existente o crearse uno independiente.
