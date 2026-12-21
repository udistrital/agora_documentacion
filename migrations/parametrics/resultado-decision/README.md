# Resultado de la decisión (`RES_DEC_COT`) — Issue #91

## 1. Estado

Lista aprobada por el líder técnico el 2026-12-19. Ejecutado en pruebas el 2026-12-19 (tipo 251; ids 8476 y 8477), con verificación `OK`. En producción no se ha ejecutado.

## 2. Propósito

Catálogo de la respuesta del solicitante a la cotización de cada proveedor, en el área `COTIZACIONES` de Parámetros. Lo referencia `cotizaciones.decision_solicitante.resultado_id`, que es **obligatorio** (sin llave foránea). Sin este catálogo no se puede registrar ninguna decisión.

## 3. Origen en V1

| Id V1 | Valor en `agora.resultado_cotizacion` | Decisiones en producción |
|---:|---|---:|
| 1 | APROBADO | 1.401 |
| 2 | RECHAZADO | 774.899 |
| 3 | RECOTIZAR | 0 |

Fuente: consulta de solo lectura a V1 en producción (2026-12-17), conteo de decisiones por resultado. `RECOTIZAR` no tiene registros y no aparece en el modelo propuesto (#32) ni en el MF, por eso no se incluye. En V1 se volvía a cotizar modificando la solicitud; V2 conserva ese camino con el estado `ENVIADA_PROV_MOD_COT`. La decisión está registrada en el [comentario de paquetes de la #91](https://github.com/udistrital/agora_documentacion/issues/91#issuecomment-7828710778), paquete 7.

## 4. Valores

| Orden | Código | Nombre | Descripción | Id V1 |
|---:|---|---|---|---:|
| 1 | `APROBADO` | Aprobado | El solicitante aprobó la cotización del proveedor. | 1 |
| 2 | `RECHAZADO` | Rechazado | El solicitante rechazó la cotización del proveedor. | 2 |

Tipo: `RES_DEC_COT` "Resultado de la decisión". Las descripciones del tipo y de los valores llevan la marca `[Semilla: issue #91]`.

## 5. Scripts

| Archivo | Qué hace |
|---|---|
| `01_insert.sql` | Crea el área `COTIZACIONES` si falta (como en producción), el tipo y los valores que no existan. No fija ids; los asigna en el orden del catálogo. Una segunda ejecución no cambia nada |
| `02_rollback.sql` | Elimina solo los valores y el tipo con la marca `[Semilla: issue #91]`. Se cancela si hay duplicados o dependencias en `parametros`. Conserva el área |
| `03_verification.sql` | Solo lectura: identidad del área y el tipo, valores esperados, adicionales, duplicados, conteo y procedencia |

Para cambiar la lista, ajustar a la vez:
- `01_insert.sql`, paso 3 (bloque `VALUES`).
- `02_rollback.sql`, lista de validación y lista del `DELETE`.
- `03_verification.sql`, secciones 2, 3 y 6.

Antes del rollback en un ambiente con decisiones, confirmar en la base de Cotizaciones que ningún `resultado_id` usa estos ids.

## 6. Pruebas

En una base local de PostgreSQL 17 (2026-12-17):

| Caso | Resultado |
|---|---|
| Copia sin el área (como producción), primera ejecución | Crea 1 área, 1 tipo y 2 valores, con ids en orden |
| Segunda ejecución | Sin cambios |
| Verificación | `OK` en el tipo y los 2 valores; 0 adicionales; procedencia con la marca de la #91 |
| Junto con estados, forma de pago y medio de pago | Una sola área |
| Rollback | Borra 2 valores y el tipo; conserva el área. Una segunda ejecución avisa que no hay nada que revertir |
| Cargue después del rollback | Vuelve a crear el tipo y los valores |
| Rollback con un parámetro hijo | Se cancela sin borrar nada |
| Copia de pruebas (área existente) | Crea 1 tipo y 2 valores; el resto de Parámetros no cambia; rollback limpio |

Ejecución en pruebas (2026-12-19 21:33): tipo 251, ids 8476 y 8477, verificación `OK`; el resto de Parámetros no cambió.

## 7. Pendiente

- Ejecutar los scripts en producción.
- Migrar las decisiones de V1 buscando el valor por código, no por id.
- Fuera del catálogo: el resultado de la validación del ordenador no tiene campo en el CRUD actual (se trata en el #84).
