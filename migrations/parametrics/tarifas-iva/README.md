# Tarifas de IVA de la oferta (`TARIFA_IVA_COT`) - Issue #122

> **Pendiente de aprobación del equipo.** No ejecutar. Los valores pueden cambiar. La propuesta está en el [comentario de la Issue #122](https://github.com/udistrital/agora_documentacion/issues/122#issuecomment-8136077477).

| Ambiente | Estado |
|---|---|
| Pruebas | Solo `IVA_05` (8206) e `IVA_19` (8207), cargados con la Issue #41. Faltan los 5 nuevos |
| Producción | No ejecutado |

## Valores

| Orden | Código | Nombre | Tasa que guarda la oferta | Origen |
|---:|---|---|---:|---|
| 1 | `IVA_05` | 5 % | 0,05 | Issue #41 |
| 2 | `IVA_19` | 19 % | 0,19 | Issue #41 |
| 3 | `IVA_00` | Tarifa de Cero | 0 | Issue #122 |
| 4 | `IVA_EXENTO` | Exento | 0 | Issue #122 |
| 5 | `IVA_04` | 4 % | 0,04 | Issue #122 |
| 6 | `IVA_10` | 10 % | 0,10 | Issue #122 |
| 7 | `IVA_16` | 16 % | 0,16 | Issue #122 |

Son las 7 tarifas de Ágora V1.

La oferta guarda la tasa en `hist_det_cotizacion.iva`, no el id del valor.

## Scripts

| Archivo | Qué hace |
|---|---|
| `01_insert_tarifas_iva.sql` | Con los 2 valores anteriores: los conserva y crea 5. Sin el catálogo: crea el área, el tipo y los 7 valores |
| `02_rollback_tarifas_iva.sql` | Elimina solo lo marcado `[Semilla: issue #122]`. Conserva los valores de la Issue #41 y el área |
| `03_verificacion_tarifas_iva.sql` | Solo lectura. Las 7 filas deben decir `OK` |

Ante duplicados o datos inesperados, el cargue y la reversa se cancelan sin cambios.

Probados en copias locales con PostgreSQL 14.24, 15.19 y 17.5: 50 comprobaciones correctas y 0 fallas en cada versión.
