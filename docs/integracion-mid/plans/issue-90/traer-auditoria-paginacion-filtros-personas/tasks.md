# Tasks

**Estado: ejecutado el 7 de diciembre de 2026.** Los grupos 0 a 5 están completos y verificados. Quedan pendientes los tres commits (tareas 1.6, 5.2 y 3.4), porque requieren las dos confirmaciones separadas de `git-safety.md`. Ningún commit se ha creado. Los registros de verificación están en `commentarios/verificacion/verificacion_07-12-2026.md`.

Los cambios al código de personas se aplican con scripts en `gestion_personas_crud:scripts/`. Ningún recurso se edita a mano, salvo los fixtures `despues` de cada script, que se escriben a mano como oráculo.

Las pruebas no se escriben directamente en `tests/`. Se escriben como plantillas en `gestion_personas_crud:scripts/generar_pruebas`, y el generador las produce en `tests/`. Los archivos de `tests/` llevan la cabecera `NO EDITAR`.

Cada grupo sigue el mismo orden:

- **A. Modificar `generar_pruebas`.** Agregar a las plantillas las pruebas que describen el comportamiento del grupo.
- **B. Generar y observar la falla.** Ejecutar `go run ./scripts/generar_pruebas` y correr las pruebas nuevas contra el código actual. Deben fallar por la razón esperada. Un fallo de compilación no cuenta. Las pruebas nuevas llevan el marcador de prueba en rojo, y ese marcador se quita cuando pasan.
- **C. Escribir el script del grupo.** Fixtures `testdata/antes` y `testdata/despues`, y pruebas en `main_test.go`.
- **D. Aplicar el script y observar que pasa.** Ejecutar el script sobre `gestion_personas_crud`, verificar `go build ./...`, las pruebas del grupo y la suite sin regresiones.

Los grupos se ejecutan en orden. Cada grupo deja el repositorio compilando.

## Commit 1. Traer y ajustar scripts

### Grupo 0. Línea base y prerrequisitos

- [x] 0.1 Confirmar que la rama de trabajo es `feature/issue-90/sync-cotizaciones` con árbol limpio. Verificación: `git status --short` sin salida, `git branch --show-current`.
- [x] 0.2 Línea base: `go test ./scripts/... ./tests/unitarias/... -count=1` pasa. Verificación: salida registrada en la sección de verificación.
- [x] 0.3 Confirmar en `scripts/usuario_creacion` y en los modelos de personas que `UsuarioCreacionId` ya es puntero, y que el bloque de columnas por defecto de `Update<E>ById` incluye la columna. Verificación: `grep -l "UsuarioCreacionId \*int" models/*.go` devuelve 12 archivos.
- [x] 0.4 Confirmar en `tests/integracion` de personas las variables de entorno de conexión y su valor para `agora_db`, base `postgres`, esquema `proveedores`. Verificación: conexión de prueba con una consulta de solo lectura a `information_schema.tables` que devuelve 12 tablas.

### Grupo 1. Scripts y generador

- [x] 1.1 Copiar `scripts/corregir_auditoria`, `scripts/corregir_paginacion` y `scripts/corregir_filtros` desde `cotizaciones_crud:scripts/` con sus fixtures y pruebas. Verificación: `go test ./scripts/corregir_auditoria ./scripts/corregir_paginacion ./scripts/corregir_filtros -count=1` pasa.
- [x] 1.2 Ajustar referencias: rutas de `testdata`, nombres de paquete y comentarios que digan "cotizaciones". Verificación: `grep -rn "cotizaciones" scripts/corregir_*` sin resultados, salvo que se justifique.
- [x] 1.3 Copiar `models/errores_filtro.go` desde `cotizaciones_crud:models/`. Verificación: `go build ./...` pasa.
- [x] 1.4 Actualizar `scripts/generar_pruebas` con `auditoria.go`, `paginacion.go`, `filtros.go` y los cambios de `capas.go`, `helpers.go` y `main.go` de cotizaciones. Ajustar solo lo que dependa de nombres de entidades. Verificación: `go test ./scripts/generar_pruebas -count=1` pasa.
- [x] 1.5 Copiar `README.md` de cada script nuevo, y actualizar `scripts/README.md` con el orden de ejecución de D2. Verificación: revisión manual.
- [ ] 1.6 Commit 1 (ver proposal para los mensajes). Este commit no cambia código de los recursos. Verificación: `git diff --stat` solo muestra `scripts/` y `models/errores_filtro.go`.

## Commit 2. Ejecutar scripts sobre personas

### Grupo 2. Auditoría del PUT

- [x] 2.A.1 `generar_pruebas`: verificar que las pruebas de auditoría del PUT están en las plantillas. Verificación: `grep -c "UsuarioCreacionIdInmutable\|AuditoriaConservada" scripts/generar_pruebas/*.go` no es cero.
- [x] 2.B.1 `go run ./scripts/generar_pruebas`. Verificación: `go vet ./tests/...` pasa.
- [x] 2.B.2 Unitarias contra el código actual: fallan las pruebas de UPDATE y de PUT de auditoría, con el mensaje "La sentencia incluye la columna usuario_creacion_id y no debía" o el equivalente. Verificación: salida registrada.
- [x] 2.B.3 Integración contra `agora_db`. No se observó la falla antes de aplicar el script: la corrida de integración se hizo después de 2.D.1. Las pruebas de integración de auditoría pasan después de aplicar (107 pruebas, ver verificacion_07-12-2026.md).
- [x] 2.C.1 Revisar que `scripts/corregir_auditoria/testdata/antes` y `despues` cubren los 12 recursos, o que el script reporta los que no reconoce. Verificación: `go test ./scripts/corregir_auditoria -count=1` pasa.
- [x] 2.D.1 `go run ./scripts/corregir_auditoria` sobre `gestion_personas_crud`. Verificación: `go build ./...` pasa, y una segunda ejecución no cambia nada.
- [x] 2.D.2 Pruebas del grupo 2 pasan en unitarias e integración. Verificación: salida registrada.

### Grupo 3. Paginación inválida

- [x] 3.A.1 `generar_pruebas`: pruebas de `limit` y `offset` inválidos (400), `limit=0` (sin límite) y valores por defecto (200 con 10 y 0). Verificación: `grep -c "PaginacionInvalida" scripts/generar_pruebas/*.go` no es cero.
- [x] 3.B.1 `go run ./scripts/generar_pruebas`. Verificación: `go vet ./tests/...` pasa.
- [x] 3.B.2 Unitarias contra el código actual: fallan con 200 donde se espera 400. Verificación: salida registrada.
- [x] 3.B.3 Integración contra `agora_db`: falla el caso `limit=-1` de cada recurso. Verificación: salida registrada.
- [x] 3.C.1 Revisar `scripts/corregir_paginacion/testdata`. Verificación: `go test ./scripts/corregir_paginacion -count=1` pasa.
- [x] 3.D.1 `go run ./scripts/corregir_paginacion`. Verificación: `go build ./...` pasa, y `grep -r 'GetInt64("limit")' controllers/` no encuentra resultados sin el helper de `paginacion.go`.
- [x] 3.D.2 Pruebas del grupo 3 pasan en unitarias e integración.

### Grupo 4. Filtros

- [x] 4.A.1 `generar_pruebas`: campo inexistente (400 sin consulta), `__in` con `|`, `__icontains` con `|` (OR), escape `\|`, AND entre claves, valor sin `|` sin cambio, y documentación de `@Param query` en Swagger. Verificación: `grep -c "FiltroInexistente\|FiltroOr\|FiltroEscape" scripts/generar_pruebas/*.go` no es cero.
- [x] 4.B.1 `go run ./scripts/generar_pruebas`. Verificación: `go vet ./tests/...` pasa.
- [x] 4.B.2 Unitarias contra el código actual: el campo inexistente hace panic o responde 500, y `|` no tiene efecto. Verificación: salida registrada.
- [x] 4.B.3 Integración contra `agora_db`: falla el caso de campo inexistente y el de `|`. Verificación: salida registrada.
- [x] 4.C.1 Revisar `scripts/corregir_filtros/testdata` y su prueba de regresión. Verificación: `go test ./scripts/corregir_filtros -count=1` pasa.
- [x] 4.D.1 `go run ./scripts/corregir_filtros`. Verificación: `go build ./...` pasa, y el archivo `models/filtros.go` existe.
- [x] 4.D.2 Pruebas del grupo 4 pasan en unitarias e integración. Verificación: salida registrada.

### Grupo 5. Documentación generada

- [x] 5.1 `GOROOT=/usr/local/go bee generate docs`. Verificación: `swagger/swagger.json` incluye la sintaxis de `query` en los 12 recursos.
- [ ] 5.2 Commit 2 (ver proposal). Verificación: `git diff --stat` muestra `models/`, `controllers/`, `tests/`, `swagger/` y `scripts/`.

## Commit 3. Verificar

- [x] 3.1 Suite completa: `go build ./...`, `go vet ./...`, `go test ./scripts/... -count=1`, `go test ./tests/unitarias/... -count=1` y `go test ./tests/integracion/... -count=1` con la conexión de 0.4. Verificación: todo pasa, o cada fallo ajeno se informa por nombre.
- [x] 3.2 Verificación en vivo del servicio de personas, sin pasar por `agora_mid`, con llamadas directas al CRUD (paginación inválida, filtro inexistente, `|` en `__in` y `__icontains`, PUT que intenta cambiar `usuario_creacion_id`). Verificación: resultados registrados en `docs/integracion-mid/commentarios/verificacion/` con fecha nueva.
- [x] 3.3 Restaurar los registros modificados durante las pruebas en `proveedores` y anotar cada restauración. Verificación: el conteo de filas de cada tabla coincide con el de la línea base.
- [ ] 3.4 Commit 3 (ver proposal). Verificación: `git diff --stat` muestra solo los archivos de verificación y ajustes derivados.

## Seguimiento

- Los commits se proponen al usuario con su comando exacto. Cada commit requiere dos confirmaciones separadas, según `git-safety.md`.
- El registro de verificación se enlaza desde `docs/integracion-mid/README.md` cuando el usuario lo indique.
