# Verificación 24-12-2026-02: listado y modificaciones en el MID

Registro de los grupos 1 y 2 del plan de commits para la change OpenSpec
`listado-versiones-solicitud-cotizacion`, implementado en
`cotizaciones_mid`, rama `feature/issue-107/crear-modificacion-solicitud`.

## Alcance implementado

- Los endpoints de solicitante y encargado aceptan `estados` como IDs positivos
  distintos, separados por `|`. El parámetro legado `estado` se ignora y las
  entradas inválidas se rechazan antes de llamar al servicio.
- Sin `estados`, el servicio resuelve `MODIFICANDO_SOL_COT` y
  `EN_REVISION_ORD_COT` desde Parámetros y consume
  `GET /v1/solicitudes-cotizacion/listado-versiones` en modo prioritario.
  Con `estados`, envía los IDs directamente y no aplica selección ni fallback.
- El MID envía filtros tipados, adapta las filas y conserva `Total`, página y
  tamaño. El conflicto de integridad HTTP 409 del CRUD se devuelve como error
  502 explícito.
- La validación numérica evita enviar al CRUD identificadores fuera de 32 bits
  y vigencias fuera del rango 1–32767.
- `FechaModificacion` se copia cuando el CRUD la incluye; si no llega, queda
  omitida.
- Se actualizaron las anotaciones Swagger de ambos endpoints y se generaron
  `swagger/swagger.yml` y `swagger/swagger.json`.

## Pruebas automatizadas

Se ejecutó:

```text
go test ./services ./controllers -count=1
```

Resultado: los paquetes `services` y `controllers` pasaron. Las pruebas cubren
el parsing de varios IDs y entradas inválidas, parámetros y mapeo del servicio,
modos prioritario y `estados`, listas vacías, integridad, fallos de transporte
y decodificación, y ausencia de fallback en modo `estados`.

La prueba de límites numéricos falló antes del cambio para tercero, vigencia y
unidad ejecutora fuera de rango; pasó después de aplicar la validación.
`gofmt -d` y `git diff --check` finalizaron sin hallazgos.

## Verificación HTTP en vivo

Se consultó en modo de solo lectura el CRUD local en `127.0.0.1:8085`, sin
realizar escrituras:

| Modo | Visibilidad | HTTP | Envelope | Total / filas |
|---|---|---:|---|---:|
| `prioritaria` | `solicitante` | 200 | `Success=true`, `Status="200"` | 0 / 0 |
| `estados` (`8461|8462`) | `encargado` | 200 | `Success=true`, `Status="200"` | 0 / 0 |

Los resultados vacíos corresponden a los filtros consultados y confirman la
ruta, el envelope y la compatibilidad de ambos modos. Las pruebas HTTP del
servicio MID verifican los nombres y valores de los parámetros; el contrato de
selección, filtros de visibilidad, conteo, paginación y conflicto se apoya
además en las pruebas y la verificación CRUD registradas en
`verificacion_24-12-2026-01.md`.

## Documentación generada

`bee generate docs` terminó correctamente. Mostró advertencias por tipos
existentes que no encuentra (`models.any`, `map[string]int` y
`cuerpoCargueMasivo`); la generación de Swagger se completó. Los archivos
generados incluyen ambos endpoints, el parámetro `estados`, el comportamiento
del parámetro legado y la paginación por versiones.

## Estado

Las tareas OpenSpec 1.1–1.4 y 4.1 quedaron marcadas como completadas: 5 de 11
tareas en total. El grupo 2 se documenta abajo.

## Grupo 2: estado y actualización de modificaciones

- La apertura crea la versión no vigente y su historial en
  `MODIFICANDO_SOL_COT`, conserva los datos de negocio y bloquea nuevas
  aperturas si hay una versión activa no vigente en `MODIFICANDO_SOL_COT` o
  `EN_REVISION_ORD_COT`.
- Si hay más de una versión activa elegible entre esos estados, responde `409`
  con un mensaje de integridad explícito.
- El `PUT` permite actualizar una versión activa no vigente en
  `MODIFICANDO_SOL_COT`, conservando `EstadoId` y `RegistroActual`. Rechaza la
  versión vigente en Modificando y conserva las restricciones de los demás
  estados.
- Si no se puede confirmar el resultado del `POST` inicial, responde `502`,
  advierte que la versión pudo quedar creada y no reintenta ni compensa sin un
  ID. Una apertura posterior detecta la versión si el CRUD la persistió.

Las pruebas del servidor HTTP de prueba verifican ambos estados abiertos, la
duplicidad, el estado de versión e historial, la edición y los límites de
escritura ante la pérdida de respuesta. Se ejecutaron:

```text
go test ./services ./controllers -count=1
go test ./... -count=1
```

Ambos comandos pasaron; `bee generate docs` terminó correctamente con las
advertencias preexistentes descritas arriba.

### Verificación HTTP en vivo

Con autorización para escribir en la base local desechable, se ejecutó el MID
actual en `127.0.0.1:8086`, configurado hacia el CRUD local en
`127.0.0.1:8085`. El catálogo de Parámetros respondió y resolvió
`BORRADOR_COT=8194`, `MODIFICANDO_SOL_COT=8461` y
`EN_REVISION_ORD_COT=8462`.

Se usó el maestro de prueba `1589`, activo, con versión vigente `393` en estado
`8195` y sin modificaciones abiertas:

- `POST /v1/solicitud/modificar/1589`: HTTP `201`; creó la versión `2109` en
  `MODIFICANDO_SOL_COT` (`EstadoId=8461`, `RegistroActual=false`).
- La lectura del CRUD confirmó `AnteriorId=393`, versión activa y no vigente, y
  una fila de historial con `EstadoHistId=8461`. La versión original `393`
  siguió activa y vigente en estado `8195`.
- `PUT /v1/solicitud/2109`: HTTP `200`; el CRUD confirmó la edición de
  `Observaciones` y la conservación de `EstadoId=8461` y
  `RegistroActual=false`. Se restauró el valor original de `Observaciones` y
  una segunda lectura del CRUD confirmó la restauración.
- Un segundo `POST` para el mismo maestro respondió HTTP `409` con el mensaje de
  modificación abierta; no creó otra versión.

La versión `2109` permanece activa y abierta en la base desechable para
conservar el resultado de la prueba. La versión vigente original no se modificó.
El servidor MID temporal se detuvo al terminar. El caso de pérdida de respuesta
remota sigue cubierto por la prueba HTTP simulada; no se provocó una desconexión
durante una escritura real.

## Grupo 3: operaciones individuales de ítems

El guard de escritura de ítems permite Borrador o una versión activa no vigente
en `MODIFICANDO_SOL_COT`. `EN_REVISION_ORD_COT` y Modificando vigente siguen
rechazados. Las pruebas cubren crear, editar y eliminar ítems, la edición de un
ítem compartido sin afectar la otra versión, y la conservación del rechazo del
cargue masivo antes de procesar el archivo.

### Verificación HTTP en vivo

Sobre la versión de prueba `2109` en `MODIFICANDO_SOL_COT`:

- Crear un ítem devolvió HTTP `201` y el CRUD confirmó el registro activo.
- Editarlo devolvió HTTP `200` y el CRUD confirmó los campos actualizados.
- Eliminarlo devolvió HTTP `200`; quedó sin relación activa con la versión y el
  ítem permaneció activo, como corresponde a una versión no vigente.
- El cargue masivo recibió base64 válido con contenido que no era una plantilla
  y devolvió HTTP `409` antes de procesar el archivo.

El ítem de prueba `472` queda activo y sin relación en la base desechable; no se
eliminó directamente para preservar el resultado esperado del `DELETE` de una
modificación. La versión `2109` también permanece abierta, según se documentó
arriba. El MID temporal se detuvo al terminar.

### Validación final

Pasaron:

```text
go test ./services ./controllers -count=1
go test ./... -count=1
openspec validate "listado-versiones-solicitud-cotizacion" --type change --json
```

La validación OpenSpec informó `valid=true`. Esta versión de CLI no acepta
`--change`; se usó el nombre como argumento posicional con `--type change`.
Las 11 tareas OpenSpec están completadas. No se archivó el cambio ni se creó
ningún commit.
