# Modelo CRUD de Cotizaciones y alcance de persistencia

## Fuente y estado

Fuente del CRUD: `cotizaciones_crud:database/agora_cotizaciones.dbml`. Las cifras de este documento corresponden a esa versión, verificada el 19 de diciembre. Los cambios de estado de cotización (issue #124, commit `a65bd66`) forman parte de esa versión: `hist_mst_cotizacion.estado_id` y `hist_mst_cotizacion_estado_hist`.

La fuente revisada es el repositorio `cotizaciones_crud`, junto con
`cotizaciones_crud:database/agora_cotizaciones.dbml`,
`cotizaciones_crud:database/agora_cotizaciones.sql`,
`cotizaciones_crud:swagger/swagger.yml` y
`cotizaciones_crud:routers/router.go`.

El DBML declara 24 tablas del esquema `cotizaciones`, 143 campos y 30
referencias (antes del 19 de diciembre: 20 tablas, 122 campos y 21 referencias). La [issue #78](https://github.com/udistrital/agora_documentacion/issues/78)
es la issue más reciente de implementación del CRUD y sigue abierta. Sus
comentarios contienen decisiones funcionales y cambios posteriores que no se
deben deducir solo de las casillas de aceptación.

## Tablas por área funcional

| Área | Tablas |
|---|---|
| Solicitud y snapshot vigente | `mst_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion` |
| Ítems/versiones de solicitud | `hist_det_solicitud_cotizacion`, `rel_hist_mst_det_solicitud_cotizacion` |
| Estados e historial | `hist_mst_solicitud_cotizacion_estado_hist`, `hist_mst_cotizacion_estado_hist` |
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
| `forma_pago` | Solicitud, tipo de forma de pago, condición y porcentaje. Es el plan de la solicitud, registrado completo desde el inicio, con validación de 100 % (decisión del 2 de diciembre); ver brecha 2. |
| `solicitud_cotizacion_actividad_economica` | Solicitud y `actividad_economica_id`. |
| `solicitud_cotizacion_nucleo_basico` | Solicitud y `nucleo_basico_id`. |
| `solicitud_cotizacion_especificacion_tecnica` | Solicitud y `enlace` UUID de documento. |
| `cargue_masivo` | Snapshot de solicitud, enlace de plantilla, tercero que carga, total/aceptados/rechazados y JSON `respuesta`. El MID lo escribe una sola vez al terminar el lote, sin estado intermedio. `respuesta` guarda números de fila, identificadores de los ítems creados y errores por fila (procesamiento local, decisión del 16 de diciembre). |
| `rel_solicitud_cotizacion_proveedor` | Solicitud, `proveedor_id` y `notificacion_id` opcional; puente de invitación/proveedor. |
| `notificacion` | Proveedor notificado, tercero notificador y estado de envío; no tiene vínculo directo obligatorio a una solicitud. |
| `mst_cotizacion` | Raíz de la oferta vinculada a `rel_solicitud_cotizacion_proveedor`. |
| `hist_mst_cotizacion` | Oferta, estado (`estado_id`, `NOT NULL`, catálogo externo), fecha de envío/vencimiento, descripción, información de entrega, descuentos, observaciones, UUID `soporte_cotizacion` y `registro_actual`. |
| `hist_mst_cotizacion_estado_hist` | Cotización histórica (`hist_mst_cotizacion_id`, `NOT NULL`, única llave foránea de la tabla), responsable tercero, justificación y estado histórico (`estado_hist_id`, `NOT NULL`). Auditoría estándar. |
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

- Oferente: el proveedor se convierte en oferente cuando presenta una cotización asociada a una solicitud con la que se le relacionó (confirmado el 19 de diciembre). `hist_mst_cotizacion_estado_hist` registra los estados de esa cotización, es decir, los estados del oferente.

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

`hist_mst_cotizacion.estado_id` es `NOT NULL` y no tiene llave foránea en el esquema. Es un catálogo externo que valida el middleware, así que el CRUD no valida sus valores (decisión del 19 de diciembre, issue #124).

Los documentos se representan mediante UUID/enlaces, no mediante binarios.
Decisión de la reunión del 2 de diciembre (cambio de CRUD acordado, pendiente de
implementar): se crea una tabla `documento` a la que se mueven todos los
enlaces/UUID, y una tabla de rompimiento relaciona solicitudes/cotizaciones con
`documento`. Los metadatos de cada documento viven en el servicio externo
`gestor_documental`, dueño del UUID. Esto reemplaza el almacenamiento de enlaces
en `solicitud_cotizacion_especificacion_tecnica` y en
`hist_mst_cotizacion.soporte_cotizacion`.

Además, se añade una tabla `documentos_requeridos` asociada a
`mst_solicitud_cotizacion`, con una bandera que distingue documento obligatorio de
complementario y una descripción (cambio de CRUD acordado, pendiente). Describe los
documentos que exige una solicitud; no almacena archivos ni UUID.

## Brechas y decisiones obligatorias antes de fijar endpoints

1. **Operaciones sin tabla dedicada identificada.** En el DBML no aparecen
   tablas `estudio_mercado`, `subsanacion` o `modificacion`. Las pantallas S-08,
   S-12 y S-13 existen en el cliente, pero el MID no debe prometer persistencia
   para esos flujos sin confirmar si quedan fuera de alcance, se representan
   con tablas existentes o requieren una evolución del CRUD.
2. **Semántica de `forma_pago`: resuelta (2 de diciembre).** La tabla tiene `mst_solicitud_cotizacion_id`, `tipo_forma_pago_id`, `condicion` y `porcentaje_pago`. El plan de pagos se registra completo desde el inicio (plan de la solicitud), con validación de que los porcentajes sumen 100 %. Se descarta la variante de pagos registrados 1:N conforme ocurren.
3. **Notificaciones.** El ajuste de [#73](https://github.com/udistrital/agora_documentacion/issues/73#issuecomment-7278525862)
   quitó el vínculo directo de `notificacion` a la solicitud para permitir
   notificaciones de otras entidades. Acordar cómo se correlacionarán las
   notificaciones de invitación, oferta, decisión y resultado.
4. **Auditoría: resuelta (2 de diciembre).** `UsuarioCreacionId` es nullable. Desde el 4 de diciembre, el PUT lo asigna solo cuando el registro no tiene valor. La identidad del usuario está en la raíz de la solicitud como `TerceroId`; el MF la incluye en el cuerpo y el MID la usa como actor de auditoría. La documentación de #78 que describe `UsuarioCreacionId` como obligatorio en el POST está desactualizada.
5. **Histórico/versionado: resuelto (2 de diciembre), con cambios de CRUD acordados.** Todos los campos de `hist_mst_solicitud_cotizacion` pasan a nullable, excepto `estado`, que sigue `NOT NULL` y la creación inicia en Borrador (cambio de CRUD acordado, pendiente). Una versión se modifica con `PUT` hasta que cambie de estado; el id de la versión viaja en el cuerpo. El histórico `mst` tendrá un campo autorreferencial a la versión sobre la que se escribe (cambio de CRUD acordado, pendiente). `hist_det_solicitud_cotizacion` no se origina antes que `hist_mst_solicitud_cotizacion`: el MID garantiza el maestro antes de postear los detalles.

Las rutas de `swagger/swagger.yml` son CRUD genéricos por recurso
(`/v1/<recurso>/` y `/v1/<recurso>/{id}`). No son por sí solas los nuevos
endpoints agregados del MID.

## Comportamiento verificado del CRUD (2 de diciembre)

Resumen de las pruebas contra el CRUD local. El detalle y los casos están en `historia_1/spec_study.md`, sección 9.

- `PUT` reemplaza el registro completo. Un campo opcional omitido queda en `NULL`.
- No existe `PATCH`.
- `GET` del listado: filtro exacto con `query=Campo:valor`; texto parcial con `Campo__icontains:valor`; `sortby`, `order`, `limit`, `offset` y `Total`.
- Campo de filtro inexistente: `500` (2 de diciembre). Id inexistente en `GET`: `404`. Cuerpo inválido: `400`.

*Actualización del 4 de diciembre (cambio pendiente de despliegue):*

- Campo de filtro inexistente: `400` en JSON.
- `Id__in:1|2` y `Campo__icontains:a|b` aceptan varios valores; `\|` es un `|` literal.
- `limit` no entero o negativo, y `offset` negativo, responden `400`. `limit=0` significa sin límite.
- `UsuarioCreacionId` no cambia por PUT cuando ya tiene valor.

Detalle en `commentarios/verificacion/verificacion_04-12-2026.md`, sección 7.

## Comportamiento verificado de los estados de cotización (19 de diciembre)

- `POST` y `PUT` de `hist_mst_cotizacion` sin `estado_id`, o con `null`, responden `400`. Con `estado_id`, el valor se guarda y el `PUT` lo actualiza.
- `hist_mst_cotizacion_estado_hist` tiene CRUD completo. Un `hist_mst_cotizacion_id` inexistente responde `400`.

Detalle en `commentarios/verificacion/verificacion_19-12-2026-01.md`.

## Comportamiento del CRUD para modificaciones (21 de diciembre)

Verificado en el código de `cotizaciones_crud` (`develop` y la rama actual):

- `POST` de `hist_mst_solicitud_cotizacion` asigna `Activo=true` sin leer el campo del cuerpo (`controllers/hist_mst_solicitud_cotizacion.go`, línea 54). No es posible crear una versión inactiva.
- El borrado lógico de `hist_mst_solicitud_cotizacion` asigna `Activo=false` y actualiza la fila (línea 268). Es la única forma de inactivar una versión creada.
- `hist_mst_solicitud_cotizacion` tiene `registro_actual` y `anterior_id`, con llave foránea a sí misma. El cambio de OpenSpec de la issue 107 usa ambos para la versión de modificación.
- `hist_det_solicitud_cotizacion` tiene `registro_actual` y `tipo_registro`, pero no tiene `anterior_id`. La copia de un ítem compartido no necesita vínculo con su origen, porque la relación con la versión la identifica.

Con estos hechos, la issue 107 no requiere cambios en el esquema del CRUD. El diseño, las specs y las tareas están archivados en `cotizaciones_mid:openspec/changes/archive/2026-12-21-crear-modificacion-solicitud/`, y las specs principales quedaron sincronizadas en `cotizaciones_mid:openspec/specs/modificacion-solicitud-cotizacion/`, `cotizaciones_mid:openspec/specs/items-solicitud-cotizacion/` y `cotizaciones_mid:openspec/specs/cargue-masivo-items-solicitud/`.
