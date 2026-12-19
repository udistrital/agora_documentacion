## 1. Línea base

- [x] 1.1 Compilar `cotizaciones_crud` con `go build ./...` y registrar el resultado. Resultado: compila sin errores, árbol de trabajo limpio.
- [x] 1.2 Ejecutar las pruebas existentes sin cambios (`go test ./tests/... -count=1`, con la base en 5432) y registrar qué pasa y qué falla. Resultado: 39 fallas en `tests/integracion`, todas en `HistMstCotizacion` y `RelHistMstDetCotizacion`. Causa: la base ya tiene `estado_id NOT NULL` y las pruebas no envían ese campo. Pruebas unitarias de controladores y modelos: pasan.

## 2. Modelo y controlador de HistMstCotizacion

- [x] 2.1 En `models/hist_mst_cotizacion.go`, agregar `EstadoId int` con `orm:"column(estado_id)"`, copiando la forma de `HistMstSolicitudCotizacion.EstadoId`.
- [x] 2.2 En `controllers/hist_mst_cotizacion.go`, agregar `EstadoId` a `obligatoriosHistMstCotizacion` y a las columnas que actualiza el PUT, siguiendo el controlador de solicitud.
- [x] 2.3 Verificar con `diff` contra `controllers/hist_mst_solicitud_cotizacion.go` y `models/hist_mst_solicitud_cotizacion.go` que solo cambien los nombres de la entidad.

## 3. Modelo y controlador nuevos de HistMstCotizacionEstadoHist

- [x] 3.1 Crear `models/hist_mst_cotizacion_estado_hist.go` copiando `models/hist_mst_solicitud_cotizacion_estado_hist.go`. Cambiar `HistMstSolicitudCotizacion` por `HistMstCotizacion`, la FK por `HistMstCotizacionId` y la tabla por `hist_mst_cotizacion_estado_hist`.
- [x] 3.2 Crear `controllers/hist_mst_cotizacion_estado_hist.go` copiando `controllers/hist_mst_solicitud_cotizacion_estado_hist.go`, con los mismos renombrados, incluidos los comentarios de swagger y la lista de obligatorios.
- [x] 3.3 Verificar con `diff` que los dos archivos nuevos solo difieren de sus homólogos en los nombres indicados.

## 4. Rutas

- [x] 4.1 Registrar en `routers/router.go` el namespace `/hist_mst_cotizacion_estado_hist`, con el mismo patrón de las demás entidades.
- [x] 4.2 Compilar con `go build ./...`.

## 5. Revisión de pruebas existentes antes de regenerar

- [x] 5.1 Ejecutar las pruebas existentes y comparar con la línea base de 1.2.
- [x] 5.2 Para cada falla nueva, documentar la causa. Si no es el campo `EstadoId` obligatorio o la forma de respuesta de la tabla nueva, corregir la implementación antes de continuar.

## 6. Regeneración de pruebas y de documentación

- [x] 6.1 Ejecutar los scripts en el orden de `scripts/README.md`: `corregir_sort`, `migrar_opcionales`, `corregir_auditoria`, `corregir_paginacion`, `corregir_filtros`, `generar_pruebas`.
- [x] 6.2 Regenerar `routers/commentsRouter.go` con `bee generate routers`.
- [x] 6.3 Regenerar swagger con `bee generate docs`, con `GOROOT=/usr/local/go`.
- [x] 6.4 Ejecutar `go vet ./...`, `go test ./scripts/... -count=1` y `go test ./tests/unitarias/... -count=1`.
- [x] 6.5 Ejecutar las pruebas de integración contra la base de 5432 y registrar el resultado.

## 7. Verificación en vivo

- [x] 7.1 Con el servicio en 8085, probar POST, GET, PUT y DELETE de `hist_mst_cotizacion` con `estado_id`, y confirmar que sin el campo el POST falla.
- [x] 7.2 Probar POST, GET, PUT y DELETE de `hist_mst_cotizacion_estado_hist` con una `hist_mst_cotizacion_id` existente, y confirmar el rechazo de una llave foránea inexistente.
- [x] 7.3 Registrar cada petición, su respuesta y el resultado en `agora_documentacion/docs/integracion-mid/commentarios/verificacion/verificacion_19-12-2026-01.md`.
