# Tasks

Los cambios al código de los recursos se aplican con scripts en `cotizaciones_crud:scripts/`. Ningún recurso se edita a mano.

Las pruebas no se escriben a mano en `tests/`. Se escriben como plantillas en el generador `cotizaciones_crud:scripts/generar_pruebas` (`main.go`, `capas.go` y `helpers.go`), y el generador las produce en `tests/`. Los archivos de `tests/` llevan la cabecera `NO EDITAR`. Por eso, este plan modifica `generar_pruebas` en cada grupo antes de cualquier cambio al código de los recursos.

Cada grupo sigue el mismo orden:

- **A. Modificar `generar_pruebas`.** Agregar a las plantillas las pruebas que describen el comportamiento del grupo.
- **B. Generar y observar rojo.** Ejecutar `go run ./scripts/generar_pruebas`, y correr las pruebas nuevas contra el código actual. Deben fallar por la razón esperada: un UPDATE que incluye una columna, un valor cero, una respuesta 200 donde se espera 400. Un fallo de compilación no cuenta. Las pruebas nuevas llevan el marcador de prueba en rojo (comentario en el código), y el marcador se quita cuando pasan.
- **C. Escribir el script del grupo.** El script tiene sus fixtures `testdata/antes` y `testdata/despues` (este último escrito a mano) y sus pruebas en `main_test.go`. Escribirlo no cambia el repositorio de los recursos.
- **D. Aplicar el script y observar verde.** Ejecutar el script sobre `cotizaciones_crud`, y verificar que las pruebas del grupo pasan, que `go build ./...` pasa, y que la suite no tiene regresiones.

Los grupos se ejecutan en orden. Cada grupo deja el repositorio compilando.

## Grupo 0: alinear modelos y controladores con el esquema sin commitear (prerrequisito)

Estado al 4 de diciembre: `cotizaciones_crud:database/agora_cotizaciones.{dbml,sql,svg}`, rama `feature/issue-90/ajustes-controlador`, tienen cambios sin commitear. Según el diff del `.dbml`, el esquema pasa de 20 tablas, 122 campos y 21 referencias a 23 tablas, 137 campos y 29 referencias. Cambios principales:

- Tablas nuevas `documento`, `documento_requerido` y `documento_cotizacion`.
- `solicitud_cotizacion_especificacion_tecnica` se reemplaza por `rel_mst_solicitud_cotizacion_documento`.
- Columnas de `mst_solicitud_cotizacion` que pasan de NOT NULL a nullable, y `plan_accion` que pasa de integer a text.
- Columnas nuevas `anterior_id` en los historiales y `respuesta_a_id` en `solicitud_cotizacion_observacion_proveedor_respuesta`.

Los conteos de recursos y de columnas de los grupos 1 a 5 (20 recursos, 22 modelos) deben recalcularse después de este grupo.

- [x] 0.1 Alcance confirmado el 4 de diciembre: las 4 tablas nuevas tienen modelo y controlador. `solicitud_cotizacion_especificacion_tecnica` sale del esquema y se quitó con su controlador, pruebas y ruta.
- [x] 0.0 Recrear `cotizaciones_db` (contenedor `cotizaciones_db`, base `postgres`, esquema `cotizaciones`) con `database/agora_cotizaciones.sql`. Verificación: 23 tablas. El respaldo previo se descartó por indicación del usuario. La base no tiene datos de prueba, porque el `.sql` no tiene `INSERT`.
- [x] 0.2 Modelos y controladores alineados con el esquema. Se corrigieron `hist_mst_solicitud_cotizacion` (`plan_accion`, `anterior_id`, nulabilidad), `hist_mst_cotizacion` (`anterior_id`) y `solicitud_cotizacion_observacion_proveedor_respuesta` (`respuesta_a_id`). Se crearon los modelos y controladores de `documento`, `documento_requerido`, `documento_cotizacion` y `rel_mst_solicitud_cotizacion_documento`, con sus rutas. `go build ./...` y `go vet ./...` pasan. `generar_pruebas` regeneró las pruebas sin advertencias, salvo la de `respuesta_a_id` (ver 0.5).
- [x] 0.3 `go test ./scripts/... -count=1` pasa. `corregir_sort` ejecutado de nuevo no cambia el repositorio. `migrar_opcionales` no produjo cambios, y solo advirtió sobre `Fecha`.
- [x] 0.4 Pruebas unitarias pasan. Pruebas de integración: 337 pasan y 26 fallan. Los 26 fallan en la comprobación "usuario_creacion_id se actualiza con el valor enviado" de `ProbarPut` (`tests/helpers/verificaciones.go`, generado desde `scripts/generar_pruebas/helpers.go`). Es un defecto del helper, no del esquema: `Fila` decodifica la fila con `row_to_json`, así que los números llegan como `float64` y `fmt.Sprint` los imprime como `9.99999999e+08`, mientras el valor enviado (`IdInexistente`, `int`) se imprime como `999999999`. El helper y su plantilla son idénticos a `HEAD`. Pendiente: corregir la comparación en el helper.
- [x] 0.5 `respuesta_a_id` pasa a nullable (decisión del 4 de diciembre). El `.sql` y el `.dbml` se editaron en `cotizaciones_crud:database/`, la base se recreó y el modelo tiene `null`. Un registro sin respuesta padre es la raíz de la cadena.
- [x] 0.6 `FechaModificacion` se mantiene como primitivo. `UsuarioModificacionId` se cambió a `*int` (opcional, como `UsuarioCreacionId`) el 5 de diciembre, con `scripts/migrar_opcionales` después de quitarlo de `ignorar.conf`. Un POST sin ese campo ahora guarda NULL, no 0. Verificado con la prueba generada `TestPostMstSolicitudCotizacionOpcionalesOmitidos` y la suite completa.
- [x] 0.7 Swagger regenerado con `bee generate docs` y `GOROOT=/usr/local/go` (sin esa variable, bee falla al buscar el toolchain). Quedan 46 rutas; se quitó `solicitud_cotizacion_especificacion_tecnica` y se agregaron los 4 recursos nuevos. `database/agora_cotizaciones.svg` sigue siendo de las 13:20 y no se regeneró: requiere un CLI de dbml por `npx`.

## Grupo 1: `UsuarioCreacionId` inmutable (C1; D1 y D2)

Estado: completado el 4 de diciembre. Rojo: 202 pruebas unitarias y 72 de integración fallaron antes del cambio, por la razón esperada. Verde: 2022 unitarias y 409 de integración pasan. Notas: `ProbarPut` (helper) compara el valor persistido en vez de exigir el valor enviado. El PUT limpia el puntero de `UsuarioCreacionId` antes de decodificar, porque `json.Unmarshal` escribe sobre punteros existentes.

### A. Modificar `generar_pruebas`

- [x] 1.A.1 `capas.go`, plantilla de `Test<E><Campo>Update`: `omitido` y `null` verifican que la columna `usuario_creacion_id` no se envía. `valor` verifica que se envía cuando el almacenado es null (D1). Nuevo caso `almacenado`: no se envía cuando el almacenado no es null (D2).
- [x] 1.A.2 `capas.go`, plantilla de PUT de controlador: `TestPut<E>OpcionalesOmitidos` y `TestPut<E>OpcionalesNull` marcan `usuario_creacion_id` con `NoEnviada`. Nueva `TestPut<E>UsuarioCreacionIdInmutable`.
- [x] 1.A.3 `main.go` y `helpers.go`, integración: `ProbarPut` no reemplaza un `usuario_creacion_id` no null (D2) y toma el valor enviado cuando el almacenado es null (D1). Nueva `Test<E>UsuarioCreacionIdInmutable` con `ProbarUsuarioCreacionInmutable`.
- [x] 1.A.4 `helpers.go`: `CampoOpcional` gana `NoEnviada`, y los helpers generados ganan `VerificarColumnaNoEnviada`.

### B. Generar y observar rojo

- [x] 1.B.1 `go run ./scripts/generar_pruebas` regenera `tests/`. Verificación: `go vet ./tests/...` pasa; los archivos cambiados corresponden a las entidades con `UsuarioCreacionId`.
- [x] 1.B.2 Unitarias contra el código actual: fallan `TestMstSolicitudCotizacionUsuarioCreacionIdUpdate/{omitido,null,almacenado}`, `TestPutMstSolicitudCotizacionOpcionalesOmitidos` y `TestPutMstSolicitudCotizacionUsuarioCreacionIdInmutable`, con "La sentencia incluye la columna usuario_creacion_id y no debía".
- [x] 1.B.3 Integración contra `cotizaciones_db`: falla `TestMstCotizacionUsuarioCreacionIdInmutable` y las demás entidades, con "se esperaba 1 y se obtuvo 9.99999999e+08".

### C. Escribir el script

- [x] 1.C.1 `scripts/corregir_auditoria/testdata/antes` y `despues` de `mst_solicitud_cotizacion`. `despues` se escribió a mano.
- [x] 1.C.2 `main_test.go`: reproducción de `despues`, idempotencia, advertencia ante un `Put` no reconocido. Antes de `main.go`, fallan con `undefined: corregirRaiz`.
- [x] 1.C.3 `main.go`: quita `UsuarioCreacionId` de las columnas por defecto, agrega la regla de D1 y D2 en `UpdateXById`, y fusiona el cuerpo con el registro almacenado en `Put`. Las pruebas de 1.C.2 pasan.
- [x] 1.C.4 `README.md` del script, siguiendo `corregir_sort/README.md`.

### D. Aplicar el script y observar verde

- [x] 1.D.1 Aplicar `go run ./scripts/corregir_auditoria` sobre `cotizaciones_crud`. Verificación: `go build ./...` pasa.
- [x] 1.D.2 Verificación: las pruebas de 1.B pasan en unitarias (`go test ./tests/unitarias/... -count=1`) y en integración.

## Grupo 2: `Activo` y `UsuarioModificacionId` conservados en PUT (C2; D3)

Estado: completado el 4 de diciembre, en el mismo cambio de script que el grupo 1 (`scripts/corregir_auditoria`). POST ya no guarda 0 en `UsuarioModificacionId` cuando no se envía: el campo es opcional desde el 5 de diciembre (ver 0.6).

### A. Modificar `generar_pruebas`

- [x] 2.A.1 `capas.go`: `Test<E>PutAuditoriaConservada` para las entidades con `Activo` y `UsuarioModificacionId` (`AuditoriaPut` en `main.go`). Registro con `activo=true` y `usuario_modificacion_id=7`; PUT sin esos campos; el UPDATE debe enviar `true` y `7`.
- [x] 2.A.2 `main.go`: `Test<E>AuditoriaConservadaIntegracion`. PUT sin `Activo` ni `UsuarioModificacionId` conserva los valores en la base.

### B. Generar y observar rojo

- [x] 2.B.1 `go run ./scripts/generar_pruebas`. Verificación: `grep -l "AuditoriaConservada" tests/unitarias/controladores/*_test.go | wc -l` devuelve 20.
- [x] 2.B.2 Unitarias contra el código actual: falla `TestPutMstSolicitudCotizacionAuditoriaConservada` con "Se esperaba true en activo y se envió false".
- [x] 2.B.3 Integración contra `cotizaciones_db`: confirmar el rojo de 2.A.2.

### C. Escribir el script

- [x] 2.C.1 Confirmar con `database/agora_cotizaciones.sql` qué columnas NOT NULL sin valor por defecto tienen los recursos con PUT, y anotar la lista en `design.md`.
- [x] 2.C.2 Agregar a `scripts/corregir_auditoria/testdata` el caso de `validacion_ordenador`, con un PUT que omite `activo` y `usuario_modificacion_id`. `despues` se escribe a mano.
- [x] 2.C.3 `main_test.go`: el caso nuevo produce `despues`. Falla antes del cambio en `main.go` si no está cubierto.
- [x] 2.C.4 `main.go`: extender si algún `Put` no cubre `Activo` o `UsuarioModificacionId`.

### D. Aplicar el script y observar verde

- [x] 2.D.1 Aplicar `go run ./scripts/corregir_auditoria` sobre `cotizaciones_crud`. Verificación: `go build ./...` pasa.
- [x] 2.D.2 Verificación: las pruebas de 2.B pasan en unitarias e integración, y las del grupo 1 siguen en verde.

## Grupo 3: paginación inválida responde 400 (C3)

Estado: completado el 4 de diciembre. Rojo: en unitarias de controlador fallaron 23 pruebas `GetAllPaginacionInvalida` (115 subcasos) con 200 donde se esperaba 400; en integración fallaron las pruebas `GetAllLimitNegativo` (verificado con los controladores anteriores al grupo 3). Verde: 2209 unitarias y 455 de integración pasan. Notas: `limit=0` significa sin límite (decisión del 4 de diciembre). La ORM trata 0 como valor por defecto, así que el controlador lo traduce a -1. Se corrige el texto de `@Param limit` y `offset` en Swagger pendiente (grupo 5).

### A. Modificar `generar_pruebas`

- [x] 3.A.1 `capas.go`: en `_validacion_test.go`, una prueba por recurso: `limit=-1`, `limit=abc`, `offset=-1` y `offset=abc` responden 400 con JSON institucional, sin consultar la base. `limit=0` responde 200 sin límite de registros.
- [x] 3.A.2 `capas.go`: sin parámetros, `GetAll` responde 200 con `limit` 10 y `offset` 0.
- [x] 3.A.3 `main.go`: integración, `limit=0` devuelve todos los registros contra la base real, y `limit=-1` responde 400.

### B. Generar y observar rojo

- [x] 3.B.1 `go run ./scripts/generar_pruebas`.
- [x] 3.B.2 Unitarias contra el código actual: fallan con 200 donde se espera 400.
- [x] 3.B.3 Integración contra `cotizaciones_db`: confirmar el rojo de 3.A.3.

### C. Escribir el script `corregir_paginacion`

- [x] 3.C.1 `testdata/antes` y `despues`, con un `GetAll` y el archivo `controllers/paginacion.go` esperado. `despues` se escribe a mano.
- [x] 3.C.2 `main_test.go`: reproducción de `despues`; crea `paginacion.go` solo si no existe; idempotencia; advertencia ante un `GetAll` sin `GetInt64("limit")`. Antes de `main.go`, fallan.
- [x] 3.C.3 `main.go`. Las pruebas de 3.C.2 pasan.
- [x] 3.C.4 `README.md` del script.

### D. Aplicar el script y observar verde

- [x] 3.D.1 Aplicar `go run ./scripts/corregir_paginacion` sobre `cotizaciones_crud`. Verificación: `go build ./...` pasa, y `grep -r 'GetInt64("limit")' controllers/` no encuentra resultados.
- [x] 3.D.2 Verificación: las pruebas de 3.B pasan en unitarias e integración.

## Grupo 4: filtros con `|` y campo inexistente (C4, C5 y C6; D4 y D5)

Estado: completado el 4 de diciembre. Rojo: en unitarias de modelo, el campo inexistente hacía panic (`unknown field/column name`), `Id__in` y `__icontains` con `|` no tenían efecto, y en la capa de controlador el campo inexistente respondía 500. Verde: 2367 unitarias y 514 de integración pasan.

Desviaciones del diseño, registradas aquí:

- `ErrFiltroInvalido` vive en `models/errores_filtro.go`, como prerrequisito, igual que `ErrSortInvalido`. Así la fase roja compila y falla por comportamiento. `corregir_filtros` crea solo `models/filtros.go`.
- `construirCondicion` recibe también el tipo del modelo (`reflect.Type`), además del `query`. Sin el tipo no puede validar campos.
- El script ajusta además el controlador: el error 400 de `GetAll` incluye `ErrFiltroInvalido`, y `@Param query` documenta la sintaxis. La tabla de `design.md` no lo incluía.
- Un sufijo de operador que la ORM tiene pero no está en `operadoresFiltro` se busca como campo, y responde 400. La lista cubre los operadores de beego v2.3.10.
- Las pruebas de OR y de escape solo se generan para entidades con un campo de texto. `MstSolicitudCotizacion`, por ejemplo, no tiene ninguno.
- `models/filtros.go` se crea una vez. Si ya existe, el script no lo sobrescribe.

### A. Modificar `generar_pruebas`

- [x] 4.A.1 `capas.go`, unitarias de modelo: `Test<E>GetAllFiltroInexistente` (error sin consultar la base; D4), `Test<E>GetAllFiltroIn` (`Id__in:1|2` produce `IN` con dos valores), `Test<E>GetAllFiltroOr` (`__icontains` con `|` produce `OR` entre dos `LIKE`), `Test<E>GetAllFiltroEscape` (`\|` es literal; D5), `Test<E>GetAllFiltroAnd` (varias claves combinadas con AND), `Test<E>GetAllFiltroSinPipe` (un valor sin `|` produce el SQL anterior).
- [x] 4.A.2 `capas.go`, unitarias de controlador: `Test<E>GetAllFiltroInexistente400` (400 JSON, sin consulta).
- [x] 4.A.3 `main.go`, integración: `Test<E>GetAllFiltroIn`, `Test<E>GetAllFiltroIcontainsOr` y `Test<E>GetAllFiltroInexistente400` con datos reales.
- [x] 4.A.4 `capas.go`, Swagger: `Test<E>SwaggerFiltros` lee el comentario `@Param query` del controlador y verifica la sintaxis de `|`, `\|` y la diferencia de mayúsculas.

### B. Generar y observar rojo

- [x] 4.B.1 `go run ./scripts/generar_pruebas`.
- [x] 4.B.2 Unitarias contra el código actual: fallan porque `|` no tiene efecto y el campo inexistente responde 500.
- [x] 4.B.3 Integración contra `cotizaciones_db`: confirmar el rojo de 4.A.3.

### C. Escribir el script `corregir_filtros`

- [x] 4.C.1 `testdata/antes` y `despues`, con un `GetAllX` y el archivo `models/filtros.go` esperado. `despues` se escribe a mano.
- [x] 4.C.2 `main_test.go`: reproducción de `despues`; crea `filtros.go` solo si no existe; idempotencia; advertencia ante un `GetAllX` sin el bucle esperado. Antes de `main.go`, fallan.
- [x] 4.C.3 `main.go`: `construirCondicion` con `And`, `OrCond` para `__contains` e `__icontains`, `IN` para `__in`, escape `\|` y validación de campo con reflexión.
- [x] 4.C.4 `main_test.go`: regresión, un `GetAll` sin `|` produce el mismo SQL que antes.
- [x] 4.C.5 `README.md` del script.
- [x] 4.C.6 `main.go` agrega la documentación de `@Param query` en los 20 controladores (sintaxis de `|`, `\|` y diferencia de mayúsculas). Se prueba con la prueba de 4.A.4.

### D. Aplicar el script y observar verde

- [x] 4.D.1 Aplicar `go run ./scripts/corregir_filtros` sobre `cotizaciones_crud`. Verificación: `go build ./...` pasa.
- [x] 4.D.2 Verificación: las pruebas de 4.B pasan en unitarias e integración, y la prueba de Swagger de 4.A.4 pasa en los 20 controladores.

## Grupo 5: verificación de integración

- [x] 5.1 Suite completa: `go build ./...`, `go vet ./...`, `go test ./scripts/... -count=1`, `go test ./tests/unitarias/... -count=1` y `go test ./tests/integracion/... -count=1` con las variables `COTIZACIONES_CRUD_PG*` apuntando a `cotizaciones_db`. Verificación: todos pasan, o cada fallo ajeno se informa por nombre.
- [x] 5.2 Repetir en vivo las llamadas de la verificación del 3 de diciembre (V1 a V5, L1 a L6, G1 a G4) y los casos nuevos. Verificación: los resultados se registran en `commentarios/verificacion/` con fecha nueva; el registro del 3 de diciembre no se modifica.
- [x] 5.3 Restaurar los registros modificados y anotar cada restauración. Verificación: el registro tiene una línea por restauración.
- [x] 5.4 Revisar `agora_mid` para confirmar que el cliente de cotizaciones no depende de la paginación inválida ni envía `UsuarioCreacionId` en el PUT. Verificación: `grep` en `services/cotizaciones.go` y en sus pruebas, con el resultado anotado.

## Grupo 5: verificación de integración

Estado: completado el 4 de diciembre, salvo la nota de 5.2.

- [x] 5.1 Suite completa: `go build ./...`, `go vet ./...`, `go test ./scripts/... -count=1`, `go test ./tests/unitarias/... -count=1` y `go test ./tests/integracion/... -count=1` con las variables `COTIZACIONES_CRUD_PG*` apuntando a `cotizaciones_db`. Resultado: build y vet pasan; gofmt sin archivos pendientes; 2367 pruebas unitarias y de scripts pasan; 514 de integración pasan. Las pruebas generadas coinciden con el generador (`go run ./scripts/generar_pruebas` no produce diferencias).
- [x] 5.2 Verificación en vivo, registrada en `commentarios/verificacion/verificacion_04-12-2026.md`, sección 7. Se repitieron V1 a V5, L1 a L6, G1 a G4, N1 a N7 y L3b. El registro de la línea base (secciones 1 a 6) no se modificó. El registro del 3 de diciembre tampoco.
- [x] 5.3 Restaurar los registros modificados y anotar cada restauración. Resultado: las ejecuciones de la línea base y de la verificación posterior se eliminaron con SQL dentro de `cotizaciones_db`. Las dos tablas con datos quedaron en 0 filas, como estaban antes. Ver la sección 6 y la sección 7 de `verificacion_04-12-2026.md`.
- [x] 5.4 Revisión de `agora_mid`: `services/cotizaciones.go` y `services/cotizaciones_test.go` no envían `UsuarioCreacionId` en PUT ni `limit` u `offset` en GetAll. No hay otros llamadores en el repositorio. Resultado anotado en la sección 7 de `verificacion_04-12-2026.md`.

## Workflow follow-up

- Proponer al usuario el commit de los cambios con su comando exacto. Requiere dos confirmaciones separadas (`git-safety.md`).
- Registrar la verificación del grupo 5 en `docs/integracion-mid/README.md` cuando el usuario lo indique. Pendiente.
- Estado de Git en `cotizaciones_crud`, rama `feature/issue-90/ajustes-controlador`. Kiro no ha ejecutado comandos que cambien el estado de Git. El historial tiene commits del usuario posteriores a la línea base: `789810f`, `fa7ffa2`, `52930c5` (corregir_auditoria), `2a704b1` (corregir_paginacion) y `4aa22aa` (README de scripts). Sin commit siguen el grupo 4 (`models/filtros.go`, `models/errores_filtro.go`, `scripts/corregir_filtros/`, `scripts/generar_pruebas/filtros.go` y sus modificaciones), la actualización de `@Param` de paginación en los controladores, y la documentación del 4 de diciembre. Pendiente de decisión del usuario, con las dos confirmaciones de `git-safety.md`.
