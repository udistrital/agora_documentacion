# Verificación de integración desde el MID: cotizaciones (03-12-2026)

Este documento registra la verificación en vivo del service de cotizaciones de
`agora_mid` (`services/cotizaciones.go`) contra el CRUD de cotizaciones. Cada
prueba ejecuta las funciones del service, no peticiones HTTP directas al CRUD.

## Entorno

- CRUD de cotizaciones en `localhost:8085`, con prefijo `/v1`. Su base de datos
  es el contenedor `cotizaciones_db` (`postgres:18`), aislado.
- Configuración: `CotizacionesCrudHost=http://localhost:8085/v1`.
- Las pruebas se ejecutaron con un archivo temporal dentro del paquete
  `services`, que se eliminó después. La suite `go test ./services/...` siguió en
  verde.

## 1. Lectura: `GetOneCotizaciones` y `GetAllCotizaciones`

| # | Llamada | ok | status | Resultado |
|---|---------|----|--------|-----------|
| V1 | `GetOneCotizaciones("hist_mst_solicitud_cotizacion/1")` | true | 200 | `target` recibe el sobre completo con claves `Data`, `Message`, `Status`, `Success`. |
| V2 | `GetOneCotizaciones("hist_mst_solicitud_cotizacion/999999")` | false | 404 | Error público neutro. `target` vacío. Un registro de log con `etapa=rechazo-http`, `host=localhost`, `puerto=8085`, `status=404`. |
| V3 | `GetAllCotizaciones` con `query`, `order`, `limit` y `sortby`, más un parámetro previo en el endpoint | true | 200 | `Total: 1`. |
| V4 | `GetAllCotizaciones` con un campo de filtro inexistente | false | 500 | Error público neutro. Un registro de log con `status=500`. |
| V5 | `GetOneCotizaciones("recurso_que_no_existe/1")` | false | 404 | Error público neutro. Un registro de log con `status=404`. |

## 2. Escritura: `PostCotizaciones` y `PutCotizaciones`

| # | Llamada | ok | status | Resultado |
|---|---------|----|--------|-----------|
| L1 | `PostCotizaciones` con payload completo | true | 201 | Crea `Id 2019`, con `Titulo=svc-post` y `UsuarioCreacionId=7`. |
| L2 | `GetOneCotizaciones` del `Id 2019` | true | 200 | Persiste `svc-post`. |
| L3 | `PutCotizaciones` completo, con `UsuarioModificacionId=9` y `UsuarioCreacionId=99` | true | 200 | `Titulo=svc-put`, `UsuarioModificacionId=9` y `UsuarioCreacionId=99`. El creador cambia. |
| L4 | `PutCotizaciones` con solo `{"Titulo": "solo-titulo"}` | false | 400 | Error público neutro. Un registro de log con `status=400`. El registro no cambia. |
| L5 | `PutCotizaciones` a `Id 999999` con payload completo | false | 404 | Error público neutro. Un registro de log con `status=404`. |
| L6 | `PostCotizaciones` con payload incompleto | false | 400 | Error público neutro. Un registro de log con `status=400`. |

En cada fallo hubo una sola entrada de log con `servicio=cotizaciones`, `host`,
`puerto` y estado remoto. Ninguna entrada incluyó payloads ni valores de filtros.

## 3. Hallazgos

1. **El PUT no conserva `UsuarioCreacionId` (L3).** El service es transporte y
   no lo protege. La capa de negocio de la historia de borrador debe leer el
   registro, conservar ese campo y enviar el objeto completo con `PutCotizaciones`.
2. **El PUT reemplaza el registro completo (L4).** Un payload parcial falla con
   400 y no modifica nada. Las actualizaciones parciales deben fusionarse antes
   de llamar al service.
3. **El sobre de respuesta llega completo al `target` (V1, V3).** El llamador
   debe leer `Data`.
4. **Un campo de filtro inexistente responde 500 con HTML (V4).** El service lo
   devuelve como `(false, 500, errPublico)` y no decodifica el cuerpo. La
   validación de nombres de campo corresponde a la capa de negocio.
5. **El mensaje público de rechazo es genérico (V2, L4, L5, L6).** Un 400, 404
   o 500 devuelve "No fue posible conectar con el servicio de cotizaciones".
   Viene de `traducir` en `services/http_utils.go`, que usa ese mensaje para
   todo rechazo HTTP. Es neutro, como exige el spec, pero no distingue
   "no existe" de "dato inválido".

## 4. Traducción de resultados, cancelación y logs (grupo 5)

Llamadas en vivo contra `localhost:8085`, desde el service:

| # | Llamada | ok | status | Resultado |
|---|---------|----|--------|-----------|
| G1 | `GetOneCotizaciones` id 999999 | false | 404 | Error público neutro; `target` vacío; log con `etapa=rechazo-http`. |
| G2 | `GetAllCotizaciones` con campo de filtro inexistente | false | 500 | Error público neutro; `target` vacío; log con `etapa=rechazo-http`. |
| G3 | `GetOneCotizaciones` con contexto cancelado | false | 500 | Log con `etapa=cancelacion`. |
| G4 | `GetAllCotizaciones` con filtro sensible hacia un puerto cerrado (8099) | false | 500 | Log con `etapa=transporte` y `?<filtros omitidos>`. El valor del filtro no aparece en el log. |

En G4 el log mostraba el query completo antes de la corrección. El error de
transporte de la librería incluye la URL, y `registrarLogs` la escribía tal
cual. La prueba `TestCotizacionesLogYErrorPublico` detectó el problema. Se
corrigió en `agora_mid:services/http_utils.go` (`causaSinFiltros`). Como esa
utilidad es compartida, la corrección también aplica a terceros y proveedores.

Las pruebas de traducción de resultados (204, 400, 404, 500, cuerpo truncado,
servidor cerrado) y de cancelación se ejecutaron con `httptest`, no en vivo.

## 5. Parámetros (grupo 6)

El CRUD de parámetros (`localhost:8083`) no estaba levantado durante la
verificación. Por eso la verificación del spec `parametros-crud-cliente` usa
servidores `httptest` que simulan las respuestas del CRUD. Las 10 pruebas nuevas en `agora_mid:services/parametros_spec_test.go` y las 3
existentes pasan sin cambios en `parametros.go`. Ningún requisito del spec carece de comportamiento
en el código, así que el spec no requirió correcciones.

Falta una verificación en vivo contra el CRUD de parámetros.

## Pendiente

- Los registros de prueba `Id 2019` (esta verificación) e `Id 2018` (de una
  verificación previa) siguen en `cotizaciones_db`. El CRUD no expone `DELETE`,
  así que la limpieza requiere SQL dentro del contenedor. No se eliminaron.
