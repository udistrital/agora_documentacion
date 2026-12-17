# Design: cargue masivo de ítems en el MF (issue 110)

Ver `proposal.md` para el alcance.

## Llamada al MID

- Agregar un método a `SolicitudItemsMidService` (`services/solicitud-items-mid.service.ts`) que envíe `base64data`, `enlace_plantilla` y `UsuarioCreacionId` al endpoint de cargue. El `enlace_plantilla` es el enlace de la plantilla descargada, y el MID lo guarda sin validarlo (decisión del 16 de diciembre). El valor de `UsuarioCreacionId` es `persona_id`, obtenido con `UserService.getPersonaId()`.
- Si `getPersonaId()` no devuelve un valor válido, no llamar al MID y mostrar el mismo aviso que usan las escrituras de ítems (ver `plans/issue-93/auditoria-usuario-items-y-botones-deshabilitados`).
- El archivo se convierte a base64 sin el prefijo `data:`.
- Mapear las respuestas: `201` muestra el resultado completo; `206` muestra el resultado con los tres estados de `plan_anual_auditoria_mf` (éxito, observaciones, fallido), con `DetSolicitudCotizacionId` para las filas aceptadas e `Idx` y `Error` para las rechazadas; `400` muestra el mensaje y no cambia la lista; `502` con `Data` (resumen de `Correctos` y `Erróneos`) muestra "resultado no registrado"; `502` sin `Data` muestra el error de Parámetros o del CRUD, sin ítems creados; sin respuesta muestra "resultado desconocido". Los motivos de las filas rechazadas son los que devuelve el MID, incluidos los de fallo del CRUD por fila ("no fue posible registrar el ítem", "no fue posible relacionar el ítem con la versión") y "la versión no está en Borrador".

## Conteo de filas

- Biblioteca: SheetJS (`xlsx`), la misma que usa `plan_anual_auditoria_mf`. La versión y la fuente de instalación se confirman antes de agregarla a `package.json`.
- Contar sobre la primera hoja. La fila de encabezado se busca por nombre de columna (`Tipo`, `Nombre`, `Descripción`, `Unidad`, `Cantidad`) en las primeras 50 filas, igual que en el MID. Las filas anteriores al encabezado y las filas totalmente vacías no cuentan.
- El tope se guarda como constante con comentario que indica su origen (medición del procesamiento local).

## Spinner y bloqueo

- Mientras la llamada está en curso, un overlay bloquea la interacción del portal. Un solo usuario usa la aplicación a la vez, por lo que no se bloquean ítems en el MID.

## Vista de modificación

- El cargue vive en el paso 3 del asistente (`asistente-solicitud.component.html`), que usa el mismo componente `<paso-items>` en creación y en edición. Los pasos 2 y 3 son editables en los dos modos de edición (`PASOS_EDICION_COMPLETA` y `PASOS_EDICION_RESTRINGIDA` en `reglas-edicion-solicitud.service.ts`), así que sin cambios el cargue aparecería en la modificación.
- El asistente pasa `esEdicion` a `paso-items`, y el componente oculta el selector de modo de registro cuando esa entrada es verdadera. (Vigente hasta el 17 de diciembre.)
- **Revisión del 17 de diciembre.** El cargue masivo queda disponible en la modificación en esta etapa, según la confirmación del usuario. Se retira la condición `esEdicion` del selector de modo, de la vista de cargue y del procesamiento en `paso-items`. Las tareas del grupo 7 de `tasks.md` describen el cambio.

## Pendientes

- Tope de filas: la medición del MID está hecha (16 de diciembre): 50 filas en 0,81 s, unos 16 ms por fila. El valor del tope lo fija el MF.
- Tiempo máximo entre MF y MID: se verifica en el despliegue, porque el MID procesa el archivo dentro de la petición.
- Plantilla: bloquea la descarga.
