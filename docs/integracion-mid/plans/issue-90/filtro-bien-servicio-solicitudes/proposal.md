# Proposal

## Why

El listado de solicitudes del CRUD de cotizaciones no puede filtrar por bien o servicio. El tipo vive en el detalle (`hist_det_solicitud_cotizacion.tipo_bien_servicio_id`), y el maestro histórico no tiene ese dato. El filtro es requisito de la pantalla (`historia_1/payloads.md`, §4.3, bloqueante 2) y el CRUD no puede resolverlo con el `query` normal, porque ese filtro solo mira columnas del maestro (`commentarios/comment_05-12-2026.md`, línea 90).

## What Changes

- **Endpoint nuevo** `GET /v1/hist_mst_solicitud_cotizacion/por-tipo?tipo=BIEN|SERVICIO|MIXTO` en `cotizaciones_crud`. Devuelve las solicitudes vigentes cuyos detalles activos cumplen la clase pedida:
  - **BIEN:** todos los detalles pertenecen a la lista de tipos de bien.
  - **SERVICIO:** todos los detalles pertenecen a la lista de tipos de servicio.
  - **MIXTO:** la solicitud tiene al menos dos tipos de bien o servicio distintos (`COUNT(DISTINCT tipo_bien_servicio_id) >= 2`).
- **Respuesta.** Mismo sobre que el resto de listados (`Data`, `Message`, `Status`, `Success`), con `Total` calculado con el mismo filtro. Paginación con `limit` y `offset`, orden `Id` descendente.
- **Documentación.** Anotaciones Swagger del endpoint.

Las consultas se ejecutan con los parámetros enlazados, no con texto concatenado.

## Capabilities

### New Capabilities

Ninguna. No hay specs en este cambio, por indicación del usuario.

### Modified Capabilities

Ninguna.

## Impact

- **Código:** `cotizaciones_crud:controllers/hist_mst_solicitud_cotizacion.go` (método nuevo), `cotizaciones_crud:models/hist_mst_solicitud_cotizacion.go` (consulta), `cotizaciones_crud:routers/` (ruta), pruebas del paquete correspondiente.
- **Base de datos:** ninguna migración. Solo lectura.
- **APIs:** endpoint nuevo. Ningún endpoint existente cambia.
- **Fuera de alcance:**
  - El consumo desde `agora_mid`. El MID lo integra en un cambio aparte.
  - Un campo `tipo` en el maestro. Se descarta porque el tipo depende de los detalles vigentes.
  - La lista de códigos de catálogo de bienes y servicios. Ver decisión D1.
  - Cambiar la semántica de `|` en el filtro `query` del listado general.

## Decisiones

- **D1. Listas de IDs.** Las claves `tipo_bien_servicio_bien` y `tipo_bien_servicio_servicio` están en `cotizaciones_crud:conf/app.conf`, con valores literales separados por comas. Valores actuales: bien `1`, servicio `2`, provisionales. Duda abierta: los IDs definitivos que el usuario aportará.
- **D2. Definición de MIXTO.** MIXTO significa que la solicitud tiene al menos dos tipos distintos (`COUNT(DISTINCT tipo_bien_servicio_id) >= 2`). Es decisión del usuario. Supuesto vigente: bien y servicio son dos tipos distintos. Si aparecen varios tipos de bien o de servicio, la clasificación se ajustará. Difiere de la regla documentada en `commentarios/comment_03-12-2026.md`, línea 169, y `historia_1/payloads.md`, §4.3, que define MIXTO como ítems de bien y de servicio a la vez. Punto abierto para el comentario de cierre.
- **D3. Valores de `tipo` fuera de la lista.** Cualquier valor distinto de `BIEN`, `SERVICIO` o `MIXTO` responde 400.

Fuera de alcance, confirmado: el consumo desde `agora_mid`.
