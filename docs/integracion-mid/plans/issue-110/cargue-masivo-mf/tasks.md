# Tasks: cargue masivo de ítems en el MF (issue 110)

Cada tarea incluye su verificación. Las pruebas se escriben antes de la implementación, y se confirma que fallan antes de implementar.

## 1. Llamada al MID

- [x] 1.1 Prueba: el método envía `base64data`, `enlace_plantilla` y `UsuarioCreacionId` al endpoint, y no envía el prefijo `data:`. Verificar que falla antes de implementar.
- [x] 1.2 Implementar el método. Verificar que 1.1 pasa.
- [x] 1.3 Prueba: `201`, `206`, `400`, `502` y la falta de respuesta producen los estados y mensajes de `design.md`. Verificar que pasa.

## 2. Conteo de filas

- [x] 2.1 Prueba: un archivo con título, encabezado en la fila 2 y tres filas con datos cuenta tres; las filas vacías no cuentan. Verificar que falla antes de implementar.
- [x] 2.2 Prueba: un archivo que supera el tope se rechaza antes de la llamada. Verificar que falla antes de implementar.
- [x] 2.3 Implementar el conteo y el rechazo. Verificar que 2.1 y 2.2 pasan.

## 3. Procesamiento en la vista

- [x] 3.1 Prueba: `cargarItems()` llama al MID y no genera ítems simulados. Verificar que falla antes de implementar.
- [x] 3.2 Reemplazar la simulación por la llamada real. Verificar que 3.1 pasa.
- [x] 3.3 Prueba: mientras la llamada está en curso, el portal queda bloqueado; al terminar, se libera. Implementado con `AlertService.mostrarEspera` y `cerrarEspera` (aviso de SweetAlert2 sobre toda la pantalla), en lugar de una capa propia, que quedaba debajo de la barra de acciones. Verificar en el navegador (B8).
- [x] 3.4 Prueba: si no hay respuesta, no se reintenta la llamada y se muestra "resultado desconocido". Verificar que pasa.
- [x] 3.5 Prueba: la respuesta del lote se muestra en el portal con los tres estados de `plan_anual_auditoria_mf`: éxito total, observaciones (filas aceptadas con su `DetSolicitudCotizacionId` y filas rechazadas con `Idx` y `Error`) y fallido. Verificar que pasa.

## 4. Visibilidad

Grupo reemplazado por el grupo 7 (decisión del 17 de diciembre). Las tareas se conservan como historial: el cargue ya no se oculta en edición.

- [x] 4.1 Prueba: en el asistente con `esEdicion` activo, el selector de modo de registro no aparece y el cargue no puede dispararse. Verificar que falla antes de implementar.
- [x] 4.2 Pasar `esEdicion` del asistente a `paso-items` y ocultar el selector de modo en ese caso. Verificar que 4.1 pasa y que la alta manual sigue igual.

## 7. Cargue masivo disponible en edición (decisión del 17 de diciembre)

Decisión: en esta etapa el cargue masivo debe estar disponible cuando la solicitud está en edición. Reemplaza la visibilidad del grupo 4. Motivo: confirmación del usuario. No hay un requerimiento escrito que lo sustente.

- [x] 7.1 Prueba: en el asistente con `esEdicion` activo, el selector de modo de registro aparece. Verificar que falla antes de implementar. Verificado: falló con `null` en lugar de elemento; después de implementar, pasa.
- [x] 7.2 Prueba: en edición, con el modo masivo elegido, aparece la vista de cargue (parámetros y archivo). Verificar que falla antes de implementar. Verificado: falló por falta del texto del panel; después de implementar, pasa.
- [x] 7.3 Prueba: en edición, `cargarItems()` llama al MID con el `versionId` de la solicitud y el cuerpo del cargue. Verificar que falla antes de implementar. Verificado: falló porque el MID no recibió la llamada; después de implementar, pasa.
- [x] 7.4 Quitar en `paso-items` las condiciones que ocultan el selector de modo, la vista de cargue y el procesamiento cuando `esEdicion` es verdadero. Verificar que 7.1 a 7.3 pasan y que las pruebas de la alta manual siguen igual. Verificado: `paso-items.component.spec.ts` con 50 de 50 pruebas en verde.
- [x] 7.5 Si la entrada `esEdicion` de `paso-items` queda sin uso, retirarla del componente y del asistente. Verificar que la suite del MF pasa. Verificado: la entrada se retiró del componente y del enlace en el asistente. Suite completa del MF: 24 de 24 archivos y 244 de 244 pruebas en verde. Build de desarrollo sin errores.

## 5. Plantilla

- [ ] 5.1 Verificar que la descarga de la plantilla sigue deshabilitada con su mensaje actual.
- [ ] 5.2 Bloqueado por la descarga: cuando la plantilla esté disponible, el MF descarga el archivo desde el botón del formulario, guarda su enlace y lo envía como `enlace_plantilla`. Verificar que el cuerpo del cargue incluye el enlace. Falta para cerrar: subir la plantilla a Nuxeo y registrar su enlace en `PLANTILLA_ITEMS_ENLACE` (`src/environments/environment.ts`).

## 6. Verificación de integración

- [x] 6.1 Ejecutar la suite del MF (`npm test` o el comando del proyecto) y verificar que todo pasa.
- [x] 6.2 Verificar en el navegador un lote completo, un lote con filas rechazadas y una falta de respuesta, con registro en `commentarios/verificacion/`.
