# Design

## Contexto observado

Inspección de solo lectura de `gestion_personas_crud` (rama `feature/issue-90/sync-cotizaciones`, commit `ebbe71b`, árbol limpio):

| Elemento | Observado en personas | Referencia en cotizaciones |
|---|---|---|
| Modelos de entidad | 12 (`models/<tabla>.go`), más `fecha.go` y `orden.go` | 22 modelos |
| Modelos con `UsuarioCreacionId` | 12 | 20 |
| Controladores con `GetInt64("limit")` | 12 | 20 |
| Controladores con bucle de `query` | 12 | 20 |
| Modelo `errores_filtro.go` | ausente | presente |
| `orden.go` (`ErrSortInvalido`) | presente, creado por `corregir_sort` | presente |
| Scripts | `corregir_sort`, `errores_persistencia`, `generar_pruebas`, `migrar_opcionales`, `usuario_creacion`, `validar_id`, `validar_obligatorios` | además `corregir_auditoria`, `corregir_filtros`, `corregir_paginacion` |
| Generador de pruebas | `capas.go`, `helpers.go`, `main.go`, `main_test.go` | además `auditoria.go`, `filtros.go`, `paginacion.go` |
| Tablas en `proveedores` (`agora_db`, base `postgres`) | 12 | no aplica |

Línea base antes de cambios: `go test ./scripts/... ./tests/unitarias/...` pasa en personas.

## Decisiones

### D1. `usuario_creacion` se mantiene y se ejecuta antes de `corregir_auditoria`

`corregir_auditoria` asume que `UsuarioCreacionId` ya es un puntero. El script `usuario_creacion` de personas genera ese puntero y la columna de actualización. El README de `cotizaciones_crud:scripts/corregir_auditoria` documenta esa dependencia. `usuario_creacion` no se reemplaza.

### D2. Orden de scripts en personas

El orden de ejecución es:

1. `corregir_sort` (ya aplicado en personas; no se vuelve a ejecutar).
2. `usuario_creacion` (ya aplicado; se verifica).
3. `corregir_auditoria`.
4. `corregir_paginacion`.
5. `corregir_filtros`. Requiere `models/errores_filtro.go` antes de ejecutarse.

Después de cada script: `go build ./...`.

### D3. Prerrequisito de filtros

`models/errores_filtro.go` se copia desde `cotizaciones_crud:models/errores_filtro.go`. Es el mismo prerrequisito que `ErrSortInvalido` en `orden.go`. Así la fase de prueba compila y falla por comportamiento, no por símbolo faltante.

### D4. Generador de pruebas

`scripts/generar_pruebas` de personas toma los generadores de cotizaciones (`auditoria.go`, `paginacion.go`, `filtros.go`) y los cambios de `capas.go`, `helpers.go` y `main.go` que los acompañan. Los archivos de cotizaciones tienen las correcciones del 4 de diciembre, que incluyen:

- `ProbarPut` compara el valor persistido, no el valor enviado. Así no falla por la diferencia `float64` y `int` de `row_to_json`.
- `CampoOpcional` con `NoEnviada`.

Las plantillas se adaptan a las entidades de personas solo donde difieran. No se cambian nombres de entidades ni de rutas.

### D5. Fases de prueba antes de aplicar

Para cada grupo, las pruebas se generan y se ejecutan contra el código actual antes de aplicar el script. Deben fallar por el comportamiento esperado: UPDATE con la columna incluida, valor cero en lugar de conservar el almacenado, 200 donde se espera 400, panic o 500 en filtros. Un error de compilación no cuenta como fase válida.

### D6. Pruebas de integración

Las pruebas de integración usan la base `postgres` de `agora_db`, esquema `proveedores`, con las variables de entorno que use el paquete `tests/integracion` de personas. Antes de correrlas se confirma el nombre de cada variable con su código. Las pruebas limpian sus registros. Si una prueba modifica un registro existente, se restaura y se anota.

### D7. Agrupación de commits

Tres commits, con los nombres:

1. **Traer y ajustar scripts:** scripts, prerrequisito de filtros y generador. Las pruebas de los scripts pasan con su propio `testdata`.
2. **Ejecutar scripts:** cambios generados en `models/`, `controllers/` y `tests/`, más `filtros.go`, `paginacion.go` y la documentación de Swagger regenerada con `bee generate docs`.
3. **Verificar:** registro de verificación en vivo, y ajustes que surjan de ella.

Ningún commit se crea sin que el usuario confirme dos veces, según `git-safety.md`. El estado de Git no se modifica en esta etapa.

## Riesgos

- **Script no reconocido.** Si un `Put` o un bloque de filtros de personas tiene un patrón distinto, el script lo omite y lo advierte por `stderr`. Esas entidades se corrigen a mano antes de volver a ejecutar, y se anota en `design.md`.
- **Base compartida.** `agora_db` tiene otras bases. Las pruebas solo se conectan a `postgres`, esquema `proveedores`.
- **Swagger.** `bee generate docs` requiere `GOROOT=/usr/local/go` en este equipo.
