# Tasks: cargue masivo de ítems en el MF (issue 110)

Cada tarea incluye su verificación. Las pruebas se escriben antes de la implementación, y se confirma que fallan antes de implementar.

## 1. Llamada al MID

- [ ] 1.1 Prueba: el método envía `base64data`, `enlace_plantilla` y `UsuarioCreacionId` al endpoint, y no envía el prefijo `data:`. Verificar que falla antes de implementar.
- [ ] 1.2 Implementar el método. Verificar que 1.1 pasa.
- [ ] 1.3 Prueba: `201`, `206`, `400`, `502` y la falta de respuesta producen los estados y mensajes de `design.md`. Verificar que pasa.

## 2. Conteo de filas

- [ ] 2.1 Prueba: un archivo con título, encabezado en la fila 2 y tres filas con datos cuenta tres; las filas vacías no cuentan. Verificar que falla antes de implementar.
- [ ] 2.2 Prueba: un archivo que supera el tope se rechaza antes de la llamada. Verificar que falla antes de implementar.
- [ ] 2.3 Implementar el conteo y el rechazo. Verificar que 2.1 y 2.2 pasan.

## 3. Procesamiento en la vista

- [ ] 3.1 Prueba: `cargarItems()` llama al MID y no genera ítems simulados. Verificar que falla antes de implementar.
- [ ] 3.2 Reemplazar la simulación por la llamada real. Verificar que 3.1 pasa.
- [ ] 3.3 Prueba: mientras la llamada está en curso, el portal queda bloqueado; al terminar, se libera. Verificar que pasa.
- [ ] 3.4 Prueba: si no hay respuesta, no se reintenta la llamada y se muestra "resultado desconocido". Verificar que pasa.
- [ ] 3.5 Prueba: la respuesta del lote se muestra en el portal con los tres estados de `plan_anual_auditoria_mf`: éxito total, observaciones (filas aceptadas con su `DetSolicitudCotizacionId` y filas rechazadas con `Idx` y `Error`) y fallido. Verificar que pasa.

## 4. Visibilidad

- [ ] 4.1 Prueba: en el asistente con `esEdicion` activo, el selector de modo de registro no aparece y el cargue no puede dispararse. Verificar que falla antes de implementar.
- [ ] 4.2 Pasar `esEdicion` del asistente a `paso-items` y ocultar el selector de modo en ese caso. Verificar que 4.1 pasa y que la alta manual sigue igual.

## 5. Plantilla

- [ ] 5.1 Verificar que la descarga de la plantilla sigue deshabilitada con su mensaje actual.
- [ ] 5.2 Bloqueado por la descarga: cuando la plantilla esté disponible, el MF descarga el archivo desde el botón del formulario, guarda su enlace y lo envía como `enlace_plantilla`. Verificar que el cuerpo del cargue incluye el enlace.

## 6. Verificación de integración

- [ ] 6.1 Ejecutar la suite del MF (`npm test` o el comando del proyecto) y verificar que todo pasa.
- [ ] 6.2 Verificar en el navegador un lote completo, un lote con filas rechazadas y una falta de respuesta, con registro en `commentarios/verificacion/`.
