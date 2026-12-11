# Propuesta: integración del MF con los ítems de la solicitud

## Por qué

El MID de Cotizaciones ya expone los endpoints de ítems de una versión de solicitud (`cotizaciones_mid`, change `registro-items-solicitud`, verificado en vivo el 10 y el 11 de diciembre de 2026). El MF `gestion_cotizaciones_mf` todavía no los usa: el paso 3 del asistente y la pestaña "Ítems" del detalle trabajan con datos simulados.

Este plan cubre solo la parte del MF que consume esos endpoints. No cambia el MID.

## Alcance

Incluido:

- Cambio previo en el MID: `MaxDetSolicitudCotizacionId` en `GET /v1/solicitud/{hist_mst_id}`. Es el primer grupo del plan.
- Leer los ítems activos de una versión y mostrarlos en la pestaña "Ítems" del detalle (S-03).
- Registrar, editar y eliminar ítems desde el paso 3 del asistente (S-02), sincronizándolos con el MID cuando la versión existe.
- Consumir `MaxDetSolicitudCotizacionId` del MID para asignar `DetSolicitudCotizacionId`. Los reintentos de un ítem reutilizan el identificador de su primer intento.
- Mostrar y tratar los errores del MID (`400`, `404`, `409`, `502`) en el asistente y en el detalle.
- Deshabilitar el cargue masivo por plantilla. El MID no lo soporta en esta entrega.

Excluido:

- Las demás pestañas del detalle (general, presupuesto, contratación, proveedores, documentos, historial). Siguen en mock.
- Edición de ítems en las modificaciones (S-04, modo restringido y completo). Depende de crear versiones de modificación en el MID, que no está implementado.
- Listado de solicitudes desde el MID. El MID no expone ese endpoint.
- Integración con SICAPITAL y autenticación.
- Cargue masivo.

## Identificadores

- En el MF, el identificador de la versión se llama `hist_mst_id`. En el MID es `hist_mst_solicitud_cotizacion.id`, y es el `{id}` de `/v1/solicitud/{id}/detalle`. `mst_id` es la solicitud raíz.
- Cada ítem usa `hist_det_solicitud_cotizacion.id` como `{detalleId}`.
- `DetSolicitudCotizacionId` es el identificador local del ítem dentro de la solicitud. Lo asigna el MF, según la decisión del 9 de diciembre.

## Qué cambia

- Un cliente HTTP nuevo para `/v1/solicitud/{id}/detalle`, con el mismo patrón del cliente de solicitud que ya existe (`SolicitudCotizacionMidService`).
- Un mapeo entre el contrato del MID y el modelo `ItemSolicitud` del MF.
- Llamadas al MID en las acciones del paso 3 y en la carga de la pestaña "Ítems".
- Un estado de error por operación, visible al usuario.

## Dependencias

- Change `registro-items-solicitud` del MID, archivado el 11 de diciembre con sus grupos 1 a 15 completos. El grupo 13 (máximo de `DetSolicitudCotizacionId` en `GET /v1/solicitud/{id}`) está implementado y verificado en vivo, así que el paso 3 ya puede usarlo. El grupo 14 (corrección de #92 sobre `RegistroActual` y concurrencia) está implementado y verificado. El grupo 15 (`tipo_registro` como valor libre) está aplicado. El MF no depende de ninguno de los dos últimos.
- `cotizaciones_mid` en `localhost:8084/v1`, configurado en `COTIZACIONES_MID_SERVICE`.
- `cotizaciones_crud` en 8085 y Parámetros, para las operaciones que el MID hace por dentro.

## Entorno

El MF corre bajo `agora_root_mf` en el puerto 4200. El MF escucha en 4204 por separado (verificado el 11 de diciembre). La verificación en vivo se hace a través del root en 4200.
