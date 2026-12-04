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
| N4 | `GetAllCotizaciones` con `query=Id__in:102|999999` | false | 404 | El `|` no separa valores. El CRUD responde `incorrect parameter`. |
| N5 | `GetAllCotizaciones` con `query=Titulo__icontains:svc|zzz` | true | 200 | `Total: 0`. El `|` se trata como texto literal. |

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

## Pendiente

- Repetir esta verificación al aplicar los grupos 1 a 4, y comparar contra la
  línea base de las secciones 1 a 4.
- La verificación en vivo del CRUD de parámetros no está incluida.
