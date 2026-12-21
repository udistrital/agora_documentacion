# Propuesta: crear la modificación de una solicitud (front)

## Motivo

Una solicitud enviada solo se puede cambiar creando una modificación, que es una versión nueva en Borrador. Hoy el botón "Solicitar modificación" del MF no llama al MID: `iniciarEdicionRestringida` en `solicitudes.service.ts` cambia el estado de una fila en memoria. Por eso el editor de modificación no tiene un borrador real que guardar ni ítems reales que cargar.

El MID ya expone (o expondrá en el cambio `crear-modificacion-solicitud` de `cotizaciones_mid`) `POST /v1/solicitud/modificar/{idMst}`, que crea esa versión. Este plan conecta el MF con ese endpoint. La issue 107 es el contexto.

## Decisión

- La acción "Solicitar modificación" llama a `POST /v1/solicitud/modificar/{idMst}`, con `idMst` igual a `mid.solicitudId` de la fila.
- Con la respuesta, el MF guarda el `Data.Id` de la versión de modificación como `mid.versionId` de la fila y abre el editor con ese identificador. A partir de ahí, ítems y datos del borrador usan esa versión.
- En el editor de modificación se oculta el cargue masivo. El editor usa el modo restringido, y en ese modo el selector de modo muestra solo el registro individual.
- Las reglas de edición por estado no cambian. Los pasos editables en modo restringido siguen siendo los de `reglas-edicion-solicitud.service.ts`.

## Alcance

- Servicio HTTP de solicitud: método nuevo para `POST /v1/solicitud/modificar/{idMst}`.
- `iniciarEdicionRestringida`: llamar al servicio real, en lugar de cambiar la fila en memoria, cuando la fila tiene `mid.solicitudId`.
- Asistente de solicitud: ocultar la opción masiva en modo restringido.
- Pruebas unitarias de los servicios y del asistente afectados.

## Fuera de alcance

- Vistas de modificación pendiente, resuelta, rechazada y la bandeja del ordenador. Dependen de estados de la PR #12, que no está en `develop`.
- Aprobación y rechazo de la modificación.
- Cambios en `cotizaciones_mid` y `cotizaciones_crud`. Sus cambios están en `openspec/changes/crear-modificacion-solicitud/`.
- Cambios en `gestion_proveedores_cotizaciones_mf`.
