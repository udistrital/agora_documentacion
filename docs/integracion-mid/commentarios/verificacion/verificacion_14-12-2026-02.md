# Verificación en la interfaz del MF: usuario de auditoría y botones deshabilitados, 14 de diciembre de 2026

Esqueleto pendiente de ejecutar. Marcar cada casilla cuando el escenario pase y anotar el resultado observado. Si un paso no se puede ejecutar, anotar el motivo en lugar de marcarlo. No registrar como exitoso un escenario que no se ejecutó.

Alcance: el MF envía `persona_id` como `UsuarioCreacionId` y `UsuarioModificacionId` en las escrituras de ítems (`gestion_cotizaciones_mf:src/app/modules/cotizaciones/models/items-mid.mapper.ts`), y los botones deshabilitados muestran el estilo gris. La validación de la API del MID está en `verificacion_14-12-2026-01.md`.

## Prerrequisitos

- [x] MID en `http://localhost:8084` corre el build del change `auditoria-usuario-items-solicitud`. Comprobación: un `POST` de ítem sin `UsuarioCreacionId` responde 400 con "UsuarioCreacionId debe ser un entero positivo" (no "campos no permitidos"). Si el MID en 8084 sigue en el build anterior, esta verificación no se ejecuta.
- [x] CRUD en `http://localhost:8085/v1/hist_mst_solicitud_cotizacion/?limit=1` responde 200.
- [x] MF en `http://localhost:4204/` responde 200.
- [x] Root en `http://localhost:4200/` responde 200 y la sesión está iniciada con un usuario de rol `JEFE_DEPENDENCIA` u `ORDENADOR_DEL_GASTO`.
- [x] `localStorage` contiene `persona_id` válido. Anotar el valor descifrado que usará el MF: 292829
- [x] DevTools abierto en Network, filtrando `8084` y `8085`.
- [x] Versión de prueba en estado Borrador. Anotar `V` (`hist_mst_solicitud_cotizacion.id`): 277. Anotar sus datos de restauración antes de empezar (ver sección de datos).

Rutas usadas:

- Nueva solicitud: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/nueva`
- Detalle y pestaña "Ítems": `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/{id}/items`. El `{id}` es `SOL-{vigencia}-{1000 + Id}`, donde `Id` es el que devuelve el POST del paso 1.

## 9.1 Alta de ítem con usuario de la sesión

- [x] Abrir el paso 3 de `V` y agregar un bien válido con nombre, descripción, unidad y cantidad.
- [x] Network: el `POST localhost:8084/v1/solicitud/V/detalle` contiene `UsuarioCreacionId` igual al `persona_id` anotado.
- [x] Network: la respuesta es 201.
- [x] La fila aparece en la tabla con el `Id` del MID.
- [x] Base: `usuario_creacion_id` del ítem y de su relación es el `persona_id` anotado. Anotar: ítem 109, relación 72.

Observado: ______

## 9.2 Edición de ítem con usuario de la sesión

- [x] Editar el ítem del paso 9.1 y cambiar la cantidad.
- [x] Network: el `PUT localhost:8084/v1/solicitud/V/detalle/{Id}` contiene `UsuarioModificacionId` igual al `persona_id` anotado, y no contiene `DetSolicitudCotizacionId`.
- [x] Network: la respuesta es 200.
- [x] Base: `usuario_modificacion_id` del ítem es el `persona_id` anotado, y `usuario_creacion_id` no cambió.

Observado: ______

## 9.3 Sin persona_id en la sesión

- [x] Borrar la clave `persona_id` de `localStorage` (anotar el valor original para restaurarlo: ______).
- [x] Agregar un ítem válido en el paso 3.
- [x] Esperado: no hay `POST` ni `GET` de ítems ni de versión a `8084` en Network.
- [x] Esperado: aparece el aviso "Usuario no disponible".
- [x] Restaurar `persona_id` en `localStorage` con el valor original y comprobar que el alta vuelve a enviarse.

Observado: ______

## 9.4 Botones deshabilitados en el paso 3 (estado 409)

- [x] Capturar el estado actual de los botones "Agregar ítem", "Editar" y "Eliminar" en el paso 3 con la versión en Borrador.
- [x] Con `V` abierta en el paso 3, cambiar su estado a `PUBLICADA` (8195) por el CRUD, enviando el objeto completo.
- [x] Agregar un ítem: `POST` responde 409 y aparece el banner del estado de la versión.
- [x] Esperado: los botones de agregar, editar y eliminar están deshabilitados y muestran fondo, borde y texto grises (`--agora-resalte-neutro`, `--agora-borde-control`, `--agora-texto-deshabilitado`).
- [x] Esperado: el cursor sobre un botón deshabilitado es `not-allowed`.
- [x] Restaurar `EstadoId` a 8194 por el CRUD y comprobar que el paso 3 vuelve a permitir escribir.

Observado: ______

## Resultados

| Escenario | Fecha y hora | Resultado | Observaciones |
|---|---|---|---|
| Prerrequisitos | 14 de diciembre de 2026, 18:00 | Exitoso | |
| 9.1 Alta con usuario | 14 de diciembre de 2026, 17:50 | Exitoso | |
| 9.2 Edición con usuario | 14 de diciembre de 2026, 17:55 | Exitoso | |
| 9.3 Sin persona_id | 14 de diciembre de 2026, 18:05 | Exitoso | |
| 9.4 Botones deshabilitados en el paso 3 | 14 de diciembre de 2026, 18:15 | Exitoso | |
