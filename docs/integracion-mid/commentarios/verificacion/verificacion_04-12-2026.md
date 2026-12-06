# Verificación en vivo del CRUD de cotizaciones (04-12-2026)

Este documento registra una verificación en vivo del CRUD de cotizaciones
desde el service de `agora_mid` (`services/cotizaciones.go`). Como en la
verificación del 3 de diciembre, cada llamada ejecuta una función del service,
no una petición HTTP directa. Las llamadas se hicieron con un archivo temporal
en el paquete `services`, que se eliminó al terminar.

## Entorno

- CRUD de cotizaciones en `localhost:8085`, con prefijo `/v1`. Se levantó con
  `go run .` desde el árbol de trabajo de `cotizaciones_crud`, rama
  `feature/issue-90/ajustes-controlador`, con cambios sin commitear.
- Base de datos: contenedor `cotizaciones_db` (`postgres:18`), esquema
  `cotizaciones` creado desde `database/agora_cotizaciones.sql` el 4 de
  diciembre. El esquema incluye `respuesta_a_id` nullable.
- Service: `agora_mid`, rama `feature/issue-83/cliente-cotizaciones-crud`, sin
  cambios locales. Configuración: `CotizacionesCrudHost=http://localhost:8085/v1`.
- Estado del código: los cambios de los grupos 1 a 4 del plan
  (`plans/issue-90/correcciones-crud-cotizaciones`) no se han aplicado. Los
  resultados describen el comportamiento actual. Los casos N1 a N5 sirven como
  línea base para esos grupos.

## 1. Lectura

| # | Llamada | ok | status | Resultado |
|---|---------|----|--------|-----------|
| V1 | `GetOneCotizaciones("hist_mst_solicitud_cotizacion/102")` | true | 200 | El `target` recibe el sobre con `Data`, `Message`, `Status` y `Success`. |
| V2 | `GetOneCotizaciones("hist_mst_solicitud_cotizacion/999999")` | false | 404 | Error público neutro. `target` vacío. |
| V3 | `GetAllCotizaciones` con `query=Id:102`, `sortby=Id`, `order=desc`, `limit=10` | true | 200 | `Total: 1`. |
| V4 | `GetAllCotizaciones` con `query=CampoInexistente:1` | false | 500 | Error público neutro. El CRUD registra `Handler crashed with error unknown field/column name CampoInexistente`. |
| V5 | `GetOneCotizaciones("recurso_que_no_existe/1")` | false | 404 | Error público neutro. |

## 2. Escritura

| # | Llamada | ok | status | Resultado |
|---|---------|----|--------|-----------|
| L1 | `PostCotizaciones` de `hist_mst_solicitud_cotizacion` con `Titulo=svc-post` y `UsuarioCreacionId=7` | true | 201 | Crea `Id 103`. El valor de `UsuarioCreacionId` se guarda como 7. |
| L2 | `GetOneCotizaciones` del `Id 103` | true | 200 | Persiste `svc-post` y `UsuarioCreacionId=7`. |
| L3 | `PutCotizaciones` completo, con `UsuarioModificacionId=9` y `UsuarioCreacionId=99` | true | 200 | `Titulo=svc-put`, `UsuarioModificacionId=9`. `UsuarioCreacionId` cambia de 7 a 99. |
| L4 | `PutCotizaciones` con `{"Titulo": "solo-titulo"}` | false | 400 | Error público neutro. El CRUD registra `the field EstadoId is required and cannot be null`. |
| L5 | `PutCotizaciones` a `Id 999999`, con `Id: 103` dentro del cuerpo | false | 400 | Error público neutro. El CRUD responde `The id cannot be modified`, porque el `Id` del cuerpo no coincide con la ruta. |
| L5b | `PutCotizaciones` a `Id 999999`, sin `Id` en el cuerpo | false | 404 | Error público neutro. |
| L6 | `PostCotizaciones` con `{"Titulo": "x"}` | false | 400 | Error público neutro. El CRUD registra que falta `EstadoId`. |

## 3. Casos nuevos (línea base)

| # | Llamada | ok | status | Resultado |
|---|---------|----|--------|-----------|
| N1 | `GetAllCotizaciones` con `limit=0` | true | 200 | Devuelve los registros del listado (`Total: 2`). |
| N2 | `GetAllCotizaciones` con `limit=abc` | true | 200 | Ignora el valor y usa el valor por defecto. |
| N3 | `GetAllCotizaciones` con `offset=-1` | true | 200 | Ignora el valor y usa el valor por defecto. |
| N4 | `GetAllCotizaciones` con `query=Id__in:102` y `999999` separados por el separador de valores | false | 404 | El separador no separa valores. El CRUD responde `incorrect parameter`. |
| N5 | `GetAllCotizaciones` con `query=Titulo__icontains:svc` y `zzz` separados por el separador de valores | true | 200 | `Total: 0`. El separador se trata como texto literal. |

## 4. Cancelación, transporte y logs

| # | Llamada | ok | status | Log |
|---|---------|----|--------|-----|
| G1 | Igual que V2 | false | 404 | `etapa=rechazo-http host=localhost puerto=8085 status=404`. |
| G2 | Igual que V4 | false | 500 | `etapa=rechazo-http host=localhost puerto=8085 status=500`. |
| G3 | `GetOneCotizaciones` con contexto cancelado | false | 500 | `etapa=cancelacion host=localhost puerto=8085 status=0 causa=request failed: ... context canceled`. |
| G4 | `GetAllCotizaciones` a `localhost:8099` con `query=Titulo:secreto123` | false | 500 | `etapa=transporte host=localhost puerto=8099 status=0 causa=... ?<filtros omitidos>: connection refused`. El valor `secreto123` no aparece en el log. |

Cada fallo produjo una sola entrada de log con `servicio=cotizaciones`, `host`,
`puerto` y estado remoto.

## 5. Hallazgos

1. **`UsuarioCreacionId` se cambia por PUT (L3).** Se confirma el hallazgo del
   3 de diciembre. El grupo 1 del plan lo corrige.
2. **El `Id` del cuerpo debe coincidir con la ruta (L5, L5b).** Con un `Id`
   distinto, el CRUD responde 400 antes de comprobar que el registro existe.
   Sin `Id`, responde 404. El 3 de diciembre se registró L5 como 404; la
   diferencia viene del cuerpo enviado.
3. **La paginación inválida responde 200 (N1 a N3).** El grupo 3 del plan la
   cambia a 400. `limit=0` pasa a significar sin límite.
4. **Los filtros no reconocen `|` (N4, N5).** El grupo 4 lo cambia.
5. **Un campo de filtro inexistente responde 500 con HTML (V4, G2).** El grupo 4
   lo cambia a 400 en JSON.
6. **El mensaje público de rechazo es genérico.** Se mantiene el hallazgo del 3
   de diciembre.

## 6. Restauración

Las llamadas de escritura crearon registros, y el CRUD no expone `DELETE`. Se
eliminaron con SQL dentro de `cotizaciones_db`, solo los registros creados por
estas ejecuciones:

- `hist_mst_solicitud_cotizacion` 102 a 107 (seis registros, de tres
  ejecuciones; una primera ejecución falló en la siembra y no creó registros).
- `mst_solicitud_cotizacion` 363 a 366 (cuatro registros).

Después de la restauración, ambas tablas quedan en 0 registros. Los registros
que había antes de borrar eran los de estas ejecuciones, así que no se modificó
ningún registro previo.

## 7. Verificación posterior a los grupos 1 a 4 (04-12-2026, misma tarde)

Se repitieron las llamadas de la sección 1 a 4 contra el CRUD con los cambios de
los grupos 1 a 4 del plan (`plans/issue-90/correcciones-crud-cotizaciones`). El
CRUD se levantó con `go run .` desde el árbol de `cotizaciones_crud`, con la misma
base y el mismo esquema. Las llamadas se hicieron con un archivo temporal en
`agora_mid:services`, que se eliminó al terminar. Los identificadores de esta
ejecución son `hist_mst_solicitud_cotizacion` 683 y 684, y `mst_solicitud_cotizacion`
2575. Son distintos de los de la línea base.

| # | Línea base (sección 1 a 4) | Después | Cambio |
|---|---|---|---|
| V1 | 200, claves `Data`, `Message`, `Status`, `Success` | 200, sin cambio | Ninguno |
| V2 | 404 | 404 | Ninguno |
| V3 | 200, `Total: 1` | 200, `Total: 1` | Ninguno |
| V4 | 500 (HTML del CRUD) | 400 | Grupo 4: campo inexistente |
| V5 | 404 | 404 | Ninguno |
| L1 | 201, `UsuarioCreacionId=7` | 201, `UsuarioCreacionId=7` | Ninguno |
| L2 | 200 | 200 | Ninguno |
| L3 | 200, `UsuarioCreacionId` pasa de 7 a 99 | 200, `UsuarioCreacionId` sigue en 7 | Grupo 1: inmutable con valor |
| L3b | No se probó | 200, `Activo=true`, `UsuarioModificacionId=9` conservados | Grupo 2: PUT sin auditoría |
| L4 | 400 | 400 | Ninguno: `EstadoId` y `RegistroActual` siguen siendo obligatorios |
| L5 | 400 | 400 | Ninguno |
| L5b | 404 | 404 | Ninguno |
| L6 | 400 | 400 | Ninguno |
| N1 | 200, `limit=0` devuelve todos | 200, `Total: 2` | Ninguno: `limit=0` ya significaba sin límite |
| N2 | 200 (`limit=abc` se ignoraba) | 400 | Grupo 3 |
| N3 | 200 (`offset=-1` se ignoraba) | 400 | Grupo 3 |
| N4 | 404 (el separador de valores no tenía efecto) | 200, `Total: 1` | Grupo 4: `Id__in` con varios valores |
| N5 | 200, `Total: 0` (el separador se trataba como texto) | 200, `Total: 2` | Grupo 4: `__icontains` con varios valores es OR |
| N6 | No se probó | 200, `Total: 0` (el escape se trata como literal) | Grupo 4: escape de barra vertical |
| N7 | No se probó | 200, `Total: 1` | Regresión: filtro sin separador de valores |
| G3 | 500, `etapa=cancelacion` | 500, `etapa=cancelacion` | Ninguno |
| G4 | 500, `etapa=transporte`, `<filtros omitidos>` | 500, igual | Ninguno |

Hallazgos de esta verificación:

1. **`UsuarioCreacionId` ya no cambia por PUT (L3).** Antes pasaba de 7 a 99.
   Ahora el PUT responde 200 y el valor almacenado no cambia. El cambio es
   silencioso, como acordó el usuario (D2).
2. **Un PUT sin `Activo` ni `UsuarioModificacionId` conserva los valores (L3b).**
   La línea base no probó este caso. Según el proposal, antes el PUT escribía cero.
   Verificado solo con el PUT del service; el borrado lógico no se repitió.
3. **Los errores de paginación y de filtro son 400 (N2, N3, V4).** En `agora_mid`,
   `traducir` los muestra como el mensaje genérico de rechazo. El cambio de código de
   respuesta es **BREAKING** para los clientes, como indica el proposal.
4. **Las llamadas que fallan en `agora_mid` no cambiaron de mensaje.** El mensaje
   público sigue siendo genérico para 400, 404 y 500.

Restauración: los registros de esta ejecución se eliminaron con SQL dentro de
`cotizaciones_db`. Las dos tablas con datos (`hist_mst_solicitud_cotizacion` y
`mst_solicitud_cotizacion`) quedaron en 0 filas. Antes de la ejecución estaban en 0.
El CRUD se detuvo al terminar.

Revisión de `agora_mid` (tarea 5.4): `services/cotizaciones.go` y
`services/cotizaciones_test.go` no envían `UsuarioCreacionId` en el PUT ni `limit` u
`offset` en GetAll. No hay otros llamadores de estas funciones en el repositorio.
Por eso el cambio de paginación no afecta a `agora_mid` hoy. El proposal pide
revisar el cliente antes del despliegue; se mantiene esa revisión para cuando exista
un llamador.

## Pendiente

- Repetir esta verificación al aplicar los grupos 1 a 4, y comparar contra la
  línea base de las secciones 1 a 4.
- La verificación en vivo del CRUD de parámetros no está incluida.
