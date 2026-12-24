# Tareas: endpoint CRUD para el listado de versiones de solicitud

Los cambios de implementación de este plan se limitan a `cotizaciones_crud`.
El contrato CRUD está implementado, documentado y verificado en los grupos 1 a
5. La integración desde `cotizaciones_mid` continúa en su cambio OpenSpec
independiente; no se marca como parte completada de este plan.

Evidencias: [verificación de consultas y DTO](../../../commentarios/verificacion/verificacion_23-12-2026.md)
y [verificación HTTP, rendimiento y documentación](../../../commentarios/verificacion/verificacion_24-12-2026-01.md).

## 1. Pruebas de selección y consulta

- [x] 1.1 Probar el modo prioritario: para una solicitud con versión actual y
  versión en `MODIFICANDO_SOL_COT`, se selecciona la de modificación.
- [x] 1.2 Probar que `EN_REVISION_ORD_COT` se selecciona antes de la versión
  actual cuando no existe una versión en `MODIFICANDO_SOL_COT`.
- [x] 1.3 Probar el fallback a `RegistroActual=true` cuando no existe una
  versión activa en ninguno de los estados prioritarios.
- [x] 1.4 Probar que dos versiones activas de una solicitud en los estados
  prioritarios causan `409 Conflict`, incluso si ambas no cabrían en la página
  solicitada. No debe elegirse una arbitrariamente.
- [x] 1.5 Probar el modo `estados`: devuelve todas las versiones activas que
  coinciden, permite varias versiones de un maestro y no agrega la versión
  actual como fallback.
- [x] 1.6 Probar que `Total`, orden `Id desc`, `pagina` y `tamanio` se aplican
  sobre el conjunto final: solicitudes seleccionadas en modo prioritario y
  versiones coincidentes en modo `estados`.
- [x] 1.7 Probar la aplicación de visibilidad, `vigencia`, unidad ejecutora,
  clasificación y búsqueda según el orden definido en `design.md`.
- [x] 1.8 Probar resultados vacíos y páginas fuera del rango solicitado,
  conservando el `Total` correcto.

## 2. Consulta de base de datos

- [x] 2.1 Implementar una consulta SQL parametrizada que seleccione versiones
  prioritarias por maestro, aplique el fallback a la versión actual y detecte
  datos inconsistentes antes de paginar.
- [x] 2.2 Implementar el modo de estados explícitos, sin selección por maestro
  ni fallback.
- [x] 2.3 Implementar el filtrado tipado, el orden determinista, la paginación y
  el conteo del resultado final en el mismo snapshot.
- [x] 2.4 Mapear el resultado a un DTO que exponga únicamente los campos
  requeridos por el listado del MID.
- [x] 2.5 Verificar que todos los valores se enlazan como parámetros y que el
  cliente no puede enviar columnas, expresiones de orden ni fragmentos SQL.

## 3. Endpoint y validación HTTP

- [x] 3.1 Escribir pruebas del controlador para los modos `prioritaria` y
  `estados`, los filtros y el envelope estándar del CRUD.
- [x] 3.2 Escribir pruebas de `400` para modo/visibilidad desconocidos, tercero
  no positivo, IDs de estado inválidos o repetidos, lista de estados vacía,
  filtros inválidos y paginación fuera de rango.
- [x] 3.3 Escribir una prueba de ruta que confirme que la nueva ruta estática no
  colisiona con el `:id` de `hist_mst_solicitud_cotizacion`.
- [x] 3.4 Implementar el controlador GET y registrar
  `GET /v1/solicitudes-cotizacion/listado-versiones`, devolviendo `409` para
  conflictos de integridad y `500` ante fallos internos.

## 4. Pruebas de integración y rendimiento

- [x] 4.1 Crear fixtures de PostgreSQL para los casos con modificación,
  revisión, versión actual y conflicto entre versiones prioritarias.
- [x] 4.2 Ejecutar las pruebas de integración y verificar que los registros de
  prueba se restauran al finalizar.
- [x] 4.3 Medir `EXPLAIN (ANALYZE, BUFFERS)` con volúmenes representativos para
  solicitante, encargado, vigencia y versiones por solicitud.
- [x] 4.4 Añadir un índice únicamente si las mediciones demuestran que es
  necesario; si se agrega, probar y documentar su impacto en consultas y
  escrituras.

## 5. Documentación del contrato

- [x] 5.1 Documentar ruta, parámetros, modos de selección, filtros, orden,
  paginación, respuesta y errores en la documentación/OpenAPI del CRUD.
- [x] 5.2 Actualizar `agora_documentacion:docs/integracion-mid/cotizaciones/plan-endpoints-mid.md`
  con el endpoint CRUD y su uso desde el MID.
- [x] 5.3 Mantener sin cambios el contrato del GET genérico de versiones y
  registrar que la ruta del editor del MF queda fuera de este plan.
