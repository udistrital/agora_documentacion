# Tasks

**Estado:** grupos 0 a 4 ejecutados el 7 de diciembre de 2026. Queda pendiente un punto abierto para el comentario de cierre: los IDs definitivos del catálogo (duda abierta del `proposal.md`). El supuesto de que bien y servicio son dos tipos distintos está en el código y en el README.

Cada grupo sigue el mismo orden. Primero se escriben las pruebas y se observa que fallan por la causa esperada. Después se escribe el código mínimo para que pasen. Al final se revisa el código sin cambiar el comportamiento.

El modelo se implementa antes que el controlador, porque el controlador depende de sus funciones.

## Grupo 0. Línea base y prerrequisitos

- [x] 0.1 Rama de trabajo: `feature/issue-90/listar-por-bien-servicio`. Los commits del modelo, del controlador y de Swagger los creó el usuario. El árbol de trabajo quedó limpio.
- [x] 0.2 Claves `tipo_bien_servicio_bien = 1` y `tipo_bien_servicio_servicio = 2` en `conf/app.conf`, con comentario. Valores provisionales hasta que el usuario aporte los IDs definitivos.
- [x] 0.3 Índices verificados en `cotizaciones_db`: `idx_rel_hist_mst_det_solicitud_cotizacion_maestro_id`, `idx_rel_hist_mst_det_solicitud_cotizacion_detalle_id`, `idx_hist_det_solicitud_cotizacion_tipo_bien_servicio_id`. No se crearon índices.
- [x] 0.4 Línea base: `go test ./scripts/... ./tests/unitarias/...` pasa. `go test ./tests/integracion/` con `.env` pasa con `cotizaciones_db` activo.

## Grupo 1. Modelo

- [x] 1.A.1 Pruebas unitarias de BIEN y SERVICIO. `tests/unitarias/modelos/hist_mst_solicitud_cotizacion_por_tipo_test.go`.
- [x] 1.A.2 Pruebas unitarias de MIXTO.
- [x] 1.A.3 Exclusión por versión, detalle inactivo, relación inactiva, maestro no vigente y solicitud sin detalles. **Desviación:** son pruebas de integración porque dependen de datos reales. `tests/integracion/hist_mst_solicitud_cotizacion_por_tipo_test.go`.
- [x] 1.A.4 Unicidad por maestro (integración) y `Total` del filtro (unitaria).
- [x] 1.A.5 Lectura de listas: `ParsearIdsTipo` cubre valor válido, vacío y no válido. La lectura de `conf/app.conf` quedó en el controlador (grupo 2).
- [x] 1.A.6 Ejecución en falla antes de implementar. Error de compilación, luego stub con firmas: 10 de 11 unitarias fallaron por comportamiento. Las pruebas de integración se escribieron después de la implementación; su falla se comprobó quitando `d.activo = true` y `m.activo = true` del modelo, una vez cada uno, y restaurando el archivo.
- [x] 1.B.1 `GetAllHistMstSolicitudCotizacionPorTipo` y `ErrTipoInvalido`, con parámetros enlazados.
- [x] 1.B.2 `ParsearIdsTipo`.
- [x] 1.B.3 `go test ./tests/unitarias/modelos/` pasa (11 de 11). Las pruebas de integración de modelo pasan (8 de 8).
- [x] 1.B.4 Marcadores quitados de los archivos de prueba. `grep -rn "TODO: TDD RED" tests models` sin resultados.
- [x] 1.B.5 Código documentado. `gofmt -l` sin salida; `go test ./...` completo pasa.

## Grupo 2. Controlador

- [x] 2.A.1 Respuesta 200 con el sobre estándar y `Total`. Verificación: `TestHistMstSolicitudCotizacionPorTipoRespuestaExito`.
- [x] 2.A.2 `tipo` vacío, desconocido, con sufijo o con espacio responde 400 sin consultar. Minúsculas se normalizan. Verificación: `TestHistMstSolicitudCotizacionPorTipoTipoInvalido` y `...MinusculasNormalizadas`.
- [x] 2.A.3 Paginación inválida responde 400 sin consultar. `limit=0` significa sin límite. Verificación: `...PaginacionInvalida`, `...PaginacionPorDefecto`, `...LimitCeroSinLimite`.
- [x] 2.A.4 Error de base responde 500 con mensaje genérico. Configuración ilegible o inválida responde 500 sin consultar. Verificación: `...BaseNoDisponible`, `...ConfiguracionNoLegible`, `...ConfiguracionInvalida`.
- [x] 2.A.5 Ejecución en falla antes de implementar. Primero, la ruta resolvía a `GetOne` (404): se registró la ruta exacta con `NSRouter`. Después, el stub respondió 200 vacío y las pruebas fallaron por comportamiento.
- [x] 2.B.1 Controlador `HistMstSolicitudCotizacionPorTipoController` y ruta `GET /v1/hist_mst_solicitud_cotizacion/por-tipo`, registrada con `NSInclude` y anotación `@router /por-tipo [get]`. `bee generate routers` regeneró `routers/commentsRouter.go` (único cambio de contenido: el bloque de la ruta) y `bee generate docs` agregó la ruta a `swagger/swagger.json` y `swagger.yml`. Verificación de generación y ejecución en vivo en `commentarios/verificacion/verificacion_07-12-2026-02.md`, tercera sección.
- [x] 2.B.2 Lectura de las claves de `conf/app.conf` con `LeerTiposBienServicio`, que maneja el error de `beego.AppConfig.String`. Un error responde 500.
- [x] 2.B.3 Validación de `tipo` y de la paginación. `limit=0` se traduce al máximo entero antes de llamar al modelo.
- [x] 2.B.4 Las pruebas del controlador se escribieron sin marcador de prueba en rojo. Se observó su falla antes de implementar, pero el marcador no se agregó. No queda ninguna mención al marcador en el código.
- [x] 2.B.5 `go vet ./...` pasa. `go test ./...` completo pasa con `.env` (scripts, integración, unitarias de controladores y de modelos).

## Grupo 3. Verificación en vivo

- [x] 3.1 `cotizaciones_db` activo en `localhost:5432`, CRUD en `localhost:8085`.
- [x] 3.2 Llamadas al endpoint definitivo: BIEN, SERVICIO, MIXTO, MIXTO en minúsculas, tipo inválido, `limit` inválido, `limit=0`, paginación fuera de la página y valores por defecto. Resultados en `commentarios/verificacion/verificacion_07-12-2026-02.md`, sección "Repetición con el endpoint definitivo".
- [x] 3.3 `EXPLAIN ANALYZE` de cada clase. Hallazgo: con dos a cuatro filas el planificador usa escaneos secuenciales. Con `enable_seqscan = off`, la relación usa `idx_rel_hist_mst_det_solicitud_cotizacion_maestro_id`. No se crearon índices. Falta una medición con volumen real.
- [x] 3.4 Registros sembrados borrados por SQL. Los cuatro conteos quedaron en 0.

## Grupo 4. Cierre

- [x] 4.1 Commit: lo gestiona el usuario. Los commits del modelo, del controlador y de Swagger ya existen en la rama.
- [x] 4.2 Actualizado `docs/integracion-mid/README.md`, sección "Cambios del CRUD de cotizaciones", con el endpoint, las decisiones D1 a D3, los pendientes y el enlace a la verificación.
