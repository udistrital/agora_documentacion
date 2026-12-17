# Proposal: mostrar columna y valor en los errores del cargue (MF, issue 110)

Plan parcial sin spec. El MF `gestion_cotizaciones_mf` no tiene root de OpenSpec. El comportamiento que consume viene del cambio `mostrar-columna-valor-rechazo-cargue` del MID (`cotizaciones_mid:openspec/changes/mostrar-columna-valor-rechazo-cargue/`). Este plan cubre solo el lado del MF y debe publicarse junto con ese cambio.

## Por qué

La tabla de rechazos del paso 3 muestra solo el número de fila y un motivo genérico. El usuario debe buscar en la plantilla la columna y el valor que causan el error. Con el cambio del MID, cada error llega con su letra de columna y el texto de la celda, y el MF debe mostrarlos.

## Qué cambia

- `FilaRechazadaCargue` (`cargue-masivo.model.ts`) agrega `Columna: string` (letra del archivo, `""` en motivos de lote) y `Valor: string | null` (`null` cuando no se muestra el texto).
- Un rechazo puede repetir el mismo `Idx`, porque cada error de una fila tiene su entrada. La tabla muestra una fila por error.
- El balance (`mostrarResultado` en `paso-items.component.ts`) cuenta `rechazados` como filas distintas, no como entradas de `Erróneos`. `total` sigue siendo `aceptados + rechazados`.
- La tabla de rechazos muestra la columna como "Columna F", el valor entre comillas, y el motivo. Un valor vacío se muestra como "(vacío)". Un valor `null` no se muestra.
- La clave de `@for` deja de usar `fila`, porque ya no es única en la lista.
- Una respuesta sin los campos nuevos se muestra como antes: columna vacía y sin valor.

## Fuera de alcance

- Cambios en el MID o en su especificación. Están en el cambio del MID.
- Agrupar los errores de una fila en una sola línea. Se evalúa después de ver la tabla en uso.
- Descargar o resaltar la celda en la plantilla.
- Plantilla oficial y su enlace en Nuxeo, que siguen en la tarea 5.2 del plan del cargue masivo del MF.
