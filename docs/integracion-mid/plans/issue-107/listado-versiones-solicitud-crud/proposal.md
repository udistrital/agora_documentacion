# Propuesta: endpoint CRUD para el listado de versiones de solicitud

## Estado

Cambio del CRUD completado y verificado: grupos 1 a 5 del plan. La consulta,
el endpoint HTTP y OpenAPI están en la rama
`feature/issue-107/listar-solicitud-priorizando-modificacion` de
`cotizaciones_crud` (commits `b898cd8`, `5266774` y `5fc0456`). La integración
del contrato desde `cotizaciones_mid` es un cambio independiente y permanece
pendiente.

Evidencias: [verificación de consultas y DTO](../../../commentarios/verificacion/verificacion_23-12-2026.md)
y [verificación HTTP, rendimiento y documentación](../../../commentarios/verificacion/verificacion_24-12-2026-01.md).

## Motivo

El MID debe devolver una versión representativa por solicitud cuando no se envía
el filtro `estados`, priorizando una versión en `MODIFICANDO_SOL_COT` o
`EN_REVISION_ORD_COT` sobre la versión actual. Cuando se envía `estados`, debe
devolver todas las versiones activas que coincidan, sin aplicar ese fallback.

El `GET /v1/hist_mst_solicitud_cotizacion/` existente pagina filas de versiones
antes de que el MID pueda seleccionar la versión representativa. Para seleccionar
correctamente y calcular `Total`, el MID tendría que pedir todas las coincidencias
con `limit=0`, transferirlas y procesarlas en memoria. Esto no es escalable y
deja la lógica de selección separada de la paginación.

La issue 107 es el contexto de negocio. La implementación de este plan se limita
a `cotizaciones_crud`.

## Decisión

Agregar un endpoint de consulta especializado en el CRUD que filtre las
versiones, aplique el modo de selección correspondiente y devuelva una página
del resultado final junto con su total.

- Sin `estados`, seleccionar una versión por solicitud: primero
  `MODIFICANDO_SOL_COT`, luego `EN_REVISION_ORD_COT` y, si no hay ninguna,
  `RegistroActual=true`.
- Si hay más de una versión activa elegible, en conjunto, entre esos estados
  prioritarios para una misma solicitud, responder con un error explícito de
  integridad; no elegir una versión arbitraria.
- Con `estados`, devolver todas las versiones activas que coincidan con los
  identificadores de estado recibidos. No aplicar el fallback a
  `RegistroActual=true`.
- Aplicar orden, paginación y conteo después de la selección. En el modo
  predeterminado cada solicitud seleccionada aporta una fila; con `estados`,
  cada versión coincidente aporta una fila.
- Para la selección prioritaria, el MID resuelve los códigos de Parámetros y
  envía al CRUD los identificadores numéricos de `MODIFICANDO_SOL_COT` y
  `EN_REVISION_ORD_COT`. Los IDs enviados explícitamente en `estados` se pasan
  directamente, sin resolverlos en Parámetros.
- Mantener sin cambios el `GET` genérico del recurso.

La ruta acordada e implementada es:

```text
GET /v1/solicitudes-cotizacion/listado-versiones
```

El contrato detallado, incluidos los filtros admitidos y la respuesta, se define
en `design.md`.

## Alcance

- Endpoint GET dedicado para el listado de versiones.
- Selección de una versión prioritaria por solicitud o consulta de todas las
  versiones en los estados solicitados.
- Filtros acotados y tipados, visibilidad por solicitante o encargado,
  ordenamiento determinista, paginación y `Total`.
- Consulta SQL parametrizada y pruebas unitarias/de integración.
- Evaluación del plan de ejecución e índices con datos representativos.
- Documentación del endpoint en el contrato de la API CRUD y en el inventario de
  endpoints de la integración.

## Fuera de alcance

- Cambios en `cotizaciones_mid`, sus especificaciones OpenSpec o su integración.
- Cambios en el MF, incluida la ruta del editor.
- Cambios al comportamiento o contrato del `GET` genérico de versiones.
- Crear o modificar tablas. Los índices solo se agregarán si la medición del
  plan de ejecución demuestra que son necesarios.
- Resolver códigos de estado o clasificación en el CRUD; esa responsabilidad
  permanece en el MID.
