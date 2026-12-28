# Estado de envío de la notificación (`EST_ENV_NOT_COT`) - Issue #122

> **Pendiente de aprobación del equipo.** No ejecutar. Los valores pueden cambiar. La propuesta está en el [comentario de la Issue #122](https://github.com/udistrital/agora_documentacion/issues/122#issuecomment-8136077477).

Catálogo nuevo para `cotizaciones.notificacion.estado_envio_id`, que es obligatorio. No se ha ejecutado en pruebas ni en producción.

## Valores

| Orden | Código | Nombre | Descripción |
|---:|---|---|---|
| 1 | `PENDIENTE_NOT` | Pendiente | Notificación registrada, aún sin enviar. |
| 2 | `ENVIADA_NOT` | Enviada | Notificación enviada al proveedor. |
| 3 | `FALLIDA_NOT` | Fallida | El envío falló y se puede reintentar. |
| 4 | `DESCARTADA_NOT` | Descartada | Se agotaron los reintentos. No se vuelve a enviar. |

## Scripts

| Archivo | Qué hace |
|---|---|
| `01_insert_estado_envio_notificacion.sql` | Crea el tipo y los 4 valores, y el área si falta |
| `02_rollback_estado_envio_notificacion.sql` | Elimina los 4 valores y el tipo. Conserva el área compartida |
| `03_verificacion_estado_envio_notificacion.sql` | Solo lectura. Las 4 filas deben decir `OK` |

Ante duplicados o datos inesperados, el cargue y la reversa se cancelan sin cambios.

Antes de revertir, confirmar en la base de Cotizaciones que los ids no se usan, porque no hay llave foránea:

```sql
SELECT COUNT(*) FROM cotizaciones.notificacion WHERE estado_envio_id IN (<ids>);
```

Probados en copias locales con PostgreSQL 14.24, 15.19 y 17.5: 50 comprobaciones correctas y 0 fallas en cada versión.
