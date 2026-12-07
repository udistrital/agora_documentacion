# Verificación en vivo del CRUD de personas, 7 de diciembre de 2026

Registro de la verificación del plan `plans/issue-90/traer-auditoria-paginacion-filtros-personas`, tarea 3.2. Se verificó el CRUD de `gestion_personas_crud` directamente, sin pasar por `agora_mid`.

## Entorno

- Servicio: `gestion_personas_crud`, rama `feature/issue-90/sync-cotizaciones`, con los cambios del plan sin commit. Puerto 8081, variables de `.env`.
- Base: contenedor `agora_db`, base `postgres`, esquema `proveedores` (12 tablas).
- Línea base: 0 filas en las 12 tablas.

## Llamadas y resultados

| Código | Llamada | Resultado esperado | Resultado obtenido |
|---|---|---|---|
| L1 | `GET /v1/proveedor?limit=abc` | 400 | 400, JSON con el mensaje de límite y offset |
| L2 | `GET /v1/proveedor?offset=-1` | 400 | 400 |
| L3 | `GET /v1/proveedor?limit=-1` | 400 | 400 |
| L4 | `GET /v1/proveedor?limit=0` | 200 sin límite | 200 |
| L5 | `GET /v1/proveedor` | 200 con valores por defecto | 200 |
| F1 | `GET /v1/proveedor?query=NoExiste:1` | 400 en JSON | 400, JSON |
| A1 | `POST /v1/proveedor` con `UsuarioCreacionId: 7` | 201 | 201, registro 1233 con `usuario_creacion_id` 7 |
| F2 | `GET /v1/proveedor?query=Id__in:1233|999` | 1 registro | 1 registro |
| F3 | `GET /v1/proveedor?query=DescripcionPortafolio__icontains:verif|zzz` | 1 registro (OR) | 1 registro |
| F4 | `GET /v1/proveedor?query=DescripcionPortafolio__icontains:zzz|qqq` | 0 registros | 0 registros |
| P1 | `PUT /v1/proveedor/1233` con `UsuarioCreacionId: 99`, sin `Activo` ni `UsuarioModificacionId` | 200 y auditoría conservada | 200 |

Estado de la fila 1233 después de P1, leído en `proveedores.proveedor`:

- `descripcion_portafolio` = `Verif2` (cambió, como se esperaba).
- `usuario_creacion_id` = 7 (no cambió, aunque el cuerpo enviaba 99).
- `activo` = verdadero y `usuario_modificacion_id` = 7 (se conservaron, porque el cuerpo no los enviaba).

## Restauración

- `DELETE /v1/proveedor/1233` responde 200, pero es borrado lógico: deja `activo` en falso y la fila permanece.
- Se borró la fila 1233 con SQL, por ser el único registro creado por esta verificación.
- Resultado: 0 filas en las 12 tablas de `proveedores`, igual que la línea base.
- Las secuencias de `id` avanzaron. Eso no es un registro, y no se restauró.

## Pruebas automáticas, mismo día

- `go build ./...` y `go vet ./...` pasan. `gofmt` no reporta archivos pendientes.
- `go test ./scripts/... ./tests/unitarias/...`: todos los paquetes en `ok`.
- `go test ./tests/integracion/...` con `.env`: 233 PASS, 0 FAIL, 0 SKIP.
- Sin variables de entorno, las 233 pruebas de integración se omiten.
- La base queda en 0 filas después de las pruebas de integración.

## Hallazgos durante la ejecución

- **Forma inline de `UpdateXById`.** Los 12 modelos de personas listan las columnas en la llamada a `o.Update`, no en un bloque por defecto. El script `corregir_auditoria` no los reconocía. Se extendió para reconocer esa forma, con el fixture `scripts/corregir_auditoria/testdata` y la prueba `TestCorregirReconoceUpdateConListaInline`. Sin esa extensión, el controlador ya corregido habría enviado `usuario_creacion_id` en el UPDATE con valor NULL. Eso se deduce del código, no se observó en la base.
- **Guarda de base de datos en las pruebas nuevas.** Las plantillas de auditoría, paginación y filtros no llamaban a `helpers.RequerirBaseDatos`. Sin base, esas pruebas fallaban en vez de omitirse. Se agregó la llamada en las tres plantillas.
- **Formato de los modelos.** La forma inline deja la sangría de las líneas de continuación fuera de `gofmt`. Se aplicó `gofmt -w` a los 12 modelos. El cambio es solo de espacios.

## Repetición de la verificación en vivo, mismo día

Se repitieron las llamadas de la tabla anterior sobre el mismo servicio, después de regenerar Swagger con `bee generate docs` (GOROOT en `/usr/local/go`). La regeneración produjo archivos idénticos a la anterior: 24 rutas en `swagger/swagger.json`.

| Llamada | Resultado |
|---|---|
| L1 `limit=abc` | 400 |
| L2 `offset=-1` | 400 |
| L3 `limit=-1` | 400 |
| L4 `limit=0` | 200 |
| L5 sin parámetros | 200 |
| F1 campo inexistente | 400 |
| A1 POST con `UsuarioCreacionId: 7` | 201, registro 1497 |
| F2 `Id__in:1497|999` | 200, 1 registro |
| F3 `__icontains:VerifRep|zzz` | 200, 1 registro |
| F4 `__icontains:zzz|qqq` | 200, 0 registros |
| P1 PUT con `UsuarioCreacionId: 99`, sin `Activo` ni `UsuarioModificacionId` | 200 |

Fila 1497 después de P1: `descripcion_portafolio` = `VerifRep2`, `usuario_creacion_id` = 7, `activo` = verdadero, `usuario_modificacion_id` = 7.

- El log del servicio no tiene respuestas 500 ni panics.
- Restauración: borrado físico de la fila 1497 con SQL. Las 12 tablas de `proveedores` quedan en 0 filas.
