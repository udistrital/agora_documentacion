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

Con `MPA`, 596 solicitudes de V1 quedarían sin destino al migrar. El detalle y las fuentes están en `validacion/issue_91/paquete_05_medio_pago.md`.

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

Ver `validacion/issue_91/paquete_05_medio_pago.md`, sección 12.

## 7. Pendiente

- Ejecutar los scripts en producción.
- Reemplazar `MPA` por `MED_PAG_COT` en el MF (paso 4 del asistente).
- Al migrar los datos, verificar en producción los nombres de los ids 1, 2 y 7 de `core.medio_pago`; se tomaron de pruebas.
