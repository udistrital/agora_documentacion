# Diseño: endpoint CRUD para el listado de versiones de solicitud

## Contexto actual

- `cotizaciones_crud:controllers/hist_mst_solicitud_cotizacion.go` expone el
  `GET /v1/hist_mst_solicitud_cotizacion/` genérico. Recibe filtros, orden,
  `limit` y `offset`, y devuelve `Total` de filas que cumplen esos filtros.
- `cotizaciones_crud:models/hist_mst_solicitud_cotizacion.go` construye esa
  consulta con Beego ORM. La paginación opera sobre versiones, no sobre una
  versión seleccionada por solicitud.
- `cotizaciones_crud:models/filtros.go` permite condiciones acotadas por campos
  del modelo; el endpoint genérico no expresa la prioridad entre versiones.
- La tabla tiene índices individuales para maestro, estado, unidad y activo.
  No hay índices para vigencia ni índices compuestos específicos de este
  listado: `cotizaciones_crud:database/agora_cotizaciones.sql`.
- El MID resuelve los códigos de Parámetros y actualmente controla los filtros
  de visibilidad y negocio. El endpoint nuevo debe recibir valores tipados, no
  una expresión `query` arbitraria.

## Contrato implementado

### Ruta

```text
GET /v1/solicitudes-cotizacion/listado-versiones
```

La ruta es específica para la consulta de negocio y no cambia el GET genérico de
`hist_mst_solicitud_cotizacion`.

### Parámetros

| Parámetro | Uso |
|---|---|
| `modo` | `prioritaria` o `estados` |
| `visibilidad` | `solicitante` o `encargado` |
| `terceroId` | Id positivo usado para filtrar la visibilidad |
| `estadoModificandoId` | Id de `MODIFICANDO_SOL_COT`; requerido en modo `prioritaria` |
| `estadoRevisionId` | Id de `EN_REVISION_ORD_COT`; requerido en modo `prioritaria` |
| `estados` | Lista no vacía de Ids separados por `\|`; requerida en modo `estados` |
| `vigencia` | Filtro positivo opcional |
| `unidadEjecutoraId` | Filtro positivo opcional |
| `tipoBienServicioId` | Id de catálogo opcional, ya resuelto por el MID |
| `busqueda` | Texto opcional para búsqueda literal en el título |
| `pagina` | Página base 0; default 0 |
| `tamanio` | Entre 1 y 100; default 10 |

El CRUD valida los modos, los identificadores, la lista de estados, y la
combinación de parámetros antes de consultar la base. Los valores se pasan como
parámetros SQL; no se interpolan en la consulta. `busqueda` se trata como texto
literal, no como sintaxis del filtro genérico.

### Modo `prioritaria`

1. Considerar solo versiones activas pertenecientes a maestros activos.
2. Aplicar la visibilidad del solicitante al creador del maestro, que conserva
   la identidad original cuando se crea una modificación.
3. Aplicar `vigencia` antes de seleccionar: las versiones de la solicitud
   comparten ese valor según la regla de negocio.
4. Por maestro, seleccionar en este orden:
   - una versión activa en `MODIFICANDO_SOL_COT`;
   - una versión activa en `EN_REVISION_ORD_COT`;
   - la versión activa con `RegistroActual=true`.
5. Si un maestro tiene más de una versión activa en conjunto entre los dos
   estados prioritarios, no elegir una arbitrariamente: responder `409 Conflict`
   con un error de integridad identificable. Esto también cubre que exista una
   versión en cada estado a la vez.
6. Para `visibilidad=encargado`, filtrar la versión ya seleccionada por su
   `OrdenadorGastoId`. Si no coincide con `terceroId`, excluir el maestro; no
   retroceder a otra versión.
7. Aplicar filtros que pueden variar entre versiones (`unidadEjecutoraId`,
   `tipoBienServicioId` y `busqueda`) sobre la versión elegida. Así un filtro no
   puede hacer que aparezca una versión histórica solo porque coincide con él.
8. Ordenar por `Id` descendente, contar el conjunto seleccionado y luego aplicar
   `pagina` y `tamanio`.

La consulta puede expresar la prioridad con una CTE y
`ROW_NUMBER() OVER (PARTITION BY mst_solicitud_cotizacion_id ORDER BY ...)`.
La comprobación de duplicados de estados prioritarios debe ocurrir antes de
recortar la página, para que el resultado no dependa de qué página se pide.

### Modo `estados`

- Incluir solo versiones activas de maestros activos cuyo `EstadoId` esté en la
  lista recibida.
- Aplicar visibilidad: solicitante por el creador del maestro y encargado por
  el `OrdenadorGastoId` de cada versión coincidente. Aplicar los filtros de
  negocio a cada versión.
- No seleccionar una versión por maestro ni añadir una versión vigente como
  fallback.
- Ordenar por `Id` descendente, contar las versiones coincidentes y paginar ese
  conjunto. Puede haber varias filas para el mismo maestro.

### Respuesta

Mantener el envelope estándar del CRUD:

```json
{
  "Success": true,
  "Status": "200",
  "Message": "Request successful",
  "Data": [],
  "Total": 0
}
```

Cada elemento de `Data` incluye los campos de versión necesarios para el
listado del MID: Id de versión, Id del maestro, estado, número, vigencia,
unidad, clasificación, título, fechas y dependencia solicitante.

`Total` se calcula sobre el conjunto después de selección y filtros, antes de
offset/limit. Las filas y el total deben corresponder al mismo snapshot de la
consulta. Se recomienda resolver ambas cosas en una sentencia SQL; si se usan
dos consultas, deben ejecutarse bajo una transacción con snapshot consistente.

## Implementación de consulta

- Agregar un DTO de respuesta específico; no exponer directamente campos
  innecesarios del modelo de persistencia.
- Implementar el acceso SQL en una función acotada del modelo o repositorio,
  usando parámetros enlazados para todos los valores.
- Usar una lista cerrada de modos y filtros; no aceptar nombre de columna,
  dirección de orden ni fragmentos SQL provenientes del cliente.
- Construir la selección y la verificación de integridad en la base de datos.
- El controlador valida la petición, llama a la consulta y devuelve el envelope
  estándar. La ruta específica se registra de forma que no colisione con el
  `:id` del endpoint genérico.
- Mantener el orden `Id desc` del listado actual para que el paginado sea
  determinista.

## Rendimiento e índices

El endpoint evita transferir al MID todas las versiones candidatas y evita
agruparlas en memoria. No garantiza por sí solo menos trabajo de base de datos:
PostgreSQL aún debe filtrar y clasificar el conjunto candidato para seleccionar
una versión por maestro.

Antes de añadir índices:

1. Medir `EXPLAIN (ANALYZE, BUFFERS)` con datos representativos por solicitante,
   encargado, vigencia y tamaño de historial.
2. Revisar selectividad y uso de los índices existentes para maestro, estado,
   unidad y activo.
3. Proponer un índice nuevo solo si el plan demuestra un cuello de botella,
   considerando el costo adicional de escrituras y mantenimiento.

## Errores

- `400 Bad Request`: modo, visibilidad, identificadores, filtros o paginación
  inválidos.
- `409 Conflict`: más de una versión activa en los estados prioritarios para
  una solicitud en modo `prioritaria`.
- `500 Internal Server Error`: fallo de consulta o configuración interna.

El error de integridad debe identificar el problema sin devolver una fila
arbitraria. El MID traducirá errores del servicio CRUD según su contrato de
integración.

## Pruebas y verificación

- Pruebas del modelo/consulta para prioridad, fallback a actual, filtro de
  vigencia y conflicto de datos.
- Pruebas de modo `estados` que demuestren varias versiones del mismo maestro,
  ausencia de fallback, filtros, conteo y límites entre páginas.
- Pruebas del controlador para parámetros inválidos, envelope y código de
  respuesta ante conflicto de integridad.
- Pruebas de integración PostgreSQL con versiones de una solicitud en
  `MODIFICANDO_SOL_COT`, `EN_REVISION_ORD_COT`, ambas y ninguna; comprobar
  selección y restaurar los registros de prueba.
- Prueba de estabilidad del orden y de `Total` para una página vacía fuera del
  rango.
- Medición del plan de ejecución antes de decidir índices.

## Riesgos y decisiones pendientes

- La prioridad se recibe como IDs porque los códigos los resuelve el MID. El
  contrato debe validar que ambos IDs sean positivos y distintos. Los IDs
  numéricos recibidos en `estados` se usan directamente, sin resolución de
  catálogo.
- La visibilidad de encargado se aplica a la versión elegida en modo
  `prioritaria`, según la decisión confirmada para el MID. La visibilidad de
  solicitante se basa en el creador del maestro, no en el creador de una versión.
- El contrato inicial conserva los filtros vigentes. La semántica de cada filtro
  variable queda fijada a la versión elegida en modo `prioritaria`.
- La paginación por offset es consistente dentro de cada respuesta, pero no
  garantiza una instantánea entre solicitudes HTTP si los datos cambian
  concurrentemente.
