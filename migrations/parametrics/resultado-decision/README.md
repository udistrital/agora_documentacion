# Resultado de la decisión (`RES_DEC_COT`) — Issue #91

## 1. Estado

Scripts escritos y probados. **La lista de valores está pendiente de confirmación** por el equipo y por funcionamiento. Cuando se confirme, solo se ajustan los bloques de valores de los tres scripts.

## 2. Propósito

Catálogo de la respuesta del solicitante a la cotización de cada proveedor, en el área `COTIZACIONES` de Parámetros. Lo referencia `cotizaciones.decision_solicitante.resultado_id`, que es **obligatorio** (sin llave foránea). Sin este catálogo no se puede registrar ninguna decisión.

## 3. Origen en V1

| Id V1 | Valor en `agora.resultado_cotizacion` | Decisiones en producción |
|---:|---|---:|
| 1 | APROBADO | 1.401 |
| 2 | RECHAZADO | 774.899 |
| 3 | RECOTIZAR | 0 |

Fuente: `validacion/issue_91/consultas/03_v1_produccion.txt`, 7.1 y 7.2. `RECOTIZAR` no tiene registros y no aparece en el modelo propuesto (#32) ni en el MF, por eso no se incluye. El análisis completo está en `validacion/issue_91/paquete_07_resultado_decision.md`.

## 4. Valores propuestos (pendientes de confirmación)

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

Ver `validacion/issue_91/paquete_07_resultado_decision.md`, sección 9.

## 7. Pendiente

- Confirmar con el equipo que `RECOTIZAR` no pasa a V2.
- Confirmar con funcionamiento que en V1 no se usaba la recotización por otra vía.
- Fuera del catálogo: el resultado de la validación del ordenador no tiene campo en el CRUD actual (se trata en el #84).
