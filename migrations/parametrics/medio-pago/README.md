# Medio de pago (`MED_PAG_COT`) — Issue #91

## 1. Estado

Lista aprobada por el líder técnico el 2026-12-19. Ejecutado en pruebas el 2026-12-19 (tipo 250; ids 8473, 8474 y 8475), con verificación `OK`. En producción no se ha ejecutado.

## 2. Propósito

Catálogo de medios de pago de la solicitud de cotización, en el área `COTIZACIONES` de Parámetros. Lo referencia `cotizaciones.hist_mst_solicitud_cotizacion.medio_pago_id` (opcional, sin llave foránea).

No se confunde con la forma de pago (`TIP_FOR_PAG_COT`): esta dice cuándo se paga (contraentrega o pagos parciales); el medio de pago dice con qué instrumento.

## 3. Por qué un catálogo propio

| Opción | Situación |
|---|---|
| V1, `core.medio_pago` (base `udistrital`) | 7 valores en pruebas. En producción solo se usan los ids 1, 2 y 7 (45, 1.856 y 551 solicitudes), que en pruebas son Efectivo, Transferencia y Consignación |
| `MPA` (tipo 127, área `GC_ARGO`) | Medio de pago de los contratos de Argo v2: Cheque, Otra, Transacción y Transferencias. No existe en producción y no tiene efectivo ni consignación |

Con `MPA`, 596 solicitudes de V1 quedarían sin destino al migrar. Fuente: consultas de solo lectura a V1 en pruebas y en producción (2026-12-17). La decisión está registrada en el [comentario de paquetes de la #91](https://github.com/udistrital/agora_documentacion/issues/91#issuecomment-7828710778), paquete 5.

## 4. Valores

| Orden | Código | Nombre | Descripción | Id V1 |
|---:|---|---|---|---:|
| 1 | `EFECTIVO` | Efectivo | Pago en dinero en efectivo. | 1 |
| 2 | `TRANSFERENCIA` | Transferencia | Pago mediante transferencia electrónica a una cuenta bancaria. | 2 |
| 3 | `CONSIGNACION` | Consignación | Pago mediante consignación en una cuenta bancaria. | 7 |

Tipo: `MED_PAG_COT` "Medio de pago". Las descripciones del tipo y de los valores llevan la marca `[Semilla: issue #91]`.

No pasan a V2 Tarjeta de crédito, Tarjeta débito, Cheque y Dinero electrónico: ninguna solicitud de V1 los usa en producción. V1 permite elegir tarjeta de crédito, con un aviso sobre la Resolución 067 de 2017; si se necesita, se agrega como un valor más.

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

Antes del rollback en un ambiente con solicitudes, confirmar en la base de Cotizaciones que ningún `medio_pago_id` usa estos ids.

## 6. Pruebas

En una base local de PostgreSQL 17 (2026-12-17):

| Caso | Resultado |
|---|---|
| Copia sin el área `COTIZACIONES` (como producción), primera ejecución | Crea 1 área, 1 tipo y 3 valores, con ids en orden |
| Segunda ejecución | Sin cambios |
| Verificación | `OK` en el tipo y los 3 valores; 0 adicionales; procedencia con la marca de la #91 |
| Cargue de forma de pago después | Una sola área `COTIZACIONES` |
| Rollback | Borra 3 valores y el tipo; conserva el área. Una segunda ejecución avisa que no hay nada que revertir |
| Cargue después del rollback | Vuelve a crear el tipo y los valores |
| Rollback con un parámetro hijo | Se cancela sin borrar nada |
| Copia de pruebas (área existente) | Crea 1 tipo y 3 valores; el resto de Parámetros no cambia |
| Tipo con el mismo nombre y otro código | El cargue se cancela por conflicto de identidad |

Ejecución en pruebas (2026-12-19 21:20): tipo 250, ids 8473 a 8475, verificación `OK`; el resto de Parámetros no cambió.

## 7. Pendiente

- Ejecutar los scripts en producción.
- Reemplazar `MPA` por `MED_PAG_COT` en el MF (paso 4 del asistente).
- Al migrar los datos, verificar en producción los nombres de los ids 1, 2 y 7 de `core.medio_pago`; se tomaron de pruebas.
