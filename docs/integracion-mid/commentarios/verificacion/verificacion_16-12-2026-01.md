# Registro de verificación: cargue masivo de ítems, 16 de diciembre de 2026

Este registro cubre la validación de los grupos 1 a 6 de `cargue-masivo-items-solicitud`. Es verificación de código, no en vivo. La verificación en vivo (grupo 10) está en la sección final.

## Grupo 1: configuración y dependencia

- Se quitó `COTIZACIONES_REGISTRO_CARGUE_MASIVO` de `.env`. La búsqueda en el repositorio, fuera de `openspec/`, no devuelve coincidencias.
- Se agregó `github.com/xuri/excelize/v2` v2.11.1. Licencia BSD-3-Clause. Las dependencias nuevas son `go-deepcopy` (MIT), `efp` y `nfp` (BSD-3-Clause). `go get` también subió `golang.org/x/net` a v0.62.0.
- `go build ./...` pasa.

## Grupos 2 y 3: pruebas y resultados

Se escribieron primero las pruebas. Al ejecutarlas sin implementación, el paquete no compiló por símbolos no definidos (`normalizarCatalogo`, `tablaCatalogo`, `parsearCantidadCargue`, `leerPlantillaCargue`). Después se implementó la funcionalidad y se retiraron los marcadores de prueba roja.

| Prueba | Archivo de prueba | Resultado |
|---|---|---|
| Normalización de tipo y unidad (mayúsculas, tildes, espacios, guion) | `services/cargue_masivo_normalizacion_test.go` | Pasa |
| Tabla de catálogo sin colisión | idem | Pasa |
| Colisión de nombres normalizados responde 502 | idem | Pasa |
| Formatos de cantidad de la spec y redondeo | `services/cargue_masivo_cantidad_test.go` | Pasa |
| Valores inválidos de cantidad rechazados | idem | Pasa |
| 13 dígitos rechazados por `validarCantidad` | idem | Pasa |
| Encabezado debajo de título, filas vacías ignoradas, celda numérica | `services/cargue_masivo_plantilla_test.go` | Pasa |
| Encabezado en la fila 3 | idem | Pasa |
| Columna faltante responde 400 y nombra la columna | idem | Pasa |
| Sin filas de datos responde 400 | idem | Pasa |
| Contenido que no es xlsx responde 400 | idem | Pasa |

Comandos y resultados:

- `go test -count=1 ./services/`: pasa.
- `go vet ./services/`: pasa.

## Decisión de implementación que conviene revisar

- Un signo menos al inicio de `Cantidad` se rechaza antes de quitar los guiones. Con la regla literal de la spec (quitar guiones), `-5` quedaría como `5`. La spec ya pide rechazar `-5`, así que el MID lo rechaza.
- Las celdas numéricas sin atributo de tipo en el XML se leen como números. excelize devuelve `CellTypeUnset` para ellas.

## Grupos 4 a 6: catálogos, validación de fila y alta por lote

Comandos y resultados (sobre el paquete `services`, sin llamadas a servicios reales):

- `go test -count=1 ./services/`: pasa.
- `go vet ./services/` y `gofmt -l`: sin observaciones.
- `go build ./...`: pasa.

| Prueba | Archivo | Resultado |
|---|---|---|
| U_COMERCIO se consulta una vez por lote; Id de PALÉ / ESTIBA; tipos de TIP_NEC_COT | `services/cargue_masivo_catalogos_test.go` | Pasa |
| Parámetros caído responde 502 | idem | Pasa |
| Unidades que normalizan igual responden 502 | idem | Pasa |
| Motivos de rechazo por campo (18 casos) | `services/cargue_masivo_fila_test.go` | Pasa |
| Ids de tipo y unidad, cantidad guardada como `12.5` | idem | Pasa |
| Alta manual conserva `REGISTRO_MANUAL` tras extraer `altaItem` | `services/cargue_masivo_alta_manual_test.go` | Pasa, antes y después de la extracción |
| Suite de `Crear` existente (19 pruebas) | `services/detalle_solicitud_*_test.go` | Pasa |
| Ids consecutivos desde el máximo, `CARGUE_MASIVO`, recálculo una vez | `services/cargue_masivo_lote_test.go` | Pasa |
| Fila rechazada no detiene las demás | idem | Pasa |
| Versión fuera de Borrador a mitad del lote rechaza las restantes | idem | Pasa |
| Versión fuera de Borrador al inicio responde 409 sin escribir | idem | Pasa |
| Estado de respuesta 201 o 206 | idem | Pasa |

Fase roja: en los grupos 4 y 5 no se ejecutó la falla por separado antes de implementar. En el grupo 6 la falla se confirmó con `go vet` (símbolos indefinidos).

Pendiente: la verificación en vivo (grupo 10) no se ha ejecutado.

## Datos

No se modificó ningún registro de base de datos. No hubo llamadas a servicios.

## Grupos 6 (fallos por fila), 7 y 8: registro y endpoint

Comandos y resultados, sobre `cotizaciones_mid` (pruebas unitarias con CRUD y Parámetros simulados, sin llamadas reales):

- `go test -count=1 ./...`: pasa en `config`, `controllers`, `models`, `services` y `utils`.
- `go vet ./...` y `go build ./...`: sin observaciones.
- `bee generate routers`: genera la ruta `POST /solicitud/:id/detalle/cargue-masivo` en `routers/commentsRouter.go`.

| Prueba | Archivo | Resultado |
|---|---|---|
| Fallo de escritura de ítem: la fila va a `Erróneos`, sin reintento, y el lote sigue | `services/cargue_masivo_lote_test.go` | Pasa |
| Relación con un fallo y confirmación en el reintento | idem | Pasa |
| Relación fallida tres veces: fila en `Erróneos`, sin reintentar el ítem | idem | Pasa |
| Relación ya existente antes del reintento: no se duplica | idem | Pasa |
| Consulta previa fallida cuenta como intento fallido y no escribe | idem | Pasa |
| Registro envía campos, totales y resumen en `Respuesta` | `services/cargue_masivo_registro_test.go` | Pasa |
| Tres intentos fallidos del registro responden 502 con resumen | idem | Pasa |
| Reintento exitoso confirma el registro | idem | Pasa |
| Entrada del cargue: 502 con resumen si el registro falla | idem | Pasa |
| Entrada del cargue: 201 y registro único | idem | Pasa |
| Lote sin filas aceptadas: 206 con `Aceptados` en 0 | idem | Pasa |
| Enlace vacío responde 400 sin consultar el CRUD | idem | Pasa |
| Versión inexistente responde 404 sin crear ítems | idem | Pasa |
| Identificador, archivo, enlace y usuario inválidos responden 400 sin leer el archivo | `controllers/cargue_masivo_test.go` | Pasa |
| Respuesta 201, 206 y 502 según el resultado del lote | idem | Pasa |
| Error de servicio se responde con su código (409) | idem | Pasa |

Nota: `bee generate routers` también agregó las rutas de `/documento/solicitud/...`, que faltaban en el `commentsRouter.go` versionado. No se revirtieron.

Pendiente: la verificación en vivo (grupo 10) no se ha ejecutado.

## Verificación en vivo (grupo 10)

Entorno: `cotizaciones_mid` en el puerto 8084 (proceso de `bee run`, con el código de este cambio), `cotizaciones_crud` en el 8085 y Parámetros de pruebas. La versión de prueba fue la 277, en Borrador, con 7 ítems activos de base. El cargue usó `UsuarioCreacionId` 6635 y un `enlace_plantilla` de prueba por archivo. Los archivos y el resultado esperado de cada caso están en esta carpeta (`casos.json`). Las respuestas están en `resultados_10_1.json`.

### 10.1: archivos de prueba contra el MID

| Archivo | HTTP obtenido | HTTP esperado | Filas creadas (Idx) | Rechazos | Resultado |
|---|---|---|---|---|---|
| test_01_valido_completo | 201 | 201 | 3, 4, 5, 6 | 0 | Coincide |
| test_02_unidad_fuera_catalogo | 206 | 206 | 3 | 2 (catálogo) | Coincide |
| test_03_normalizacion | 201 | 201 | 3, 4, 5, 6 | 0 | Coincide |
| test_04_nombre_y_descripcion | 206 | 206 | 5, 6 | 4 (nombre, descripción, nombre vacío y de 301) | Coincide |
| test_05_cantidad_formatos_validos | 201 | 201 | 3 a 10 | 0 | Coincide |
| test_06_cantidad_invalida | 206 | 206 | ninguna | 8 (cantidad) | Coincide |
| test_07_tipo_no_permitido | 206 | 206 | 5 | 2 (tipo) | Coincide |
| test_08_falta_columna_unidad | 400 | 400 | ninguna | sin filas | Coincide |
| test_09_sin_filas_de_datos | 400 | 400 | ninguna | sin filas | Coincide |
| test_10_no_es_xlsx | 400 | 400 | ninguna | sin filas | Coincide |
| test_11_filas_vacias_y_encabezado_en_fila_3 | 201 | 201 | 4, 6 | 0 | Coincide |

Los motivos de rechazo coinciden con el texto de `casos.json`.

### 10.2: registros en el CRUD y restauración

- `cargue_masivo`: hay 8 registros de hoy para la versión 277, uno por cada lote que procesó filas (test_01 a test_07 y test_11). Los casos 08, 09 y 10 no tienen registro, porque responden 400 antes de procesar. Cada registro tiene `Respuesta` como texto JSON válido, con `Correctos` y `Erróneos` que coinciden con los conteos del registro.
- Ítems: los 22 ítems creados por los casos tienen `tipo_registro` `CARGUE_MASIVO`. Cada `HistDetSolicitudCotizacionId` del resumen existe en el MID, con el mismo `DetSolicitudCotizacionId`.
- Pruebas adicionales en vivo:
  - Versión inexistente (999999): 404.
  - Enlace vacío: 400.
  - Versión 276 con estado temporal distinto de Borrador: 409, con el mensaje "La solicitud de cotización no está en estado Borrador". La versión 276 se restauró a su estado original (8194), y se verificó.
- Restauración de la versión 277: se borraron 72 ítems del cargue con el Eliminar del MID y se desactivaron los 9 registros de `cargue_masivo` de hoy (uno más que los 8 anteriores, por el lote de 50 filas). Después quedaron 7 ítems activos, iguales a la línea base. La clasificación de la versión volvió a 8213 y su estado es 8194.
- Observación: `GET /cargue_masivo/?limit=-1` devuelve una lista vacía aunque hay registros. La consulta por `HistMstSolicitudCotizacionId.Id` sí los devuelve. No afecta al MID.

### 10.3: tiempo del lote de 50 filas

Lote de 50 filas válidas (25 bienes y 25 servicios) en 0,81 s en total, unos 16 ms por fila. Todas las filas se crearon. Esta medición está en `medicion_10_3.json`. El tope de filas del MF queda muy por debajo de los 25 s de la meta de diseño.

### Límites de esta verificación

- No se probaron en vivo los fallos del CRUD por fila (escritura de ítem o relación) ni los reintentos del registro. Requieren interrumpir el CRUD compartido. Están cubiertos por pruebas unitarias con CRUD simulado.
- El fallo del recálculo después de crear ítems no está cubierto por la spec. No se probó.
- La verificación de la línea base del 11 de diciembre no se repitió.
