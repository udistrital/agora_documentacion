# Design: mostrar columna y valor en los errores del cargue (MF)

## Contexto

- `gestion_cotizaciones_mf:src/app/modules/cotizaciones/models/cargue-masivo.model.ts`: tipos de `Erróneos`.
- `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/asistente-solicitud/paso-3-items/paso-items.component.ts`: `mostrarResultado` calcula el balance y mapea `Erróneos` a `rechazos`.
- `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/asistente-solicitud/paso-3-items/paso-items.component.html`: tabla "Detalle de registros no procesados", con `@for (rechazo of balance()?.rechazos; track rechazo.fila)`.

Hoy el balance cuenta `rechazados` como `Erróneos.length`. Con varios errores por fila, ese conteo deja de ser el de filas.

## Metas / No metas

**Metas:**
- Mostrar la columna y el valor de cada error.
- Contar filas rechazadas, no errores, en el balance y en el encabezado de la tabla.
- Mantener la tabla válida con entradas que repiten `Idx`.

**No metas:**
- No cambiar el MID ni su contrato más allá de los campos definidos en su cambio.
- No cambiar el flujo de envío, el bloqueo de espera ni el tratamiento de resultado desconocido.

## Decisiones

**Una fila por error en la tabla.** Cada entrada de `Erróneos` ocupa una línea con la fila, la columna, el valor y el motivo. Alternativa: agrupar por fila y listar sus errores dentro de una celda. Se descarta por ahora porque la tabla actual tiene una línea por entrada, y el agrupamiento cambia el diseño del componente. Queda como evaluación posterior.

**Conteo de filas distintas.** `rechazados` es el número de `Idx` distintos en `Erróneos`. El texto "N filas inválidas" usa ese mismo número. `total` se calcula con ese conteo, de modo que `aceptados + rechazados` sigue igual al total de filas.

**Valor como texto escapado.** El valor sale de la plantilla del usuario y se muestra con interpolación de Angular, sin `innerHTML`. Angular escapa el contenido.

**Clave de la tabla.** Se usa `$index`, porque la lista se reemplaza completa en cada resultado y no se reordena. Usar `fila` como clave da claves repetidas y Angular lo reporta en desarrollo.

**Respuestas sin campos nuevos.** Si `Columna` no existe, se trata como `""`. Si `Valor` no existe, se trata como `null`. El MF puede recibir registros anteriores al cambio, y la vista no debe fallar con ellos.

## Riesgos / compensaciones

- **[Despliegue desalineado]** Si el MF se publica antes que el MID, el balance cuenta errores como filas, y la tabla no muestra columna ni valor. → Publicar ambos cambios juntos. El MF tolera la respuesta antigua, pero el conteo sería incorrecto con la respuesta nueva si el MID aún no está publicado. Por eso la publicación es conjunta.
- **[Valor largo]** El MID recorta a 50 caracteres. → La celda de la tabla no necesita truncado adicional. Si el texto ocupa más de una línea, se ajusta con CSS existente de la tabla.

## Plan de migración

- Publicar el MID y el MF en la misma ventana.
- Reversión: revertir el MF y el MID en conjunto. Un MF anterior con un MID nuevo cuenta errores como filas.
