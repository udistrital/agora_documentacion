# Verificación 22-12-2026-01: interfaz de modificación de solicitud (issue 107)

Plan de verificación del cambio `gestion_cotizaciones_mf:feature/issue-107/crear-modificacion-solicitud` después de implementar el plan `crear-modificacion-solicitud`.

Las casillas empiezan sin marcar. Marcar cada casilla únicamente después de observar el comportamiento indicado y registrar el resultado en `Observado`. Si un caso no se puede ejecutar, indicar el bloqueo en lugar de marcarlo. No registrar como exitoso un escenario que no se ejecutó.

## Alcance

- Crear una modificación real desde una solicitud enviada.
- Confirmar que la nueva versión se abre con su `Id` y no con el `mst_solicitud_cotizacion.id`.
- Confirmar que el cargue masivo desaparece en modo restringido.
- Confirmar los mensajes de `409` y `502` sin navegación o cambio incorrecto de estado.

## Prerrequisitos

- [x] MID en `http://127.0.0.1:8084` responde. Comprobación mínima: `GET /v1/solicitud/detalle/999999` responde `404`. Observado: ______
- [x] CRUD en `http://127.0.0.1:8085/v1/hist_mst_solicitud_cotizacion/` responde `200`. Observado: ______
- [x] MF en `http://127.0.0.1:4204/` responde `200`. Observado: ______
- [x] Root en `http://127.0.0.1:4200/` responde `200` y hay una sesión iniciada con un rol que pueda modificar solicitudes. Observado: ______
- [x] El cambio del front está desplegado en el entorno local y las pruebas unitarias relacionadas pasan. Comando esperado: `npx jest src/app/modules/cotizaciones/services/solicitud-cotizacion-mid.service.spec.ts src/app/modules/cotizaciones/solicitante/pages/asistente-solicitud/paso-3-items/paso-items.component.spec.ts --runInBand`. Observado: ______
- [x] DevTools está abierto en Network con filtros `8084` y `8085`. Observado: ______
- [x] Existe una solicitud enviada disponible para prueba y no tiene una modificación abierta. Anotar maestro `mst_solicitud_cotizacion.id`: 1589
- [x] En el listado se conoce la versión vigente de la solicitud y su `hist_mst_solicitud_cotizacion.id`. Anotar versión vigente: 393
- [x] `localStorage` contiene un `persona_id` válido. Anotar el valor restaurable: 292829

## Datos de prueba preparados

Preparados el 22 de diciembre de 2026 en la base local mediante una transacción SQL. Se creó un expediente independiente; no se modificaron los registros anteriores.

| Dato | Valor |
|---|---|
| Maestro `mst_solicitud_cotizacion.id` | `1589` |
| Versión vigente `hist_mst_solicitud_cotizacion.id` | `393` |
| Estado | `ENVIADA_PROV_COT` (`8195`, enviada a proveedores) |
| Ítems `hist_det_solicitud_cotizacion.id` | `133`, `134`, `135` |
| Historial de estado | `63` |
| Relaciones de ítems | `92`, `93`, `94` |

El CRUD respondió `200` al consultar la versión, el historial, las tres relaciones y los tres ítems. El MID respondió `200` para `GET /v1/solicitud/detalle/393` y `GET /v1/solicitud/393?terceroId=...`; el detalle devolvió tres ítems y estado `ENVIADA_PROV_COT`. Usar el maestro `1589` al iniciar la modificación; la ruta de edición debe usar el `Data.Id` que devuelva el POST, no `1589` ni `393`.

## U1 Apertura exitosa

- [x] Desde el listado o detalle, pulsar `Solicitar modificación` en el maestro `1589` (versión vigente `393`).
- [x] Network: `POST http://127.0.0.1:8084/v1/solicitud/modificar/{mst_solicitud_cotizacion.id}` responde `201`.
- [x] El cuerpo contiene `UsuarioCreacionId` igual al `persona_id` anotado.
- [x] En la respuesta, `Data.Id` es la nueva versión de modificación. Anotar `Id`: 394
- [ ] La interfaz navega a la ruta de edición usando `Data.Id`, no usando el maestro ni la versión vigente. Anotar ruta observada: La interfaz navegó a ...solicitudes/393/solicitar-modificacion
- [x] Esperado: la pantalla muestra el asistente en modo `Modificación restringida`.

Observado: Aunque la URL muestra 393, el contenido sí muestra 394.

## U2 Contenido de la nueva versión

- [x] Network: `GET /v1/solicitud/{nuevaVersionId}` responde `200`.
- [x] Network: `GET /v1/solicitud/detalle/{nuevaVersionId}` responde `200`.
- [x] La tabla de ítems muestra los ítems activos copiados por el MID.
- [x] Los endpoints de agregar, editar y eliminar usan `{nuevaVersionId}`.
- [x] En ningún recorrido se usa la versión vigente anterior como identificador de escritura de la modificación.

Observado: Los detalles no tenían

## Hallazgos adicionales del 22 de diciembre

### Identificador de la ruta después de abrir la modificación

La apertura devolvió `201` con `Data.Id=394`, y la pantalla cargó el contenido de la versión 394. Sin embargo, la URL observada permaneció en `.../solicitudes/393/solicitar-modificacion`.

Esto **no es el resultado esperado**: la ruta de edición debe identificar la versión que se está editando (394), no la versión anterior (393). Por tanto, la comprobación de ruta de U1 no pasa y la tarea 2.3 de `plans/issue-107/crear-modificacion-solicitud/tasks.md` sigue pendiente. El código de `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.ts` intenta navegar con `respuesta.Id`, pero la navegación se dispara sin esperar ni comprobar su resultado; además, el componente conserva `solicitudId` del snapshot inicial y lo usa para acciones posteriores. Se requiere corregir y probar tanto la URL como guardar/volver al detalle con el identificador de versión nuevo.

### Listado de solicitudes mientras hay una modificación abierta

Con la versión 394 abierta (`RegistroActual=false`) y la versión 393 vigente (`RegistroActual=true`), se consultó:

```text
GET /v1/solicitudes-cotizacion/solicitante/292829?pagina=0&tamanio=100&busqueda=Prueba%20issue%20107
```

El MID respondió `200`, `Total=1`, con `Data[0].Id=393` y estado `ENVIADA_PROV_COT`; no incluyó la versión de modificación 394. Esto concuerda con el filtro actual `RegistroActual:true` en `cotizaciones_mid:services/solicitud_listado.go`. Es el comportamiento implementado del listado de versiones vigentes, pero deja pendiente cómo el MF debe encontrar o reanudar una modificación abierta sin intentar abrir otra y recibir `409`.

No se cambia aquí el contrato general del listado. Antes de implementarlo, definir si la lista debe devolver la modificación abierta por defecto, exponerla mediante un filtro/parámetro opcional, o devolver por separado los identificadores de versión vigente y modificación abierta. La decisión debe preservar los consumidores que esperan la versión vigente.

## U3 Cargue masivo oculto en modo restringido

- [x] Abrir el paso 3 de la modificación nueva.
- [x] Esperado: no aparece el bloque `.modos` ni la tarjeta `Cargue masivo de elementos`.
- [x] Esperado: solo está disponible el registro individual.
- [x] No aparece el panel `Parámetros y archivo de cargue masivo`.

Observado: ______

## U4 Error 409 con modificación duplicada o borrador

- [x] Forzar la respuesta `409` o ejecutar la acción sobre una solicitud que ya tenga una modificación abierta.
- [x] Esperado: no navega al editor.
- [x] Esperado: se muestra el mensaje devuelto por el MID.
- [x] Esperado: no cambia `mid.versionId` ni el estado de la fila en memoria.

Observado: ______

## U5 Error 502 de apertura parcial

- [x] Bloquear o provocar una respuesta `502` en `POST /v1/solicitud/modificar/{idMst}`.
- [x] Esperado: no navega al editor.
- [x] Esperado: se muestra el aviso de que hay que revisar la solicitud antes de reintentar.
- [x] Esperado: no cambia `mid.versionId` ni el estado de la fila.
- [x] Network: no hay una llamada adicional de recarga que reemplace el identificador de versión.

Observado: ______

## U6 Reglas de edición existentes

- [x] En modo restringido, el paso 2 permite únicamente la fecha de cierre editable definida por las reglas.
- [x] Los pasos 2 y 3 siguen siendo los editables.
- [x] Los pasos bloqueados no permiten cambios.
- [x] Guardar conserva la nueva versión y sus diferencias contra la versión vigente.
- [x] La primera modificación de un detalle inactiva la relación existente, crea una copia nueva del detalle y la relación de la nueva versión apunta a la copia.
- [x] Modificar por segunda vez el detalle no crea una tercera copia ni modifica las relaciones de la versión vigente; solo modifica la copia creada por la primera modificación.
- [x] La copia nueva de la primera edición de un detalle de tipo CARGUE_MASIVO queda de tipo REGISTRO_MANUAL.

Observado: ______

## Revisión transversal

- [x] Las llamadas a ítems usan `/v1/solicitud/detalle/{nuevaVersionId}` y no las rutas antiguas con parámetros al final.
- [ ] Los botones de edición siguen bloqueándose ante `409` o `502` según el contrato existente.
- [x] No aparecen peticiones masivas desde el modo restringido.

Observado: ______

```text
Maestro fixture: 1589
Versión fixture: 393
Nueva modificación creada al probar U1: ______
Historial de estado fixture: 63
Ítems fixture: 133, 134, 135
Relaciones fixture: 92, 93, 94
Historial/relaciones de la nueva modificación: ______
```

Orden de restauración: primero desactivar las relaciones e historial de estado de la modificación creada durante U1, luego esa versión; después desactivar las relaciones `92`–`94`, el historial `63`, la versión `393`, los detalles `133`–`135` y, por último, el maestro `1589`. Usar los `DELETE` lógicos del CRUD y anotar cualquier identificador adicional devuelto durante U1.
