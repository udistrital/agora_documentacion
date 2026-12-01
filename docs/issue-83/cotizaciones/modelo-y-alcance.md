# Modelo CRUD de Cotizaciones y alcance de persistencia

## Fuente y estado

Rama de lectura del CRUD: `feature/78-nuevo-modelo` de `cotizaciones_crud`. Tiene el PR #4 abierto y no está integrada en `develop`.

La fuente revisada es el repositorio `cotizaciones_crud`, junto con
`cotizaciones_crud:database/agora_cotizaciones.dbml`,
`cotizaciones_crud:database/agora_cotizaciones.sql`,
`cotizaciones_crud:swagger/swagger.yml` y
`cotizaciones_crud:routers/router.go`.

El DBML declara 20 tablas del esquema `cotizaciones`, 122 campos y 21
referencias. La [issue #78](https://github.com/udistrital/agora_documentacion/issues/78)
es la issue más reciente de implementación del CRUD y sigue abierta. Sus
comentarios contienen decisiones funcionales y cambios posteriores que no se
deben deducir solo de las casillas de aceptación.

## Tablas por área funcional

| Área | Tablas |
|---|---|
| Solicitud y snapshot vigente | `mst_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion` |
| Ítems/versiones de solicitud | `hist_det_solicitud_cotizacion`, `rel_hist_mst_det_solicitud_cotizacion` |
| Estados e historial | `hist_mst_solicitud_cotizacion_estado_hist` |
| Pagos | `forma_pago` |
| Segmentación de proveedores | `solicitud_cotizacion_actividad_economica`, `solicitud_cotizacion_nucleo_basico` |
| Especificaciones y cargue | `solicitud_cotizacion_especificacion_tecnica`, `cargue_masivo` |
| Invitaciones y notificación | `rel_solicitud_cotizacion_proveedor`, `notificacion` |
| Cotización/oferta y versiones | `mst_cotizacion`, `hist_mst_cotizacion`, `hist_det_cotizacion`, `rel_hist_mst_det_cotizacion` |
| Foro | `solicitud_cotizacion_observacion_proveedor`, `solicitud_cotizacion_observacion_proveedor_respuesta` |
| Decisión y validación | `decision_solicitante`, `validacion_ordenador` |

## Campos funcionales clave

Todas estas tablas incluyen `id` serial y campos de auditoría comunes:
`activo`, `fecha_creacion`, `usuario_creacion_id`, `fecha_modificacion` y
`usuario_modificacion_id` (con la nulabilidad indicada en el DBML). La lista
siguiente resume los campos que determinan payloads y relaciones; no reemplaza
el DDL.

| Tabla | Campos funcionales relevantes |
|---|---|
| `mst_solicitud_cotizacion` | Raíz/ID y auditoría; el detalle mutable o versionado está en el histórico. |
| `hist_mst_solicitud_cotizacion` | Raíz, número/vigencia/consecutivo, fecha de procesamiento, estado, unidad ejecutora, tipo de necesidad, título, apertura/cierre, objetivo/requisitos/observaciones, ordenador, dependencias, responsable tercero, método/criterio de selección, medio de pago, plan de acción, número de necesidad, tipo de contrato y `registro_actual`. |
| `hist_det_solicitud_cotizacion` | IDs de detalle/solicitud, nombre/descripción, tipo de bien/servicio, unidad, cantidad, `registro_actual` y `tipo_registro`. |
| `rel_hist_mst_det_solicitud_cotizacion` | `maestro_id`, `detalle_id`; identifica qué detalles corresponden a cada snapshot. |
| `hist_mst_solicitud_cotizacion_estado_hist` | Responsable tercero, justificación, estado histórico y snapshot de solicitud. |
| `forma_pago` | Solicitud, tipo de forma de pago, condición y porcentaje. Su significado (plan de la solicitud o pagos registrados) está sin decidir; ver brecha 2. |
| `solicitud_cotizacion_actividad_economica` | Solicitud y `actividad_economica_id`. |
| `solicitud_cotizacion_nucleo_basico` | Solicitud y `nucleo_basico_id`. |
| `solicitud_cotizacion_especificacion_tecnica` | Solicitud y `enlace` UUID de documento. |
| `cargue_masivo` | Snapshot de solicitud, enlace de plantilla, tercero que carga, total/aceptados/rechazados y JSON `respuesta`. |
| `rel_solicitud_cotizacion_proveedor` | Solicitud, `proveedor_id` y `notificacion_id` opcional; puente de invitación/proveedor. |
| `notificacion` | Proveedor notificado, tercero notificador y estado de envío; no tiene vínculo directo obligatorio a una solicitud. |
| `mst_cotizacion` | Raíz de la oferta vinculada a `rel_solicitud_cotizacion_proveedor`. |
| `hist_mst_cotizacion` | Oferta, fecha de envío/vencimiento, descripción, información de entrega, descuentos, observaciones, UUID `soporte_cotizacion` y `registro_actual`. |
| `hist_det_cotizacion` | Oferta, detalle de solicitud, valor unitario, IVA, ficha técnica y `registro_actual`. |
| `rel_hist_mst_det_cotizacion` | `maestro_id`, `detalle_id`; composición de cada versión de oferta. |
| `solicitud_cotizacion_observacion_proveedor` | Relación invitación/proveedor, texto, indicador/fecha de visto por solicitante. |
| `solicitud_cotizacion_observacion_proveedor_respuesta` | Observación asociada y texto de respuesta. |
| `decision_solicitante` | Relación invitación/proveedor, mensaje al proveedor y `resultado_id`. |
| `validacion_ordenador` | Solicitud y observaciones de validación; auditoría para actor/fechas. |

`hist_det_cotizacion.valor_unitario` tiene precisión `numeric(20,7)`,
`iva` es `numeric(5,4)` y `forma_pago.porcentaje_pago` es `numeric(5,4)`;
no convertirlos a enteros ni redondearlos en la capa MID.

### Relaciones que condicionan la orquestación

- `mst_solicitud_cotizacion` es la raíz de la solicitud; los datos funcionales
  se guardan en `hist_mst_solicitud_cotizacion`. Los ítems históricos se
  asocian al snapshot mediante `rel_hist_mst_det_solicitud_cotizacion`.
- `mst_cotizacion` se relaciona con la invitación/proveedor;
  `hist_mst_cotizacion` y `hist_det_cotizacion` contienen las versiones de la
  oferta, vinculadas mediante `rel_hist_mst_det_cotizacion`.
- `decision_solicitante` se relaciona con
  `rel_solicitud_cotizacion_proveedor`; `validacion_ordenador` se relaciona
  con la solicitud. El cambio de estado debe conservarse en
  `hist_mst_solicitud_cotizacion_estado_hist`.
- Las observaciones del proveedor cuelgan de la relación invitación/proveedor;
  las respuestas se asocian a una observación.
- El cargue masivo guarda su respuesta como JSON y apunta a una versión
  histórica de solicitud, según el ajuste documentado en #73.

## Mapeo inicial operación → tablas

| Operación candidata | Lecturas/escrituras esperadas |
|---|---|
| Guardar borrador | Crear raíz de solicitud; escribir snapshot maestro y sus detalles; enlazar cada maestro/detalle; persistir pagos, segmentación y especificaciones. |
| Editar borrador | Leer estado y versión actual; actualizar borrador según regla aprobada sin perder campos omitidos. |
| Publicar | Leer borrador, requisitos y catálogos; validar dependencias; persistir estado/snapshot, invitaciones y notificaciones. |
| Consultar/listar | Leer maestro, snapshot vigente, detalles enlazados, pagos, segmentación, documentos, invitaciones e historial autorizado. |
| Registrar oferta | Verificar invitación y proveedor; crear/actualizar raíz de cotización, snapshot y detalles, con sus relaciones históricas. |
| Foro | Crear observación bajo la invitación/proveedor; crear respuesta bajo la observación; marcar visto cuando la regla lo indique. |
| Registrar decisión | Persistir decisión por invitación/proveedor, cambiar estado histórico y notificar según contrato. |
| Validar decisión | Leer asignación/estado; registrar validación y transición histórica; impedir doble resolución. |

Este mapeo es de análisis, no garantiza que todos los recursos soporten hoy
consultas expandidas o escrituras en cascada. El MID debe usar las rutas
expuestas por el CRUD y comprobar respuestas reales.

## Referencias a sistemas externos

El esquema contiene identificadores que apuntan a otros servicios o catálogos
sin una relación local garantizada: proveedor, tercero/responsable,
dependencias, estados, tipos, actividades y núcleos. El MID debe resolver o
validar esas referencias con su servicio propietario y conservar los IDs
retornados; no debe crear parámetros ni duplicar datos de terceros/proveedores.

Los documentos se representan mediante UUID/enlaces, no mediante binarios:
`hist_mst_cotizacion.soporte_cotizacion` y
`solicitud_cotizacion_especificacion_tecnica.enlace` requieren acordar el
servicio documental dueño y el contrato de referencias.

## Brechas y decisiones obligatorias antes de fijar endpoints

1. **Operaciones sin tabla dedicada identificada.** En el DBML no aparecen
   tablas `estudio_mercado`, `subsanacion` o `modificacion`. Las pantallas S-08,
   S-12 y S-13 existen en el cliente, pero el MID no debe prometer persistencia
   para esos flujos sin confirmar si quedan fuera de alcance, se representan
   con tablas existentes o requieren una evolución del CRUD.
2. **Semántica de `forma_pago`: cronología abierta.** La tabla tiene `mst_solicitud_cotizacion_id`, `tipo_forma_pago_id`, `condicion` y `porcentaje_pago`. Al final, los porcentajes suman 100 % (confirmado el 1 de diciembre). Falta decidir si el plan completo se registra desde el inicio (plan de la solicitud, según S-02 de #33, #44, #68, #73 y #84) o si cada pago se registra cuando ocurre (pagos 1:N, reunión de #78 del 28/11/2026). [#86](https://github.com/udistrital/agora_documentacion/issues/86) pide aprobación funcional de los pagos y sigue abierta. Esta historia no implementa ninguna de las dos reglas.
3. **Notificaciones.** El ajuste de [#73](https://github.com/udistrital/agora_documentacion/issues/73#issuecomment-7278525862)
   quitó el vínculo directo de `notificacion` a la solicitud para permitir
   notificaciones de otras entidades. Acordar cómo se correlacionarán las
   notificaciones de invitación, oferta, decisión y resultado.
4. **Auditoría.** Confirmado el 1 de diciembre: `UsuarioCreacionId` es nullable y mutable. La documentación de #78 que lo describe como obligatorio en el POST está desactualizada. Definir qué actor puede escribir cada campo de auditoría (la identidad del usuario sigue abierta).
5. **Histórico/versionado.** Confirmar qué operaciones crean un snapshot nuevo,
   cuáles modifican una versión en borrador y cómo se evita cambiar el
   histórico de una solicitud ya publicada.

Las rutas de `swagger/swagger.yml` son CRUD genéricos por recurso
(`/v1/<recurso>/` y `/v1/<recurso>/{id}`). No son por sí solas los nuevos
endpoints agregados del MID.
