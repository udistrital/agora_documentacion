# Design

## Context

El CRUD usa beego v2.3.10 y el ORM de beego (`cotizaciones_crud:go.mod`). Cada uno de los 20 recursos tiene un controlador `GetAll`, `Put` y `Post`, y un modelo con `GetAllX`, `UpdateXById` y funciones de filtros. El código sigue la forma que genera bee v2.3.0, con ediciones propias.

Puntos del código que sostienen el diseño:

- `models/mst_solicitud_cotizacion.go:UpdateMstSolicitudCotizacionById`: si no se pasan columnas, usa `Activo`, `FechaModificacion`, `UsuarioModificacionId` y `UsuarioCreacionId`. Los 20 modelos con `UsuarioCreacionId` siguen este patrón.
- `controllers/validacion_ordenador.go:Put`: valida solo `Observaciones` con `obligatoriosValidacionOrdenador`, y luego llama `UpdateValidacionOrdenadorById`.
- Los controladores separan `query` por `,` y `:` (`strings.SplitN`). El valor llega al modelo sin cambios, así que `|` no necesita tratamiento en el controlador.
- Los modelos aplican `qs.Filter(k, v)` por cada clave en `GetAllX`.
- `orm.QuerySeter.SetCond` reemplaza todas las condiciones previas (`beego/v2@v2.3.10/client/orm/orm_queryset.go`). Por eso un OR no puede añadirse después de los `Filter`.
- `models/*.go:construirOrden` ya valida campos de orden por reflexión. El mismo enfoque sirve para validar filtros.
- `cotizaciones_crud:scripts/corregir_sort` transforma código de bee con un script Go autocontenido, fixtures de antes y después, pruebas de idempotencia y advertencias para los patrones no reconocidos. Es el modelo para los nuevos scripts.

Ver `proposal.md` para el motivo del cambio.

## Goals / Non-Goals

**Goals:**

- Cada comportamiento de "What Changes" en `proposal.md` tiene una prueba que falla antes del cambio y pasa después.
- Los cambios al código de los 20 recursos se aplican con scripts del repositorio, no a mano.
- Los filtros sin `|` producen el mismo resultado que hoy.
- Los scripts son idempotentes: ejecutarlos sobre código ya corregido no cambia nada.

**Non-Goals:**

- No se cambia el esquema de base de datos ni las migraciones.
- No se cambia la búsqueda libre con OR entre campos del listado de solicitudes.
- No se cambia el filtro por tipo de bien o servicio.
- No se cambia el MID ni los clientes, salvo la revisión indicada en el proposal.
- No se ejecuta `scripts/generar_pruebas` sin confirmación (ver Risks).

## Decisions

Decisiones confirmadas por el usuario el 4 de diciembre:

**D1. `UsuarioCreacionId` cuando el valor almacenado es null: primera asignación permitida.** El PUT puede asignar un valor cuando el almacenado es null. Después de la primera asignación, el valor queda fijo.

**D2. `UsuarioCreacionId` con valor no null: ignorar en silencio.** El PUT no aplica el cambio y responde 200 con el registro sin modificar. Alternativa descartada: responder 400, porque el usuario eligió no bloquear la operación.

**D3. `UsuarioModificacionId` y `Activo` en el PUT: tomados del registro almacenado cuando faltan.** Ninguno de los dos se exige en el cuerpo. El mismo criterio aplica a ambos. Si el cuerpo los trae, se usan sus valores.

**D4. Validación de campos inexistentes: solo en `query`.** `sortby` y `order` ya los valida `construirOrden`.

**D5. Escape `\|`: se implementa.** Un `|` literal dentro de un valor se escribe como `\|`.

**Pruebas: cambios en el generador, no en los archivos generados.** Las pruebas de `tests/` se generan con `scripts/generar_pruebas`. Las pruebas existentes que afirman el comportamiento anterior (la columna `usuario_creacion_id` se envía en el PUT, `Activo` y `UsuarioModificacionId` se escriben con cero cuando faltan) se modifican en las plantillas del generador y se regeneran. Las pruebas nuevas se agregan también en el generador. Se generan antes de cambiar el código de los recursos, para que fallen primero.

Los 40 casos `TestPut<E>OpcionalesOmitidos` y `TestPut<E>OpcionalesNull` que afirman que el UPDATE envía `usuario_creacion_id` pasan a afirmar que la columna no se envía, y que la respuesta conserva el valor almacenado.

**Forma de la implementación: scripts.** Cada transformación es un script en `cotizaciones_crud:scripts/`, con la misma estructura que `corregir_sort`:

- `main.go`: la transformación. Reconoce el patrón de bee y advierte, sin modificar, cualquier archivo que no lo tenga.
- `main_test.go`: aplica el script a una copia de `testdata/antes`, compara el resultado con `testdata/despues` y comprueba que una segunda ejecución no cambia nada.
- `testdata/antes` y `testdata/despues`: fixtures de un recurso. `despues` se escribe a mano como oráculo, antes de escribir el script.
- `README.md`: uso, comportamiento y limitaciones.

Los tres scripts:

| Script | Cambios | Archivos que crea | Archivos que modifica |
|---|---|---|---|
| `corregir_auditoria` | C1 (D1, D2) y C2 (D3) | ninguno | modelos con `UsuarioCreacionId` y `UpdateXById`; `Put` de los controladores |
| `corregir_paginacion` | C3 | `controllers/paginacion.go` | `GetAll` de los 20 controladores |
| `corregir_filtros` | C4 (D4), C5 y C6 (D5) | `models/filtros.go` | `GetAllX` de los 22 modelos |

Orden de ejecución: `corregir_auditoria`, `corregir_paginacion` y `corregir_filtros`. Después de cada uno, `go build ./...` debe pasar.

Los scripts no comparten código entre sí, porque cada `main` es un paquete independiente. Si una función se repite en dos scripts, se copia y cada copia tiene su prueba.

**Función compartida de filtros** (`models/filtros.go`, creada por `corregir_filtros`). `construirCondicion(query map[string]string) (*orm.Condition, error)`. Cada `GetAllX` la llama y aplica el resultado con `qs.SetCond(cond)`:

- Para cada clave con `|` y operador `__contains` o `__icontains`, crea un `OrCond` anidado. Para `__in`, pasa un slice a `And`. Para las demás, usa `And(k, v)`.
- Valida el nombre del campo con reflexión sobre el tipo del modelo, y devuelve error si no existe (D4).
- Separa valores con `|` y trata `\|` como literal (D5).

Alternativas consideradas:

- Añadir el OR con `qs.Filter` encadenado. Descartada: no existe OR entre llamadas a `Filter`, y `SetCond` borra las condiciones previas.
- Parsear `|` en el controlador. Descartada: duplica la lógica en 20 archivos, y el modelo es donde se aplica el filtro.
- Construir la consulta con SQL crudo. Descartada: pierde la validación del ORM y amplía la superficie de inyección.

**Paginación compartida** (`controllers/paginacion.go`, creado por `corregir_paginacion`). `parsearPaginacion(c) (limit, offset int64, err error)`. Sin parámetros devuelve 10 y 0. Un valor no entero, un `limit` negativo, o un `offset` negativo devuelven error, y el controlador responde 400 con JSON. `limit=0` significa sin límite y no devuelve error.

**PUT de auditoría** (`corregir_auditoria`). Se aplica en dos lugares, porque cada uno resuelve una parte:

1. **Modelo, `UpdateXById`.** `v` ya contiene el registro almacenado, porque la función lo lee antes de escribir. Si `v.UsuarioCreacionId` no es null, el script fuerza `m.UsuarioCreacionId` al valor almacenado (D2) y la columna no cambia. Si es null y `m` trae un valor, el script agrega `UsuarioCreacionId` a las columnas que se escriben (D1). `UsuarioCreacionId` sale de las columnas por defecto, así que una escritura sin decisión explícita no la toca. La regla de una sola asignación se aplica en el controlador (decisión del 4 de diciembre), no con una condición `WHERE usuario_creacion_id IS NULL` en el UPDATE.
2. **Controlador, `Put`.** Lee el registro almacenado (`almacenado, errActual := GetXById(id)`) y deserializa el cuerpo otra vez sobre una copia de ese registro. Los campos que el cuerpo omite conservan su valor almacenado (D3). Esto cubre `Activo` (bool) y `UsuarioModificacionId` (int), que sin puntero no permiten distinguir "ausente" de "cero" después de un solo `Unmarshal`.

La validación existente (id, obligatorios, registro inexistente) no cambia de orden.

**Mensajes de error.** Los errores nuevos usan el formato JSON del controlador (`Success`, `Status`, `Message`, `Data`), y no páginas HTML.

## Risks / Trade-offs

- **[Regresión en 22 modelos]** Un cambio en el bucle de filtros afecta a todos los `GetAll`. → Mitigación: pruebas de regresión que comparan el resultado de filtros sin `|` con el comportamiento actual, y la suite completa antes de cerrar.
- **[Cambio silencioso en PUT]** El PUT de `usuario_creacion_id` responde 200 sin aplicar el cambio (D2). Un cliente puede creer que el cambio se aplicó. → Mitigación: documentar en Swagger y en el contrato del MID; revisar `agora_mid`.
- **[Cambio de respuesta en paginación]** `limit` y `offset` inválidos pasan de 200 a 400. → Mitigación: el proposal marca BREAKING; `agora_mid` se revisa antes del despliegue.
- **[Scripts que no reconocen el patrón]** Un controlador escrito con otra forma se omite con advertencia y queda sin corregir. → Mitigación: el script lista los archivos omitidos, y esos se corrigen en una tarea aparte con revisión humana.
- **[Pruebas generadas]** `scripts/generar_pruebas` puede sobrescribir las pruebas de `tests/`. → Mitigación: no ejecutarlo sin confirmación del usuario.
- **[Datos de prueba]** Las pruebas de integración escriben en `cotizaciones_db`. → Mitigación: usar identificadores propios y restaurar lo modificado (regla de `ENTRYPOINT.md`).
- **[Mutabilidad en commits anteriores]** Las pruebas de `80cd4da`, `90648fb` y `bc88fad` afirman mutabilidad. → Mitigación: se actualizan en el grupo 1 de `tasks.md`.
- **[Costo de `SetCond`]** Las consultas con OR pueden no usar índices de forma eficiente. → Mitigación: medir el tiempo de `GetAll` con datos de volumen real antes del despliegue. Si el resultado es malo, se evalúa en otra iteración.

## Migration Plan

- Desplegar el CRUD desde `cotizaciones_crud:feature/issue-90/ajustes-controlador`, con los cambios generados por los scripts.
- Revisar `agora_mid` antes del despliegue: paginación inválida y envío de `UsuarioCreacionId` en el PUT.
- Rollback: revertir el commit de despliegue. No hay migración de datos, así que el rollback no necesita pasos de base de datos.

Los cambios de Git (commit, push, merge) no los hace este plan. Se proponen al usuario con su comando exacto, y requieren dos confirmaciones separadas (`git-safety.md`).

## Open Questions

Ninguna. D1 a D5 están confirmadas por el usuario el 4 de diciembre.
