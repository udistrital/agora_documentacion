# Estados de solicitud de cotización (`EST_SOL_COT`) - Issue #91

Catálogo de 13 estados según la máquina de estados aprobada (versión del 16 de
diciembre de 2026). Códigos, nombres y descripciones validados por el equipo
(Issue #91). Reemplaza los nueve estados de las Issues #41 y #86, cuyos scripts
quedan en el historial de git.

| Ambiente | Estado |
|---|---|
| Pruebas | Ejecutado el 2026-12-16 |
| Producción | No ejecutado. El catálogo no existe allí |

## Estados

Los ids corresponden solo a pruebas. En otro ambiente los asigna la secuencia.

| Orden | Código | Nombre | Id en pruebas | Acción en pruebas |
|---:|---|---|---:|---|
| 1 | `BORRADOR_COT` | Borrador | 8194 | Actualizado, antes `BORRADOR` |
| 2 | `ENVIADA_PROV_COT` | Enviada a proveedores | 8195 | Actualizado, antes `PUBLICADA` |
| 3 | `MODIFICANDO_SOL_COT` | Modificando solicitud | 8461 | Creado |
| 4 | `EN_REVISION_ORD_COT` | En revisión del ordenador | 8462 | Creado |
| 5 | `MODIF_RECHAZADA_COT` | Modificación rechazada | 8463 | Creado |
| 6 | `ENVIADA_PROV_MOD_COT` | Enviada a proveedores con modificaciones | 8464 | Creado |
| 7 | `EN_EVALUACION_COT` | En evaluación | 8198 | Actualizado, antes `EN_EVALUACION` |
| 8 | `APROBACION_ORD_COT` | Aprobación del ordenador | 8199 | Actualizado, antes `SELECCIONADA` |
| 9 | `ADJUDICADA_COT` | Adjudicada | 8200 | Actualizado, antes `VALIDADA` |
| 10 | `OBS_ADJUDICACION_COT` | Observaciones a la adjudicación | 8465 | Creado |
| 11 | `ADJUDICADA_CONF_COT` | Adjudicación confirmada | 8466 | Creado |
| 12 | `DESIERTA_COT` | Desierta | 8201 | Actualizado, antes `DESIERTA` |
| 13 | `CANCELADA_COT` | Cancelada | 8202 | Actualizado, antes `CANCELADA` |
| | `ABIERTA` | Abierta | 8196 | Inactivado |
| | `CERRADA` | Cerrada | 8197 | Inactivado |

## Scripts

| Archivo | Qué hace |
|---|---|
| `01_insert_estado_solicitud_cotizacion.sql` | Con los nueve estados anteriores: actualiza 7, crea 6 e inactiva 2. Sin el catálogo: crea el área, el tipo y los 13 estados |
| `02_rollback_estado_solicitud_cotizacion.sql` | Restaura los nueve estados anteriores con su id y elimina los creados. Conserva el área compartida |
| `03_verificacion_estado_solicitud_cotizacion.sql` | Solo lectura. Las 13 filas deben decir `OK` |

- La base no impide códigos repetidos: el insert lo comprueba y, ante algo
  inesperado, se detiene sin cambiar nada.
- `codigo_abreviacion` admite 20 caracteres.
- La marca al final de la descripción indica el origen y la usa el rollback:
  `[Semilla: issue #41]` en los actualizados y `[Semilla: issue #91]` en los creados.

## Resultado en pruebas (2026-12-16)

6 creados, 7 actualizados y 2 inactivados. La verificación dio `OK` en los 13
estados, sin códigos ni nombres repetidos. Los demás registros de `parametro`
no cambiaron.

Antes se probó en bases locales desechables (PostgreSQL 17):

| Escenario | Resultado |
|---|---|
| Copia con los nueve estados | 6 creados, 7 actualizados, 2 inactivados |
| Sin catálogo | 13 creados |
| Segunda ejecución, en ambos casos | 0 cambios |
| Rollback en la copia | Contenido e ids iguales a los iniciales; solo cambia `fecha_modificacion` |
| Rollback sin catálogo previo | Elimina los 13 estados y el tipo; conserva el área |
| Nombre alterado, código duplicado o estado activo ajeno | El insert se cancela sin cambios |
| Rollback con un parámetro hijo en un estado creado | Se cancela sin cambios |

## Antes de ejecutar en otro ambiente o revertir

- `cotizaciones_mid` y `gestion_cotizaciones_mf` buscan los estados por código:
  deben usar los códigos `_COT`.
- El rollback solo revisa dependencias dentro de `parametros`. Cotizaciones
  guarda estos ids en otra base, sin llave foránea. Antes de revertir,
  confirmar allí que no se usen los seis estados creados:

```sql
SELECT COUNT(*) FROM cotizaciones.hist_mst_solicitud_cotizacion
WHERE estado_id IN (<ids de los estados creados>);
SELECT COUNT(*) FROM cotizaciones.hist_mst_solicitud_cotizacion_estado_hist
WHERE estado_hist_id IN (<ids de los estados creados>);
```

## Referencia del modelo

El modelo extendido de la Issue #73 define el campo:

`cotizaciones.hist_mst_solicitud_cotizacion.estado_id`

La referencia apunta a `parametros.parametro.id`.

### Historial de estados (`estado_hist_id`)

El historial de estados de la solicitud no tiene catálogo propio: usa este
mismo catálogo. Por eso se eliminó el paquete `estados-historial-solicitud/`
de la Issue #86, que tenía tres plantillas sin implementar y un README que
dejaba abierta esa pregunta. Su contenido queda en el historial de `main`.

Sustento:

- `cotizaciones_crud` (`develop`, `database/agora_cotizaciones.sql`): la
  tabla `hist_mst_solicitud_cotizacion_estado_hist` guarda
  `responsable_tercero_id`, `justificacion` y `estado_hist_id`, obligatorios.
- `cotizaciones_mid` (`feature/96-documentos-requeridos`,
  `services/solicitud.go`): al crear la solicitud registra en
  `EstadoHistId` el id del estado Borrador resuelto en `EST_SOL_COT`.
- Issue #111 (comentarios del 14 y 15 de diciembre): cada cambio de estado
  actualiza `estado_id` de la versión vigente y agrega un registro al
  historial con el estado nuevo, tomado de `EST_SOL_COT`.
- Issue #32 (c6, c8 y c11): "Historial de estados de la solicitud. Una fila
  por cambio de estado", con el estado en Parámetros.

`estado_id` es el estado vigente de la versión; `estado_hist_id` guarda cada
cambio. Ambos usan los mismos ids.
