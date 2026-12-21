# Diseño: crear la modificación de una solicitud (front)

## Contexto

- `iniciarEdicionRestringida(id)` en `gestion_cotizaciones_mf:src/app/modules/cotizaciones/services/solicitudes.service.ts` cambia el estado de la fila a `modificando-solicitud` en memoria. No llama al MID.
- El botón de la vista de detalle abre `:id/solicitar-modificacion`, que usa `EditarSolicitudComponent`. Esa pantalla lee el borrador desde el MID con `GET /v1/solicitud/{id}`, usando el identificador de versión.
- Las filas del listado guardan `mid: { versionId, solicitudId }` (decisión del 11 de diciembre de 2026). `solicitudId` es `mst_solicitud_cotizacion.id`; `versionId` es `hist_mst_solicitud_cotizacion.id` de la versión que se edita.
- `paso-items.component.ts` define las tarjetas de modo `individual` y `masivo`. La tarjeta masiva no tiene condición de visibilidad.
- En el MID, la modificación se abre con `POST /v1/solicitud/modificar/{idMst}` (cambio `crear-modificacion-solicitud`). Responde `201` con `Data.Id` (versión nueva), `Data.SolicitudId` y `Data.EstadoId`.

## Decisiones

### D1. Llamada al MID desde la acción

`iniciarEdicionRestringida` llama a `POST /v1/solicitud/modificar/{idMst}` cuando la fila tiene `mid.solicitudId`. El cuerpo lleva `UsuarioCreacionId` con el `persona_id` del almacenamiento local, como en el resto de las operaciones con auditoría.

Cuando la fila no tiene `mid.solicitudId`, se conserva el comportamiento actual. Es un caso de demostración que no existe en el flujo real, y se mantiene para no romper las pruebas de la vista simulada.

### D2. Identificador de la versión de modificación

La respuesta `Data.Id` se guarda como `mid.versionId` de la fila. Desde entonces, ítems y borrador usan ese identificador. El `mid.solicitudId` no cambia.

Alternativa descartada: volver a consultar la solicitud para obtener la versión vigente. El MID ya devuelve la versión nueva, así que la consulta sobraría.

### D3. Errores

- `409`: la solicitud está en Borrador, o ya hay una modificación abierta. La acción no navega al editor y muestra un aviso con el mensaje del MID.
- `502`: el MID no pudo completar la apertura. Se muestra un aviso y la fila no cambia de estado. Como la apertura puede quedar a medias en el MID, el aviso indica que hay que revisar la solicitud antes de reintentar.
- `401` o `403`: se trata como en el resto de las llamadas al MID.

### D4. Cargue masivo en modo restringido

El asistente ya recibe `modoEdicion` y lo pasa a `paso-items`. Cuando el modo es `restringida`, `paso-items` no muestra la tarjeta masiva. Si el borrador venía en modo masivo, el asistente lo vuelve a individual, como hoy.

Decisión de alcance: el modo restringido cubre también `enviada-proveedores`, `enviada-con-modificaciones` y `modificacion-rechazada`. En esos estados el cambio también es una modificación, así que el cargue queda oculto en todos ellos.

### D5. Reglas de edición

`PASOS_EDICION_RESTRINGIDA` no cambia. Los pasos 2 y 3 siguen siendo los editables en modo restringido. Si el MID no admite algún cambio en una modificación, lo informará con `409` o `400`, y el MF lo mostrará como cualquier otro error de guardado.

## Riesgos

- **Apertura parcial en el MID.** Si el MID crea la versión y no completa la copia, la versión puede quedar abierta. El MF no sabe si la apertura quedó a medias, salvo por el mensaje del `502`. → El aviso indica revisar la solicitud antes de reintentar.
- **Datos simulados en el resto del módulo.** Otras vistas de modificación siguen en memoria. → Fuera de alcance; se documenta en la propuesta.
- **Identificador de versión en la ruta.** La pantalla de edición recibe el identificador de la fila. Después de abrir la modificación, la ruta debe apuntar a la versión nueva, no a la vigente. → Se verifica en las pruebas de la tarea 2.3.

## Verificación

- Pruebas del servicio: la llamada usa la ruta nueva, el cuerpo con `UsuarioCreacionId`, y mapea la respuesta a `mid.versionId`.
- Pruebas del asistente: en modo restringido no aparece la tarjeta masiva.
- Verificación en vivo contra el MID con la versión abierta, siguiendo el registro de `commentarios/verificacion/`.
