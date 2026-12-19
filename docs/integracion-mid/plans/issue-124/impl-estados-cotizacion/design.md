## Contexto observado

- `models/hist_mst_cotizacion.go` no tiene `EstadoId`. Su tabla no tiene la columna `estado_id` en el SQL anterior al commit `a65bd66`.
- `models/hist_mst_solicitud_cotizacion.go` ya define `EstadoId int` con `orm:"column(estado_id)"`. Ese es el patrón a copiar.
- `controllers/hist_mst_solicitud_cotizacion_estado_hist.go` y `models/hist_mst_solicitud_cotizacion_estado_hist.go` son el homólogo completo de la tabla nueva. Tienen modelo con CRUD, `obligatoriosHistMstSolicitudCotizacionEstadoHist` (`ResponsableTerceroId`, `Justificacion`, `EstadoHistId`) y controlador con POST, GET, PUT, DELETE y GetAll.
- `routers/router.go` registra cada controlador con `beego.NSNamespace("/<tabla>", ...)`. La línea 19 corresponde a `hist_mst_solicitud_cotizacion_estado_hist` y la línea 103 a `hist_mst_cotizacion`.
- `database/agora_cotizaciones.sql` define `estado_id` en `hist_mst_cotizacion` sin llave foránea, y `hist_mst_cotizacion_estado_hist` con llave foránea solo a `hist_mst_cotizacion`.

## Decisiones

- **Modelo `HistMstCotizacion`**: agregar `EstadoId int` con `orm:"column(estado_id)"`, sin puntero, porque el SQL lo declara `NOT NULL`. Se copia la forma de `HistMstSolicitudCotizacion.EstadoId`.
- **Controlador `HistMstCotizacion`**: agregar `EstadoId` a la lista de obligatorios y a las columnas que el PUT actualiza, siguiendo el controlador de solicitud.
- **Modelo y controlador nuevos**: se copian letra a letra desde los homólogos de solicitud. Solo cambian el nombre de la entidad y la llave foránea `HistMstSolicitudCotizacionId` por `HistMstCotizacionId`, que apunta a `HistMstCotizacion`. La clave primaria y la auditoría no cambian.
- **Ruta nueva**: registrar `/hist_mst_cotizacion_estado_hist` en `routers/router.go` con el mismo patrón de las demás entidades. `routers/commentsRouter.go` no se edita a mano: se regenera con `bee`.
- **Pruebas**: no se escriben a mano. Se generan con los scripts de `scripts/` en el orden de `scripts/README.md`, después de la verificación de las pruebas existentes.

## Verificación de las pruebas existentes antes de regenerar

1. Compilar con `go build ./...`.
2. Ejecutar las pruebas existentes sin cambios para registrar la línea base.
3. Aplicar los cambios de modelos, controladores y rutas.
4. Ejecutar de nuevo las pruebas existentes. Cada falla debe explicarse. Se considera esperada cuando la causa es el campo `EstadoId` nuevo y obligatorio en `HistMstCotizacion`, o un cambio en la forma de las respuestas por la tabla nueva. Cualquier otra falla se trata como error de implementación y se corrige antes de regenerar.
5. Solo después se regeneran las pruebas con los scripts, en este orden: `corregir_sort`, `migrar_opcionales`, `corregir_auditoria`, `corregir_paginacion`, `corregir_filtros`, `generar_pruebas`.

## Riesgos

- `estado_id` es obligatorio y sin llave foránea. Si el middleware no envía el campo, el POST falla. Esa falla es el comportamiento esperado, pero la verificación en vivo debe confirmarla con una petición sin el campo.
- Los scripts de `scripts/` reescriben archivos generados por `bee`. Si se ejecutan en un orden distinto al documentado, pueden dejar `tests/` sin compilar.
- Regenerar `routers/commentsRouter.go` y swagger requiere `bee` y `GOROOT=/usr/local/go`, según `scripts/README.md`.
