# Tareas: integración del MF con los ítems de la solicitud

Cada tarea de implementación empieza con su prueba. La prueba se ejecuta antes del código y debe fallar por la causa esperada. Después se escribe el código mínimo para que pase, y se limpia.

El grupo 0 es el cambio del MID y se hace primero. Su texto de comportamiento se registrará en el delta del change abierto del MID al terminar este plan, según el flujo de OpenSpec. Equivalencia con cotizaciones_mid: 0.1 y 0.2 son el grupo 13.1; 0.3 es 13.2; 0.4 es 13.3.

## Grupo 0. Cambio en el MID: `MaxDetSolicitudCotizacionId` (grupo 13 de `registro-items-solicitud` en cotizaciones_mid)

- [x] 0.1 **Estado al 11 de diciembre:** 0.1 cubierto por el grupo 13.1 del MID, con pruebas en rojo antes de implementar.
- [x] 0.2 **Estado al 11 de diciembre:** 0.2 cubierto por el grupo 13.1 del MID: las pruebas fallaron por aserción antes de implementar.
- [x] 0.3 **Estado al 11 de diciembre:** 0.3 cubierto por el grupo 13.2 del MID; `go vet` y `go test ./...` en verde.
- [x] 0.4 **Estado al 11 de diciembre:** 0.4 cubierto por el grupo 13.3 del MID: `commentarios/verificacion/verificacion_11-12-2026-02.md`.

## Grupo 1. Preparación del MF

- [ ] 1.1 Confirmar el comando de pruebas del MF y que corre en el repositorio actual (`npm test` o el que indique `package.json`).
- [ ] 1.2 Confirmar que el MID responde en `localhost:8084/v1` y el CRUD en 8085.
- [ ] 1.3 Confirmar la URL base de `obtenerCatalogoParametro` y que apunta directo a Parámetros.
- [ ] 1.4 Leer la skill `inline-documentation` y aplicarla a todas las funciones y modelos nuevos o modificados.

## Grupo 2. Mapeo puro (sin Angular)

- [ ] 2.1 Pruebas del mapeo de `tipo` a `TipoBienServicioId` (bien a 8213, servicio a 8214, sin mixta) y de `unidadId` a `UnidadMedidaId`.
- [ ] 2.2 Pruebas de la validación previa al envío: `Nombre` y `Descripcion` obligatorios y no vacíos, `Cantidad` mayor que cero, hasta 12 enteros y 2 decimales.
- [ ] 2.3 Verificar que las pruebas fallan por ausencia de la función.
- [ ] 2.4 Implementar `models/items-mid.mapper.ts` con el mínimo para pasar las pruebas.
- [ ] 2.5 Pruebas de la conversión inversa: respuesta del MID a `ItemSolicitud`. `Id` pasa a `id`, y `unidad` queda vacío cuando el catálogo no lo resuelve.
- [ ] 2.6 Implementar la conversión inversa.

## Grupo 3. Cliente HTTP

- [ ] 3.1 Pruebas de `listar`, `registrar`, `editar`, `eliminar` y `maximoDetalle` con `HttpTestingController`, con la forma de URL y de cuerpo del contrato.
- [ ] 3.2 Pruebas de errores: `400`, `404`, `409`, `502`, error de red y envelope inválido.
- [ ] 3.3 Pruebas de `maximoDetalle`: lee `MaxDetSolicitudCotizacionId` de `GET /v1/solicitud/{hist_mst_id}`. Sin el campo, la función falla y no asigna identificador.
- [ ] 3.4 Verificar que las pruebas fallan por ausencia del servicio.
- [ ] 3.5 Implementar `services/solicitud-items-mid.service.ts` reutilizando la validación de URL de `SolicitudCotizacionMidService`.
- [ ] 3.6 Confirmar que `PUT` no envía `DetSolicitudCotizacionId`.

## Grupo 4. Lectura en la pestaña "Ítems"

- [ ] 4.1 Pruebas: la pestaña carga los ítems del MID con el `hist_mst_id` de la fila del listado.
- [ ] 4.2 Pruebas: estado vacío sin `hist_mst_id`, sin llamada al MID; estado de error ante `502`.
- [ ] 4.3 Verificar que las pruebas fallan.
- [ ] 4.4 Implementar la carga de ítems.
- [ ] 4.5 Confirmar que la pestaña conserva filtros, búsqueda y paginación.

## Grupo 5. Escritura de ítems en el paso 3

- [ ] 5.1 Pruebas de `agregarItem`: `DetSolicitudCotizacionId` es `MaxDetSolicitudCotizacionId + 1` leído antes del primer `POST` del ítem; un reintento del mismo ítem reutiliza ese identificador y no vuelve a leer el máximo; `201` actualiza la tabla con la respuesta; `400`, `409` o `502` no cambian la tabla.
- [ ] 5.2 Pruebas de `editarItem` y `eliminarItem`: éxito; `404` recarga la lista; `409` bloquea las acciones.
- [ ] 5.3 Pruebas de la ventana de error sin `hist_mst_id`: la acción no llama al MID y muestra el aviso de guardar el borrador primero.
- [ ] 5.4 Pruebas de que el formulario consume el catálogo `U_COMERCIO` directo de Parámetros y envía el id seleccionado como `UnidadMedidaId`.
- [ ] 5.5 Verificar que las pruebas fallan.
- [ ] 5.6 Implementar las acciones de escritura en `paso-items.component.ts` y, si hace falta, en `asistente-solicitud.component.ts`.
- [ ] 5.7 Implementar el consumo directo del catálogo `U_COMERCIO` en el formulario.

## Grupo 6. Mensajes de error

- [ ] 6.1 Pruebas del mensaje por código: `400` junto al campo o como aviso, `409` con el estado actual, `502` con reintento, error de red como resultado desconocido.
- [ ] 6.2 Implementar los mensajes y el bloqueo de acciones en `409`.

## Grupo 7. Cargue masivo deshabilitado

- [ ] 7.1 Prueba: la opción de cargue masivo está deshabilitada y muestra el mensaje de la siguiente entrega.
- [ ] 7.2 Verificar que falla, implementar y verificar que pasa.

## Grupo 8. Limpieza y documentación

- [ ] 8.1 Retirar el uso del mock de ítems solo para la ruta de ítems. Los mocks de las demás pestañas no cambian.
- [ ] 8.2 Documentar con `inline-documentation` todas las funciones, clases y configuración nuevas o modificadas.
- [ ] 8.3 Ejecutar la suite completa del MF y revisar que no haya pruebas rotas por el cambio.

## Grupo 9. Verificación en vivo

- [ ] 9.1 Confirmar el entorno: MID 8084, CRUD 8085, base 5432 y MF bajo `agora_root_mf` en 4200.
- [ ] 9.2 Flujo completo: crear solicitud, completar pasos 1 y 2, agregar un bien y un servicio, editar, eliminar, revisar la pestaña "Ítems".
- [ ] 9.3 Caso sin borrador guardado: ventana de error y sin escritura.
- [ ] 9.4 Caso `409`: cambiar el estado de la versión, comprobar que el paso 3 queda bloqueado y restaurar el estado.
- [ ] 9.5 Caso dependencia caída: detener Parámetros, comprobar el `502` en la interfaz y restaurar el servicio.
- [ ] 9.6 Registrar los resultados en `commentarios/verificacion/` con fecha.
- [ ] 9.7 Restaurar los registros creados por la verificación y anotar la restauración.

## Grupo 10. Entrega

- [ ] 10.1 Proponer el comando de commit exacto y pedir dos confirmaciones explícitas, separadas, antes de cualquier operación de Git que modifique el estado (`git-safety.md`).
