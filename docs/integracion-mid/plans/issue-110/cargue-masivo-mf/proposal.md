# Proposal: cargue masivo de ítems en el MF (issue 110)

Plan parcial sin spec. El MF `gestion_cotizaciones_mf` no tiene root de OpenSpec. Los requisitos del comportamiento del MID están en `cotizaciones_mid:openspec/changes/cargue-masivo-items-solicitud/`. Este plan cubre solo el lado del MF.

## Por qué

El paso 3 del asistente de solicitud tiene una vista de cargue masivo, pero el procesamiento es una simulación (`cargarItems()` en `paso-items.component.ts`). La issue 110 pide que el cargue registre ítems reales y que el MF informe el resultado real. La visibilidad del cargue en la modificación se revisó el 17 de diciembre (ver "Qué cambia").

## Qué cambia

- Reemplazar la simulación por una llamada al endpoint de cargue del MID (`POST /v1/solicitud/{hist_mst_id}/detalle/cargue-masivo`), que procesa el archivo en el MID.
- Contar las filas de datos de la primera hoja con SheetJS antes de enviar, y rechazar el archivo si supera el tope. La fila de encabezado se localiza por nombre de columna, porque la plantilla tiene un título encima. El tope se fija después de medir el procesamiento local (tarea 10.3 del change del MID).
- Mostrar un spinner que bloquea el portal mientras se espera la respuesta. No hay polling.
- Mostrar el resultado del lote en el portal: aceptados, rechazados y el motivo de cada fila rechazada, tal como lo devuelve el MID, con la misma presentación que `plan_anual_auditoria_mf`. El resultado no se descarga como archivo.
- Tratar la falta de respuesta como "resultado desconocido": no reintentar automáticamente y pedir revisar la solicitud antes de volver a cargar.
- Mantener deshabilitada la descarga de la plantilla hasta contar con el archivo en Nuxeo.
- Ocultar el cargue en la modificación: el asistente pasa `esEdicion` a `paso-items`, porque el paso 3 es editable en ambos modos de edición. **Revocado el 17 de diciembre:** el cargue debe estar disponible en la modificación en esta etapa (grupo 7 de `tasks.md`).

## Fuera de alcance

- Descarga de la plantilla desde Nuxeo (bloqueada: la plantilla no está disponible).
- Polling o estado intermedio.
- Validación de las reglas de texto, cantidad y catálogo. Las aplica el MID.
