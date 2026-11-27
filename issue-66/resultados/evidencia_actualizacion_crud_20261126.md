# Evidencia de pruebas de actualización de proveedores – 26/11/2026

## 1. Objetivo

Documentar las pruebas manuales realizadas sobre los endpoints de actualización de proveedores naturales y jurídicos en `gestion_personas_crud`, como parte del avance de la Issue #66.

Estas pruebas permiten verificar el comportamiento de las actualizaciones parciales, las validaciones de entrada y la persistencia de los cambios.

## 2. Alcance y limitaciones

Las pruebas descritas en este documento se ejecutaron directamente contra el servicio CRUD de gestión de personas.

**Importante:** estas evidencias no corresponden todavía a una ejecución integral de escritura y lectura a través de Ágora MID. La integración E2E mediante el MID continúa pendiente.

## 3. Pruebas sobre proveedor jurídico

Se realizaron pruebas manuales sobre el proveedor jurídico con ID `4`.

### 3.1. Endpoint PATCH

Se ejecutaron los siguientes escenarios:

| N.º | Escenario | Resultado |
|---:|---|---|
| 1 | Actualización parcial de `pyme` con valor `true` | HTTP 200 |
| 2 | Intento de modificar el campo protegido `activo` | HTTP 400 |
| 3 | Envío de un campo no permitido | HTTP 400 |
| 4 | Envío de `null` en `codigo_postal` | HTTP 400 |
| 5 | Consulta de un proveedor inexistente (ID 999999) | HTTP 404 |
| 6 | Envío de un identificador no numérico | HTTP 400 |
| 7 | Envío de un tipo de dato incompatible para `pyme` | HTTP 400 |
| 8 | Actualización utilizando el campo `RegistroMercantil` | HTTP 200 |

### 3.2. Endpoint PUT

Se ejecutaron los siguientes escenarios:

| N.º | Escenario | Resultado |
|---:|---|---|
| 1 | Actualización parcial de `codigo_postal` | HTTP 200 |
| 2 | Consulta posterior para verificar persistencia | Confirmada |
| 3 | Identificador no numérico | HTTP 400 |
| 4 | Proveedor inexistente (ID 999999) | HTTP 404 |
| 5 | Intento de modificar el campo protegido `activo` | HTTP 400 |
| 6 | Envío de un campo desconocido | HTTP 400 |
| 7 | Envío de un valor `null` | HTTP 400 |
| 8 | Envío de un tipo de dato incompatible | HTTP 400 |
| 9 | Identificador del cuerpo diferente al de la ruta | HTTP 400 |

En la actualización parcial se verificó que los campos omitidos conservaron sus valores. También se comprobó que `FechaCreacion` permaneció sin cambios y que `FechaModificacion` se actualizó.

## 4. Pruebas sobre proveedor natural

Se realizaron pruebas manuales de los métodos PUT y PATCH para proveedores naturales.

Se revisaron actualizaciones parciales, validaciones de campos desconocidos y protegidos, tratamiento de valores nulos y consulta posterior de los registros.

La evidencia disponible permite registrar estas verificaciones como pruebas manuales realizadas, pero no se dispone de un inventario consolidado de cada solicitud y respuesta individual.

## 5. Persistencia y auditoría

En el proveedor jurídico con ID `4` se verificó la persistencia de los cambios mediante consulta posterior.

Se observaron los siguientes valores de auditoría:

- `FechaCreacion`: `2026-11-26T06:44:36.381045Z`
- `FechaModificacion`: `2026-11-26T06:44:36.382104Z`

Se identificó una diferencia de cinco horas entre la representación UTC y la hora local de Colombia (UTC-05:00). Este comportamiento queda pendiente de diagnóstico; no se registra como una corrección realizada.

## 6. Verificaciones técnicas

- Se reconstruyó la imagen Docker del servicio CRUD de gestión de personas.
- Se verificó la respuesta HTTP 200 del servicio en `http://localhost:18081/`.
- Se ejecutó `go test ./...`. La ejecución permitió verificar la compilación de los paquetes, pero estos reportaron `[no test files]`; por tanto, no se considera evidencia de pruebas unitarias automatizadas.

## 7. Estado de la Issue #66

Las pruebas realizadas representan un avance en la validación de las operaciones de actualización del CRUD.

Quedan pendientes, entre otros, los siguientes escenarios de integración:

- Escritura de proveedores naturales y jurídicos mediante Ágora MID.
- Lectura posterior mediante el MID.
- Verificación integral de relaciones entre entidades.
- Actualización parcial y protección de campos a través del flujo completo.
- Validación de payloads inválidos y reintentos.
- Comportamiento ante fallos de dependencias y recuperación.
- Verificación de aislamiento de datos.

## 8. Conclusión

Se cuenta con evidencia de pruebas manuales de actualización PUT y PATCH sobre proveedores naturales y jurídicos directamente en el CRUD. Los escenarios ejecutados permitieron verificar validaciones de entrada, rechazo de operaciones no permitidas y persistencia de cambios.

La Issue #66 continúa en ejecución. No se declara completada la integración E2E mediante Ágora MID hasta contar con las evidencias correspondientes de escritura, lectura y validación de relaciones a través del flujo integrado.
