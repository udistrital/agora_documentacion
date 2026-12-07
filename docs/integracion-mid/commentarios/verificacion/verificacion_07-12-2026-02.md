# Verificación en vivo del listado por tipo de bien o servicio (CRUD de cotizaciones), 7 de diciembre de 2026

Registro de la verificación del plan `plans/issue-90/filtro-bien-servicio-solicitudes`, tarea 3.2 del grupo de verificación. Se verificó el modelo `GetAllHistMstSolicitudCotizacionPorTipo` mediante una ruta temporal, no el endpoint final, que todavía no existe. La ruta temporal se eliminó al terminar.

## Entorno

- CRUD de cotizaciones: rama `feature/issue-90/listar-por-bien-servicio` de `cotizaciones_crud`, con los cambios del plan sin commit. Se compiló y se levantó en `localhost:8085` con las variables de `.env`.
- Base: contenedor `cotizaciones_db`, base `postgres`, esquema `cotizaciones`.
- Configuración: `tipo_bien_servicio_bien = 1` y `tipo_bien_servicio_servicio = 2` en `conf/app.conf`. Valores provisionales.
- Línea base de la base: 0 filas en `hist_det_solicitud_cotizacion`. El conteo previo de maestros y de relaciones no se registró.

## Datos de prueba

Se sembraron dos solicitudes vigentes y activas, con IDs fijos para poder borrarlas:

| Solicitud | `hist_mst_solicitud_cotizacion` | Detalles (`tipo_bien_servicio_id`) |
|---|---|---|
| A | 1480 | 455 (tipo 1), 456 (tipo 2) |
| B | 1481 | 457 (tipo 1) |

Los maestros de `mst_solicitud_cotizacion` fueron 5717 y 5718.

## Llamadas y resultados

Las llamadas se hicieron con HTTP directo sobre la ruta temporal. Los resultados vienen del JSON del modelo, con la lista de bien y servicio leída de `conf/app.conf`.

| # | Llamada | Resultado obtenido | Resultado esperado | Estado |
|---|---------|--------------------|--------------------|--------|
| V1 | `tipo=BIEN` | `Ids: [1481]`, `Total: 1` | Solo B | Cumple |
| V2 | `tipo=SERVICIO` | `Ids: []`, `Total: 0` | Ninguna | Cumple |
| V3 | `tipo=MIXTO` | `Ids: [1480]`, `Total: 1` | Solo A | Cumple |
| V4 | `tipo=MIXTO&limit=1&offset=1` | `Ids: []`, `Total: 1` | Página vacía, total 1 | Cumple |
| V5 | `tipo=BIEN&limit=0` | `Ids: []`, `Total: 1` | Sin límite: `Ids: [1481]` | No cumple (ver hallazgos) |
| V6 | `tipo=OTRO` | Error de tipo inválido | Rechazo | Cumple |

Antes de sembrar, las llamadas dieron `Total: 0` en las tres clases, lo que coincide con la base vacía.

## Restauración

- Se borraron por SQL las relaciones de los maestros 1480 y 1481, los detalles 455, 456 y 457, los maestros de `hist_mst_solicitud_cotizacion` 1480 y 1481, y los maestros de `mst_solicitud_cotizacion` 5717 y 5718.
- Después de borrar, los conteos de `hist_det_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion`, `mst_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion` quedaron en 0.
- Se eliminaron el controlador y la ruta temporales. `go build ./...` y `go vet` de los paquetes `controllers` y `routers` pasan sin ellos.

## Hallazgos

- **`limit=0` devuelve página vacía.** La regla documentada en `historia_1/payloads.md`, §4.2, dice que `limit=0` significa sin límite. El modelo aplica `LIMIT 0`. El controlador definitivo debe traducir `limit=0` a sin límite antes de llamar al modelo.
- **`beego.AppConfig.String` devuelve `(string, error)`** en la versión usada por el proyecto. La lectura de `conf/app.conf` debe manejar el error.
- **Valores de configuración.** Las listas leídas son `[1]` y `[2]`, tal como están en `conf/app.conf`.


---

## Repetición con el endpoint definitivo (7 de diciembre de 2026, tarde)

Registro de la tarea 3.2 del plan `plans/issue-90/filtro-bien-servicio-solicitudes`. A diferencia de la verificación 02, esta vez se llama al endpoint definitivo `GET /v1/hist_mst_solicitud_cotizacion/por-tipo`. No hay rutas temporales.

### Entorno

- CRUD de cotizaciones: rama `feature/issue-90/listar-por-bien-servicio` de `cotizaciones_crud`, con los cambios del plan sin commit. Binario compilado desde el árbol de trabajo y levantado en `localhost:8085` con las variables de `.env`. Se detuvo al terminar.
- Base: contenedor `cotizaciones_db`, base `postgres`, esquema `cotizaciones`.
- Configuración: `tipo_bien_servicio_bien = 1` y `tipo_bien_servicio_servicio = 2` en `conf/app.conf`. Valores provisionales.
- Antes de sembrar, la base tenía 0 filas en `hist_det_solicitud_cotizacion`, `hist_mst_solicitud_cotizacion`, `mst_solicitud_cotizacion` y `rel_hist_mst_det_solicitud_cotizacion`.

### Datos de prueba

| Solicitud | `hist_mst_solicitud_cotizacion` | Detalles (`tipo_bien_servicio_id`) | Qué prueba |
|---|---|---|---|
| A | 1619 | 510 (tipo 1), 511 (tipo 2) | Mixta |
| B | 1620 | 512 (tipo 1) | Solo bien |
| C | 1621 | 513 (tipo 1), `activo = false` en el maestro | Vigente pero inactiva: no debe aparecer |

Los maestros de `mst_solicitud_cotizacion` fueron 6259, 6260 y 6261.

### Llamadas y resultados

| # | Llamada | HTTP | Ids devueltos | Total | Esperado | Estado |
|---|---------|------|---------------|-------|----------|--------|
| V1 | `tipo=BIEN` | 200 | 1620 | 1 | Solo B | Cumple |
| V2 | `tipo=SERVICIO` | 200 | ninguno | 0 | Ninguna | Cumple |
| V3 | `tipo=MIXTO` | 200 | 1619 | 1 | Solo A; C excluida | Cumple |
| V4 | `tipo=mixto` (minúsculas) | 200 | 1619 | 1 | Igual que V3 | Cumple |
| V5 | `tipo=OTRO` | 400 | — | — | Rechazo | Cumple |
| V6 | `tipo=BIEN&limit=abc` | 400 | — | — | Rechazo | Cumple |
| V7 | `tipo=BIEN&limit=0` | 200 | 1620 | 1 | Sin límite | Cumple |
| V8 | `tipo=MIXTO&limit=1&offset=1` | 200 | ninguno | 1 | Página vacía, total 1 | Cumple |
| V9 | `tipo=BIEN&limit=1&offset=-1` | 400 | — | — | Rechazo | Cumple |
| V10 | `tipo=BIEN` sin más parámetros | 200 | 1620 | 1 | Valores por defecto | Cumple |

Los resultados de V1 a V9 se leyeron del JSON. Los códigos HTTP se leyeron con `curl -w '%{http_code}'`. El log del servicio no tiene panics.

### Plan de consulta (`EXPLAIN ANALYZE`)

Se ejecutó la consulta de datos de cada clase con `LIMIT 10`, sobre los datos sembrados.

- Con los planificadores por defecto, las tres consultas usan escaneos secuenciales. Son tablas de dos a cuatro filas, así que el planificador prefiere ese método.
- Con `enable_seqscan = off`, el plan usa `idx_rel_hist_mst_det_solicitud_cotizacion_maestro_id` sobre la relación. El índice existe y el plan puede usarlo.
- Tiempos de ejecución: entre 0.2 y 0.3 ms. Con tan pocas filas, estos tiempos no sirven para estimar el rendimiento con datos reales.
- Conclusión: no se crean índices nuevos. Falta una medición con volumen real para decidir si el índice de `rel` basta o si hace falta uno sobre `hist_det_solicitud_cotizacion (registro_actual, activo)`.

### Restauración

- Se borraron por SQL las relaciones de los maestros 1619, 1620 y 1621, los detalles 510 a 513, los maestros de `hist_mst_solicitud_cotizacion` 1619 a 1621, y los maestros de `mst_solicitud_cotizacion` 6259 a 6261.
- Después del borrado, los cuatro conteos quedaron en 0, igual que la línea base.

### Hallazgos

- **`limit=0` ya devuelve todas las solicitudes** (V7). En la verificación 02 devolvía una página vacía. La corrección está en el controlador, que convierte `limit=0` en el máximo entero antes de llamar al modelo.
- **Tipo en minúsculas.** `tipo=mixto` se acepta y se normaliza a mayúsculas (V4).
- **`beego.AppConfig.String` devuelve `(string, error)`.** El controlador maneja el error y responde 500 sin detalle.

---

## Verificación de la ruta registrada con `NSInclude` (7 de diciembre de 2026, tarde)

Se pasó la ruta de `NSRouter` a `NSInclude`, con la anotación `@router /por-tipo [get]` en el controlador, y se regeneraron `routers/commentsRouter.go` y `swagger/` con `bee`. Esta sección verifica la ruta en vivo y que las rutas existentes no cambiaron.

### Entorno y datos

- CRUD de cotizaciones en `localhost:8085`, compilado desde el árbol de trabajo, con las variables de `.env`. Se detuvo al terminar.
- Base `cotizaciones_db`, esquema `cotizaciones`. Configuración: `tipo_bien_servicio_bien = 1`, `tipo_bien_servicio_servicio = 2`.
- Solicitudes sembradas: maestro 1759 (detalles de tipo 1 y 2, mixta), 1760 (solo tipo 1) y 1761 (vigente pero inactiva, con un detalle de tipo 1 que no debe aparecer).

### Llamadas y resultados

| Llamada | HTTP | Resultado |
|---|---|---|
| `/por-tipo?tipo=BIEN` | 200 | Ids 1760, Total 1 |
| `/por-tipo?tipo=SERVICIO` | 200 | Total 0 |
| `/por-tipo?tipo=MIXTO` | 200 | Id 1759, Total 1 |
| `/por-tipo?tipo=mixto` | 200 | Id 1759, Total 1 |
| `/por-tipo?tipo=OTRO` | 400 | Tipo inválido |
| `/por-tipo?tipo=BIEN&limit=abc` | 400 | Paginación inválida |
| `/por-tipo?tipo=BIEN&limit=0` | 200 | Id 1760, Total 1 (sin límite) |
| `/por-tipo?tipo=MIXTO&limit=1&offset=1` | 200 | Página vacía, Total 1 |
| `/por-tipo?tipo=BIEN&limit=1&offset=-1` | 400 | Paginación inválida |
| `/por-tipo` sin `tipo` | 400 | Tipo inválido |
| `/1759` (GetOne) | 200 | Id 1759 |
| `/999999` (GetOne) | 404 | No existe |
| `/abc` (GetOne) | 404 | Id no numérico |
| `/?limit=2` (GetAll) | 200 | Dos registros, Total 3 |

La ruta `/por-tipo` no cae en `GetOne`. Las rutas `GetOne` y `GetAll` responden como antes.

### Generación de la ruta

- `bee generate routers` agregó un bloque `GlobalControllerRouter` para `HistMstSolicitudCotizacionPorTipoController` con `Router: /por-tipo`. Tras `gofmt`, el único cambio de contenido en `commentsRouter.go` es ese bloque.
- `bee generate docs` agregó `/hist_mst_solicitud_cotizacion/por-tipo` a `swagger/swagger.json` y `swagger.yml`: 76 líneas agregadas y ninguna eliminada.

### Restauración

- Se borraron por SQL las cuatro tablas sembradas (relaciones, detalles, maestros de `hist_mst_solicitud_cotizacion` y de `mst_solicitud_cotizacion`). Los conteos quedaron en 0.

### Pruebas automáticas

- `go vet` de `routers`, `controllers` y `tests/unitarias` pasa.
- Las 18 pruebas de controlador (`PorTipo`) pasan con la ruta nueva.
