# Cotizaciones MID: plan de conocimiento

Fecha de corte de la revisión: **30 de noviembre de 2026**.

El objetivo de este documento es preparar el inventario y los contratos de los
nuevos endpoints de Cotizaciones. Se revisaron las issues y sus comentarios
recientes; los comentarios de implementación y las fuentes de código se
consideran evidencia más fuerte que el estado de una casilla o de la issue.

**Destino de trabajo:** el MID objetivo es el repositorio
[`agora_mid`](https://github.com/udistrital/agora_mid). Toda la lógica de Cotizaciones vive en ese repositorio
(decisión posterior a #49 y a `cotizaciones_mid`). La [issue #83](https://github.com/udistrital/agora_documentacion/issues/83)
todavía dice que debe confirmarse el repositorio y debe actualizarse para
reflejar esta decisión.

**Convención de referencias.** Las rutas de código se escriben como `repositorio:ruta`.
El repositorio es `https://github.com/udistrital/<repositorio>` y la ruta es relativa a su raíz.
Por ejemplo, `agora_mid:openspec/specs/registro-proveedor-natural/spec.md`. Cuando la rama importa,
se indica junto a la referencia. Este documento no usa rutas del disco local.

## Resumen ejecutivo para quien retome el trabajo

El cliente ya tiene la mayor parte de los recorridos de Cotizaciones, pero los
comentarios de entrega dicen que operan con servicios/datos simulados. El
trabajo del MID es convertir esos recorridos en operaciones de negocio que
orquesten el CRUD y las dependencias externas; no consiste en crear un endpoint
por cada pantalla.

La primera fase documentada en [#49](https://github.com/udistrital/agora_documentacion/issues/49)
se centra en crear/actualizar borradores, leer/listar solicitudes, sugerir
proveedores y publicar/enviar invitaciones. Es una issue antigua: sigue abierta por un
error administrativo y su cuerpo menciona `cotizaciones_mid`, que ya no es el destino.
Sus comentarios más tardíos no
demuestran que el flujo E2E de Cotizaciones esté terminado: el
[comentario #6563657020](https://github.com/udistrital/agora_documentacion/issues/49#issuecomment-6563657020)
deja esa integración para otro sprint. La [#83](https://github.com/udistrital/agora_documentacion/issues/83)
es el siguiente alcance de orquestación, pero su inventario todavía debe
aprobarse.

El modelo físico revisado tiene 20 tablas de Cotizaciones, 122 campos y 21
referencias. Cubre solicitud/versiones, ítems, invitaciones, ofertas,
observaciones, decisiones y validación. No se encontraron tablas dedicadas a
estudios de mercado, subsanaciones o modificaciones completas. Antes de
planear esos endpoints, debe decidirse con el equipo si quedan fuera, se
representan en otro servicio o requieren ampliar el CRUD.

### Situación de las issues de interfaz

| Issue | Estado de GitHub | Evidencia útil en comentarios |
|---|---|---|
| [#33](https://github.com/udistrital/agora_documentacion/issues/33) | Cerrada | Mockups para S/P/O y propuesta de estructura. |
| [#44](https://github.com/udistrital/agora_documentacion/issues/44) | Cerrada | Primer flujo solicitante; capa mock reemplazable. |
| [#51](https://github.com/udistrital/agora_documentacion/issues/51) | Abierta | [Comentario de cierre](https://github.com/udistrital/agora_documentacion/issues/51#issuecomment-6512465917) reporta S-04–S-06, S-08, P-01–P-04 con datos mock. |
| [#56](https://github.com/udistrital/agora_documentacion/issues/56) | Abierta | [Comentario de cierre](https://github.com/udistrital/agora_documentacion/issues/56#issuecomment-6687630314) reporta S-07/S-09/S-10, todavía con datos simulados. |
| [#62](https://github.com/udistrital/agora_documentacion/issues/62) | Cerrada | [Entrega](https://github.com/udistrital/agora_documentacion/issues/62#issuecomment-6842688240) cubre S-11–S-13 y P-05–P-08; comentario indica integración de cambios. |
| [#74](https://github.com/udistrital/agora_documentacion/issues/74) | Cerrada | [Cierre](https://github.com/udistrital/agora_documentacion/issues/74#issuecomment-6997133307) reporta O-01–O-04 con mocks y deja pendiente reemplazarlos por servicios reales. |

Estos estados son contexto, no verificación de contratos. Para detalles por
pantalla y los criterios que todavía requieren definición, consultar el plan
de endpoints.

### Estado de integración en el MF de Cotizaciones

- [`SolicitudesService`](https://github.com/udistrital/gestion_proveedores_cotizaciones_mf) (`gestion_proveedores_cotizaciones_mf:src/app/modules/cotizaciones/services/solicitudes.service.ts`)
  es una abstracción cuya documentación dice que el módulo está enlazado a una
  implementación simulada y que se reemplazaría por `SolicitudesServiceHttp`
  cuando exista el backend.
- Las llamadas HTTP de Cotizaciones encontradas en el MF consultan
  dependencias de OIKOS
  (`gestion_proveedores_cotizaciones_mf:src/app/modules/cotizaciones/services/dependencias.service.ts`)
  y festivos de la API pública Nager.Date
  (`gestion_proveedores_cotizaciones_mf:src/app/modules/cotizaciones/services/calendario.service.ts`).
  No se encontró una llamada a un endpoint de negocio del MID de Cotizaciones.
- Además, el cruce de SICAPITAL en `sicapital.service.ts` es simulado y no hace llamadas HTTP.
  Decisión del 1 de diciembre: lo lee el MF y entrega los datos al MID. Ver
  [historia 1](historia_1/payloads.md).
- El último comentario de [#50](https://github.com/udistrital/agora_documentacion/issues/50#issuecomment-6593817423)
  reporta consumo de Parámetros y Terceros en el PR
  [`gestion_personas_mf#24`](https://github.com/udistrital/gestion_personas_mf/pull/24),
  ya mezclado. Ese repositorio se fusionó en `gestion_proveedores_cotizaciones_mf`.
  El cableado con el MID de Cotizaciones sigue pendiente según el mismo comentario.

### Decisiones que el siguiente agente debe preservar

- Los formularios describen requisitos de negocio; no equivalen a rutas HTTP.
- La capa del cliente fue diseñada para ser intercambiable entre mocks y
  servicios reales. El MID debe concentrar composición, validación y cambios
  de estado.
- El CRUD expone recursos genéricos; la API MID debe presentar operaciones de
  negocio y no obligar al cliente a escribir tablas una por una.
- El snapshot histórico es central para conservar versiones de solicitudes y
  ofertas; no actualizar filas históricas como si fueran borradores vigentes.
- Subsanaciones, estudios de mercado y modificaciones completas no tienen
  tablas dedicadas en el DBML revisado: resolver la persistencia antes de
  incluirlas en un contrato.
- Los reportes E2E de proveedores son un patrón, no prueba de que los flujos
  E2E de Cotizaciones estén implementados.

## Decisiones de planeación (30/11/2026)

- **Rama base descartada:** `base_engine/*` de `agora_mid` es trabajo desechado. No se usa como fuente ni como base.
- **Fuente del CRUD:** `feature/78-nuevo-modelo` de `cotizaciones_crud`. Tiene PR abierto y no está integrada en `develop`.
- **Rama de referencia para `agora_mid`:** `feature/issue-79/implementacion-endpoints-registro-proveedores`.
  Tiene PR #7 abierto y no está en `develop`. La rama `feature/issue-67/integracion-mid-agora`
  pertenece a `gestion_proveedores_cotizaciones_mf` (el MF), no a `agora_mid`.
- **Repositorios fusionados:** `gestion_personas_mf` y `gestion_proveedores_cotizaciones_mf`
  se fusionaron en `gestion_proveedores_cotizaciones_mf`. Ese es el MF de Cotizaciones.
- **Rutas del MID:** se usa el plural `/v1/proveedores/...`. La forma singular
  `/v1/proveedor/consulta` no existe en el router de `agora_mid` y el cliente del MF la llama
  igualmente. Ver [registro de proveedores](registro-proveedores/avances-y-lecciones.md).
- **`forma_pago`:** sin decidir. Hay dos lecturas en las issues. Una es un plan de la solicitud cuyos
  porcentajes suman exactamente 100 %, como el paso 4 de S-02 en [#33](https://github.com/udistrital/agora_documentacion/issues/33),
  la validación implementada en el MF y #68, #73 y #84. La otra son pagos registrados a proveedores,
  1:N, según la reunión de [#78](https://github.com/udistrital/agora_documentacion/issues/78) del
  28/11/2026. [#86](https://github.com/udistrital/agora_documentacion/issues/86) pide aprobación
  funcional y sigue abierta. La primera historia no implementa ninguna de las dos reglas.
- **Lectura de catálogos y necesidades:** la hace el MF (decisión del 1 de diciembre). El MID consulta `parametros` solo para enriquecer campos, y escribe en proveedores, en cotizaciones y, ocasionalmente, en terceros.
- **Estimación:** la primera historia son 8 puntos (unos tres días), con el alcance de crear, actualizar, listar y ver detalle.
- **Alcance de la historia 1 (1 de diciembre):** crear, actualizar, listar y ver detalle. Quedan fuera el envío y la publicación a proveedores, la sugerencia de proveedores, el cargue masivo, la radicación, el historial de versiones (D7) y las decisiones. La captura de CIIU y SNIES sí entra.
- **Comentarios de issues:** se atenderán conforme avance el trabajo.

### Decisiones del 1 de diciembre (historia 1)

- **Terceros:** el MID no escribe en `terceros`. El responsable y el ordenador deben existir antes de la llamada.
- **Campos de cadena vacía:** `""` reemplaza el valor existente. El MF envía solo los campos modificados o el borrador completo.
- **Auditoría:** `UsuarioCreacionId` es nullable y mutable. La documentación que dice lo contrario está desactualizada.
- **Respuesta del PUT:** igual que el POST, devuelve el objeto enriquecido.
- **`forma_pago`:** al final, los porcentajes suman 100 %. Sigue abierto si el plan se registra completo al inicio o si los pagos se registran conforme se hacen.
- **Reintentos:** ninguna especificación de `agora_mid` define reintentos automáticos. Ver `historia_1/spec_study.md`.
- **Abiertos:** tipos de datos de `plan_accion`, `numero_necesidad` y `criterio_seleccion`; fuente de la identidad del usuario; visibilidad del listado.

## Contenido

- [Plan de inventario y endpoints](cotizaciones/plan-endpoints-mid.md)
- [Modelo del CRUD, tablas y brechas](cotizaciones/modelo-y-alcance.md)
- [Avances y patrones de los endpoints de proveedores](registro-proveedores/avances-y-lecciones.md)
- [Estudio de specs de agora_mid para la historia 1](historia_1/spec_study.md)

## Secuencia de lectura recomendada

1. Leer [#83](https://github.com/udistrital/agora_documentacion/issues/83) y
   acordar el alcance de entrega.
2. Confirmar las reglas de negocio y estados en
   [#34](https://github.com/udistrital/agora_documentacion/issues/34), el modelo
   refinado en [#73](https://github.com/udistrital/agora_documentacion/issues/73)
   y el contrato vigente del CRUD en
   [#78](https://github.com/udistrital/agora_documentacion/issues/78).
3. Usar los mockups de [#33](https://github.com/udistrital/agora_documentacion/issues/33)
   y las entregas del cliente ([#44](https://github.com/udistrital/agora_documentacion/issues/44),
   [#51](https://github.com/udistrital/agora_documentacion/issues/51),
   [#56](https://github.com/udistrital/agora_documentacion/issues/56),
   [#62](https://github.com/udistrital/agora_documentacion/issues/62) y
   [#74](https://github.com/udistrital/agora_documentacion/issues/74)) para
   derivar operaciones de negocio, no rutas uno-a-uno por pantalla.
4. Antes de implementar, resolver las brechas de modelo descritas en
   [modelo-y-alcance](cotizaciones/modelo-y-alcance.md).
5. Especificar y probar el flujo completo MID–CRUD siguiendo las lecciones de
   [registro de proveedores](registro-proveedores/avances-y-lecciones.md).

## Repositorios y fuentes revisadas

- `cotizaciones_crud`, rama `feature/78-nuevo-modelo`: `database/agora_cotizaciones.dbml`, `database/agora_cotizaciones.sql`, `swagger/swagger.yml`, `routers/router.go`.
  Repositorio: https://github.com/udistrital/cotizaciones_crud
- `agora_mid`, rama de referencia `feature/issue-79/implementacion-endpoints-registro-proveedores`: `openspec/specs/registro-proveedor-natural/spec.md`, `openspec/specs/gestion-proveedores-crud-cliente/spec.md`, `swagger/swagger.yml`.
  Repositorio: https://github.com/udistrital/agora_mid
- `gestion_proveedores_cotizaciones_mf`: código del MF de Cotizaciones.
  Repositorio: https://github.com/udistrital/gestion_proveedores_cotizaciones_mf

Estas referencias apuntan a repositorios. El contrato aprobado debe confirmarse en sus ramas o PR
integrados antes de usarlo como contrato definitivo.
