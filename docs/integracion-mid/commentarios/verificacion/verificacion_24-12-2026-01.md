# Verificación 24-12-2026-01: listado de versiones en CRUD (#107)

Verificación de los grupos 3 a 5 del plan
`plans/issue-107/listado-versiones-solicitud-crud/` en la rama
`feature/issue-107/listar-solicitud-priorizando-modificacion` de
`cotizaciones_crud`.

## Pruebas HTTP y ruta

- Las pruebas del controlador cubren los modos `prioritaria` y `estados`, el
  envelope estándar, filtros, paginación vacía, errores `400`, conflicto `409`
  y fallo interno `500`.
- Se agregó una prueba HTTP del modo `estados` con filtros de vigencia, unidad,
  clasificación, búsqueda y paginación. Comprueba el envelope y que sus valores
  lleguen como argumentos enlazados, no interpolados en SQL.
- La matriz de validación incluye IDs fuera de rango para estados y terceros,
  estados vacíos o repetidos, filtros inválidos y paginación fuera de rango.
- Las pruebas de enrutamiento verifican la ruta estática del listado y que el
  GET genérico de `hist_mst_solicitud_cotizacion` siga respondiendo.
- Se ejecutaron las pruebas unitarias específicas del listado y la suite
  completa con las variables locales `COTIZACIONES_CRUD_PG*` cargadas sin
  registrar sus valores:

  ```text
  go test -count=1 ./...
  ```

  Resultado: todos los paquetes pasaron, incluidas las pruebas de integración
  PostgreSQL.

## Validación en vivo

Contra el CRUD local en `127.0.0.1:8085`, sin iniciar otro proceso ni realizar
escrituras:

- `GET /v1/solicitudes-cotizacion/listado-versiones` en modo `prioritaria`
  devolvió HTTP 200 y el envelope estándar (`Success=true`, `Status="200"`,
  `Data` como lista y `Total=0`).
- La misma ruta en modo `estados`, con vigencia, unidad, clasificación,
  búsqueda y paginación, devolvió HTTP 200 y el mismo envelope.
- Una petición con `terceroId=0` devolvió HTTP 400, `Success=false` y `Data`
  nulo.

Las respuestas vacías son esperadas para los parámetros usados, que no
coinciden con datos locales.

## Fixtures y limpieza

Las pruebas de integración crean maestros y versiones de PostgreSQL y los
eliminan al finalizar. Los conteos de las tablas de versiones y maestros fueron
9 y 5 antes y después de la suite, respectivamente; no quedaron fixtures de
prueba.

## Medición de consultas

Se ejecutó `EXPLAIN (ANALYZE, BUFFERS)` en una transacción con tablas temporales
de 4.000 maestros y 20.000 versiones (cinco por maestro), estadísticas
actualizadas e índices equivalentes a los filtros existentes. La transacción
se revirtió al terminar. Tiempos observados:

| Escenario | Filas procesadas / retornadas | Tiempo de ejecución |
|---|---:|---:|
| Solicitante con vigencia y selección por prioridad | 8 candidatas / 4 seleccionadas | 0,440 ms |
| Encargado con vigencia y filtro sobre la versión elegida | 8.000 candidatas / 4 seleccionadas | 5,304 ms |
| Filtro de vigencia sobre las versiones candidatas | 8.000 | 3,283 ms |
| Historial de una solicitud | 5 | 0,037 ms |

El plan del escenario de encargado usó el índice de vigencia; el de historial
usó el índice por maestro. En el escenario de solicitante, el índice del creador
del maestro limitó primero la búsqueda y el acceso a versiones se hizo por
maestro.

La base local contiene solo 9 versiones y 5 maestros; para ese volumen pequeño
el plan real eligió escaneos secuenciales, lo cual no justifica un índice nuevo.
No se agregó ningún índice: las mediciones sintéticas usaron los índices
existentes y no evidenciaron un cuello de botella que compense el costo de
escritura. Conviene volver a medir con una distribución anonimizada de
producción antes de cambiar índices.

## Estado

Los grupos 3 a 5 quedan verificados. La integración del endpoint en el MID
sigue pendiente en su cambio OpenSpec.

## Documentación del contrato (grupo 5)

### OpenAPI del CRUD

Se generó la documentación con:

```text
GOROOT=/usr/local/go bee generate docs
```

La generación terminó correctamente. `swagger/swagger.yml` y
`swagger/swagger.json` documentan `GET /v1/solicitudes-cotizacion/listado-versiones`
(basePath `/v1`) con los parámetros de modo, visibilidad, tercero, estados,
filtros y paginación; documentan respuestas `200`, `400`, `409` y `500`.

El esquema 200 usa el envelope CRUD con `Success`, `Status`, `Message`, `Data` y
`Total`; `Data` contiene filas `VersionSolicitudListado`. La descripción
especifica selección prioritaria, fallback a `RegistroActual`, modo `estados`
sin deduplicación por maestro ni fallback, orden `Id desc` y conteo/paginación
por versiones.

Para que el esquema generado represente la respuesta real, el controlador usa
el DTO `ListadoVersionesResponse`; su forma JSON conserva el contrato existente.
La suite completa pasó después del cambio:

```text
go test -count=1 ./...
```

Todos los paquetes finalizaron correctamente. También se verificó que el JSON
generado contiene la ruta, los doce parámetros, las cuatro respuestas y las
cinco propiedades del envelope. `git diff --check` pasó.

### Plan de integración del MID

Se actualizó `cotizaciones/plan-endpoints-mid.md` para distinguir las rutas
públicas del MID de la ruta interna del CRUD y especificar:

- Uso del mismo endpoint CRUD para ambos modos.
- Resolución por código de los estados prioritarios mediante Parámetros y
  envío directo de los IDs de `estados`.
- Selección prioritaria frente a resultados sin deduplicar por maestro en modo
  `estados`.
- Visibilidad, filtros, orden, paginación por versiones, total y errores.
- Contrato del GET genérico de versiones sin cambios y ruta del editor del MF
  fuera del plan #107.

El consumo de este endpoint desde el MID sigue pendiente en el cambio OpenSpec
del MID; esta verificación documenta el contrato y no declara completada esa
integración.
