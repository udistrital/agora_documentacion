# Design

## Contexto observado

Inspección de solo lectura de `cotizaciones_crud` (repositorio local, sin cambios):

| Elemento | Observado |
|---|---|
| `controllers/hist_mst_solicitud_cotizacion.go` | Controlador beego con `Post`, `GetOne`, `GetAll`, `Put` y `Delete`. `GetAll` procesa `query`, `fields`, `sortby`, `order`, `limit` y `offset`. |
| `models/hist_mst_solicitud_cotizacion.go` | Entidad con `RegistroActual`, `Activo` y `AnteriorId`. La tabla es `hist_mst_solicitud_cotizacion`. |
| `models/rel_hist_mst_det_solicitud_cotizacion.go` | Relación `maestro_id` a `detalle_id`, con `activo`. |
| `models/hist_det_solicitud_cotizacion.go` | Detalle con `tipo_bien_servicio_id`, `registro_actual` y `activo`. |
| Índices (`esquemas/agora_cotizaciones.sql`) | Hay índice en `hist_det_solicitud_cotizacion.tipo_bien_servicio_id`. Hay que confirmar si `rel_hist_mst_det_solicitud_cotizacion.maestro_id` tiene índice (tarea 0.3). |

Las rutas y el patrón de respuesta se copian de los listados existentes, no de una ruta nueva.

## Decisiones

### D1. Consulta por clase

El endpoint ejecuta una consulta por valor de `tipo`. Las tres se escriben sobre el mismo `FROM` y `JOIN`:

```sql
FROM hist_mst_solicitud_cotizacion m
JOIN rel_hist_mst_det_solicitud_cotizacion r
  ON r.maestro_id = m.id AND r.activo = true
JOIN hist_det_solicitud_cotizacion d
  ON d.id = r.detalle_id AND d.registro_actual = true AND d.activo = true
WHERE m.registro_actual = true AND m.activo = true
GROUP BY m.id
```

- **BIEN:** `HAVING bool_and(d.tipo_bien_servicio_id = ANY(:bien))`
- **SERVICIO:** `HAVING bool_and(d.tipo_bien_servicio_id = ANY(:servicio))`
- **MIXTO:** `HAVING COUNT(DISTINCT d.tipo_bien_servicio_id) >= 2`

El `JOIN` a detalle exige al menos un detalle. Una solicitud sin detalles no aparece en ninguna clase.

Las listas `:bien` y `:servicio` se leen de `conf/app.conf` (claves `tipo_bien_servicio_bien` y `tipo_bien_servicio_servicio`, D1 del `proposal.md`).

### D2. Paginación y Total

`Total` usa la misma consulta sin `LIMIT` y cuenta las filas agrupadas. `limit` y `offset` siguen las reglas del listado general (`historia_1/payloads.md`, §4.2): valores no enteros o negativos responden 400, con 10 y 0 como valores por defecto. El orden es `Id` descendente.

### D3. Validación del parámetro

`tipo` se compara contra la lista cerrada `BIEN`, `SERVICIO`, `MIXTO`, sin distinguir mayúsculas. Un valor vacío o desconocido responde 400 con el mensaje de error del controlador, sin consultar la base.

### D4. Seguridad

- Los valores de `tipo` nunca se concatenan en SQL. Las listas de IDs y los parámetros de paginación se enlazan.
- La respuesta de error no expone la consulta ni el detalle de la base. Se conserva el patrón `abortarSiBaseNoDisponible`.

### D5. Rendimiento

Se verifica con `EXPLAIN ANALYZE` sobre la base local que el filtro usa índices. Si `rel_hist_mst_det_solicitud_cotizacion.maestro_id` no tiene índice, se propone el índice como cambio aparte y no se crea en este plan sin confirmación, porque modifica el esquema.

### D6. Casos que las pruebas cubren

Errores y casos límite, además del camino feliz:

- Solicitud cuyo detalle activo cambió de tipo en una versión anterior.
- Detalle con `activo = false` o `registro_actual = false`.
- Relación con `activo = false`.
- Maestro no vigente (`registro_actual = false`).
- Maestro vigente pero inactivo (`registro_actual = true`, `activo = false`): no aparece en ninguna clase.
- Solicitud vigente sin detalles.
- `tipo` vacío, con mayúsculas distintas, o con valor desconocido.
- `limit` y `offset` inválidos, `limit=0`, `offset` mayor que `Total`.
- `Total` coincide con el número de elementos recorriendo todas las páginas.
- Sin duplicados cuando una solicitud tiene varios detalles del mismo tipo.
- MIXTO con dos IDs de bien distintos (esperado: MIXTO, por la decisión D2 del `proposal.md`).

## Riesgos

- **Catálogo sin confirmar.** Sin las listas de D1, BIEN y SERVICIO no se pueden probar con datos reales. Las pruebas usan IDs de prueba explícitos.
- **Diferencia en MIXTO.** Si la decisión D2 cambia, la consulta de MIXTO cambia. Esa parte queda aislada en una sola consulta.
- **Base compartida.** Las pruebas en vivo corren contra `cotizaciones_db`. Cualquier registro modificado se restaura y se anota.
