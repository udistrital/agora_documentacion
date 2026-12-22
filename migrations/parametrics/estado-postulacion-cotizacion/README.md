# Estados de postulación del proveedor (`EST_POST_COT`) - Issue #122

Catálogo de 10 estados según la máquina de estados publicada en la Issue #118.
Reemplaza los cuatro valores provisionales de la Issue #41.

| Ambiente | Estado |
|---|---|
| Pruebas | Ejecutado el 2026-12-22: 10 creados (ids 8541 a 8550, en el orden de la tabla) y 4 inactivados (ids 8190 a 8193) |
| Producción | No ejecutado. El catálogo no existe allí |

## Estados

| Orden | Código | Nombre | Estado en el diagrama |
|---:|---|---|---|
| 1 | `APLICANDO_POST` | Aplicando | `APLICANDO` |
| 2 | `OFERTA_ENVIADA_POST` | Oferta enviada | `OFERTA_ENVIADA` |
| 3 | `PEND_AJUSTE_POST` | Pendiente de ajuste | `PENDIENTE_AJUSTE` |
| 4 | `AJUSTE_CONF_POST` | Ajuste confirmado | `AJUSTE_CONFIRMADO` |
| 5 | `EN_EVALUACION_POST` | En evaluación | `EN_EVALUACION` |
| 6 | `ADJUDICADA_POST` | Adjudicada | `ADJUDICADA` |
| 7 | `NO_ADJUDICADA_POST` | No adjudicada | `NO_ADJUDICADA` |
| 8 | `ADJUDICADA_CONF_POST` | Adjudicación confirmada | `ADJUDICADA_CONFIRMADA` |
| 9 | `NO_ADJUDIC_CONF_POST` | No adjudicación confirmada | `NO_ADJUDICADA_CONFIRMADA` |
| 10 | `VENCIDA_POST` | Vencida | `VENCIDA` |

Se inactivan sin borrar: `INVITADO`, `SIN_RESPUESTA`, `PARTICIPA` y `DECLINA`.

## Transiciones

| Desde | Hacia | Cuándo |
|---|---|---|
| Aplicando | Oferta enviada | El proveedor envía la oferta |
| Aplicando | Vencida | Vence el plazo sin enviar |
| Oferta enviada | Pendiente de ajuste | Se aprueba una modificación de la solicitud |
| Oferta enviada | En evaluación | Vence el plazo sin modificaciones |
| Pendiente de ajuste | Ajuste confirmado | El proveedor ajusta o reconfirma a tiempo |
| Pendiente de ajuste | En evaluación | Vence el plazo sin ajustar. La oferta no se excluye |
| Ajuste confirmado | Pendiente de ajuste | Se aprueba otra modificación |
| Ajuste confirmado | En evaluación | Vence el plazo de recepción |
| En evaluación | Adjudicada o No adjudicada | Se selecciona una oferta |
| Adjudicada | Adjudicación confirmada | La adjudicación queda en firme |
| No adjudicada | No adjudicación confirmada | La adjudicación queda en firme |
| Adjudicada o No adjudicada | En evaluación | Una observación revierte la decisión |

## Scripts

| Archivo | Qué hace |
|---|---|
| `01_insert_estado_postulacion_cotizacion.sql` | Con los cuatro valores anteriores: crea 10 e inactiva 4. Sin el catálogo: crea el área, el tipo y los 10 estados |
| `02_rollback_estado_postulacion_cotizacion.sql` | Elimina lo creado y reactiva los cuatro anteriores con su id. Conserva el área compartida |
| `03_verificacion_estado_postulacion_cotizacion.sql` | Solo lectura. Las 10 filas deben decir `OK` |

- La base no impide códigos repetidos: el insert lo comprueba y, ante algo
  inesperado, se detiene sin cambiar nada.
- `codigo_abreviacion` admite 20 caracteres.
- Las marcas al final de la descripción las usa el rollback:
  `[Semilla: issue #122]` en lo creado e `[Inactivado: issue #122]` en lo inactivado.

## Antes de ejecutar o revertir

Los servicios deben buscar los estados por código, porque los ids cambian entre
ambientes.

Los scripts solo revisan dependencias dentro de `parametros`. Cotizaciones
guarda estos ids en otra base, sin llave foránea. Confirmar allí que no se usen
los ids que se van a inactivar o eliminar (las columnas las agrega la Issue #124):

```sql
SELECT COUNT(*) FROM cotizaciones.hist_mst_cotizacion
WHERE estado_id IN (<ids>);
SELECT COUNT(*) FROM cotizaciones.hist_mst_cotizacion_estado_hist
WHERE estado_hist_id IN (<ids>);
```
