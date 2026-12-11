# Especificación: ítems de la solicitud en el MF

> **Correcciones del 11 de diciembre.** `{id}` de las rutas de ítems es `hist_mst_id` (versión), y `mst_id` es la raíz. Sin `hist_mst_id`, toda acción de escritura muestra una ventana de error y no escribe. El formulario no lee ni envía la clasificación de la versión. Los reintentos de un `POST` reutilizan el `DetSolicitudCotizacionId` del intento fallido. El catálogo `U_COMERCIO` se consume directo de Parámetros.

## Propósito

Define cómo el MF `gestion_cotizaciones_mf` lee y escribe los ítems de una versión de solicitud de cotización a través del MID `cotizaciones_mid`. Solo cubre ítems. Las demás pestañas del detalle siguen en mock.

## Requisitos

### Requisito: Lectura de ítems de la versión

El MF SHALL mostrar en la pestaña "Ítems" los ítems activos de la versión identificada por `hist_mst_id`, tomados de `GET /v1/solicitud/{id}/detalle`.

#### Escenario: Versión con ítems

- **CUANDO** la pestaña se abre con un `hist_mst_id` que tiene ítems activos
- **ENTONCES** la pestaña muestra esos ítems con su `Nombre`, `Descripcion`, tipo, `UnidadMedidaId` resuelto a su nombre, y `Cantidad`

#### Escenario: Versión sin ítems

- **CUANDO** el MID responde `200` con una lista vacía
- **ENTONCES** la pestaña muestra su estado vacío

#### Escenario: Solicitud sin versión

- **CUANDO** la solicitud no tiene `hist_mst_id`
- **ENTONCES** la pestaña muestra su estado vacío y no llama al MID

### Requisito: Registro de un ítem

El MF SHALL enviar `POST /v1/solicitud/{id}/detalle` al agregar un ítem en el paso 3, cuando la versión tiene `hist_mst_id`.

#### Escenario: Registro exitoso

- **CUANDO** el usuario agrega un ítem válido y el MID responde `201`
- **ENTONCES** la tabla muestra el ítem con el `Id` del MID

#### Escenario: Identificador de ítem

- **CUANDO** el MF envía el primer `POST` de un ítem
- **ENTONCES** `DetSolicitudCotizacionId` es `MaxDetSolicitudCotizacionId + 1`, leído de `GET /v1/solicitud/{hist_mst_id}` antes de ese `POST`, y el MF no reutiliza el de otro ítem de la solicitud. Los reintentos del mismo ítem reutilizan ese identificador y no vuelven a leer el máximo

#### Escenario: Registro rechazado

- **CUANDO** el MID responde `400`
- **ENTONCES** la tabla no cambia y el mensaje del MID aparece junto al formulario

### Requisito: Edición de un ítem

El MF SHALL enviar `PUT /v1/solicitud/{id}/detalle/{detalleId}` al editar un ítem ya guardado, sin enviar `DetSolicitudCotizacionId`.

#### Escenario: Edición exitosa

- **CUANDO** el MID responde `200`
- **ENTONCES** la tabla muestra los valores que devolvió el MID

#### Escenario: Ítem sin relación con la versión

- **CUANDO** el MID responde `404`
- **ENTONCES** el MF recarga la lista de la versión y muestra que el ítem ya no existe

### Requisito: Eliminación de un ítem

El MF SHALL enviar `DELETE /v1/solicitud/{id}/detalle/{detalleId}` al eliminar un ítem guardado.

#### Escenario: Eliminación exitosa

- **CUANDO** el MID responde `200`
- **ENTONCES** el ítem sale de la tabla

### Requisito: Escrituras solo en Borrador

El MF SHALL bloquear las acciones de escritura cuando el MID responde `409`.

#### Escenario: Versión fuera de Borrador

- **CUANDO** el MID responde `409` a cualquier escritura
- **ENTONCES** el MF deshabilita las acciones de escritura del paso 3 y muestra el estado de la versión

### Requisito: Errores de dependencia

El MF SHALL tratar `502` y los errores de red como resultado desconocido, y SHALL recargar la lista de la versión antes de permitir un reintento.

#### Escenario: MID con error

- **CUANDO** el MID responde `502`
- **ENTONCES** el MF muestra que la operación pudo no completarse, recarga la lista y permite reintentar

#### Escenario: Reintento con el mismo identificador

- **CUANDO** el usuario reintenta un ítem cuyo `POST` respondió `502`, y la lista recargada no contiene un ítem con ese `DetSolicitudCotizacionId`
- **ENTONCES** el MF reenvía el `POST` con el mismo `DetSolicitudCotizacionId`, y el MID deja una sola relación activa para ese identificador

#### Escenario: Ítem ya presente tras el 502

- **CUANDO** la lista recargada contiene un ítem con el `DetSolicitudCotizacionId` del intento fallido
- **ENTONCES** el MF no reenvía el `POST` y muestra ese ítem en la tabla

### Requisito: Cargue masivo deshabilitado

El MF SHALL deshabilitar el cargue masivo por plantilla en esta entrega.

#### Escenario: Selección del modo masivo

- **CUANDO** el usuario elige el registro masivo
- **ENTONCES** la opción no cambia el modo y muestra que el cargue estará disponible en una entrega posterior

### Requisito: Unidad de medida

El MF SHALL enviar como `UnidadMedidaId` el valor del catálogo `U_COMERCIO` seleccionado, y SHALL mostrar el nombre que resuelve ese catálogo.

#### Escenario: Unidad seleccionada

- **CUANDO** el usuario elige una unidad del catálogo
- **ENTONCES** el `POST` o el `PUT` envía ese valor como `UnidadMedidaId`

## Fuera de alcance

- Pestañas general, presupuesto, contratación, proveedores, documentos e historial del detalle.
- Edición de ítems en modificaciones (S-04).
- Listado de solicitudes desde el MID.
- Cargue masivo por plantilla.
- Integración con SICAPITAL, autenticación y control de concurrencia.
