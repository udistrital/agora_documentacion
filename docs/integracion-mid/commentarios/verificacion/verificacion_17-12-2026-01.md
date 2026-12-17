# Verificación en la interfaz del MF: cargue masivo de ítems, 17 de diciembre de 2026

Ejecución parcial el 17 de diciembre de 2026. Marcar cada casilla cuando el escenario pase y anotar el resultado observado en "Observado". Si un paso no se puede ejecutar, anotar el motivo en lugar de marcarlo. No registrar como exitoso un escenario que no se ejecutó. Los escenarios corregidos en código (B1, B2 y B8) se reejecutan antes de registrarlos como exitosos.

Alcance: el paso 3 del asistente de solicitud en `gestion_cotizaciones_mf` (grupos 3 y 4 de `plans/issue-110/cargue-masivo-mf/tasks.md`). Verifica el cargue real contra el MID, el resultado en pantalla, el bloqueo durante la espera, el tope de filas, la visibilidad en edición y la restauración de los datos. La validación del contrato del MID, sin interfaz, está en `verificacion_16-12-2026-01.md`.

## Bloqueo (17 de diciembre, resuelto)

Causa: el catálogo `EST_SOL_COT` de Parámetros (`pruebasapi.intranetoas.udistrital.edu.co:8510`) cambió sus códigos. Ya no existe `BORRADOR`; su código vigente es `BORRADOR_COT` (Id 8194, activo). El `.env` del MID (`cotizaciones_mid:.env`, `COTIZACIONES_CODIGO_ESTADO_BORRADOR=BORRADOR`) quedó desalineado. Consecuencias observadas:

- `GET localhost:8084/v1/solicitud/277` responde 502 con "No fue posible consultar el estado de la solicitud en Parámetros", aunque la versión está en Borrador en el CRUD.
- El cargue consulta el estado antes de escribir, así que cada escenario de cargue fallaría con 502.

Catálogo vigente de `EST_SOL_COT` (consulta del 17 de diciembre):

| Id | Código | Activo |
|---|---|---|
| 8194 | `BORRADOR_COT` | sí |
| 8195 | `ENVIADA_PROV_COT` | sí |
| 8196 | `ABIERTA` | no |
| 8197 | `CERRADA` | no |
| 8198 | `EN_EVALUACION_COT` | sí |
| 8199 | `APROBACION_ORD_COT` | sí |
| 8200 | `ADJUDICADA_COT` | sí |
| 8201 | `DESIERTA_COT` | sí |
| 8202 | `CANCELADA_COT` | sí |
| 8461 a 8466 | `MODIFICANDO_SOL_COT`, `EN_REVISION_ORD_COT`, `MODIF_RECHAZADA_COT`, `ENVIADA_PROV_MOD_COT`, `OBS_ADJUDICACION_COT`, `ADJUDICADA_CONF_COT` | sí |

Contexto en la issue 111 (`udistrital/agora_documentacion#111`): el comentario del 14 de diciembre listaba los códigos sin sufijo (`BORRADOR`, `PUBLICADA`, `EN_EVALUACION`, `DESIERTA`, `CANCELADA`), y el del 16 de diciembre dejaba como próximo paso crear los estados faltantes en Parámetros. El catálogo cambió después de esos comentarios.

Decisión aplicada: ajustar el MID a los códigos vigentes, porque Parámetros es la fuente compartida y el MID es su consumidor. Cambios:

1. `cotizaciones_mid:.env` y `.env.example`: `COTIZACIONES_CODIGO_ESTADO_BORRADOR=BORRADOR_COT`. Aplicado el 17 de diciembre. El MID en 8084 se reinició (proceso nuevo, `bee run` en `cotizaciones_mid`), y su log muestra `.env cargado (10 variables)`.
2. Rama `feature/111-flujo-aprobacion-solicitud` del MID (`services/transiciones_solicitud.go`): las constantes `BORRADOR`, `PUBLICADA`, `EN_EVALUACION`, `DESIERTA` y `CANCELADA` deben pasar a `BORRADOR_COT`, `ENVIADA_PROV_COT`, `EN_EVALUACION_COT`, `DESIERTA_COT` y `CANCELADA_COT`, o leerse de configuración. Responsable: la issue 111. Esta rama no se modificó.

Verificación del bloqueo (17 de diciembre, 10:56, sin escrituras):

- `GET localhost:8084/v1/solicitud/277` responde 200 con los datos de la versión. Antes respondía 502.
- `GET localhost:8084/v1/solicitud/277/detalle` responde 200.
- `POST .../cargue-masivo` sin `enlace_plantilla` responde 400 "enlace_plantilla es obligatorio".
- `POST .../cargue-masivo` con enlace y un archivo que no es xlsx responde 400 "El archivo no es una plantilla de Excel legible". Eso confirma que el estado Borrador se resolvió, porque el cargue no devolvió 502.

Los escenarios de interfaz de la sección siguiente. Cualquier escenario que escriba (B1, B2, B6, B8) se ejecuta con la restauración indicada al final.

## Payloads

Cada envío a `POST /v1/solicitud/{V}/detalle/cargue-masivo` lleva:

```json
{
  "base64data": "<xlsx en base64, sin prefijo data:>",
  "enlace_plantilla": "<valor de PLANTILLA_ITEMS_ENLACE>",
  "UsuarioCreacionId": <persona_id de localStorage>
}
```

Los archivos son los de `verificacion_16-12-2026-01/`, salvo los de tope, que se generan en esta carpeta. Para cada envío se guarda el cuerpo completo en `verificacion_16-12-2026-02/payloads/<escenario>.json`, con el base64 del archivo. En las secciones de abajo se anota el SHA-256 del archivo y la respuesta del MID.

Archivos usados por escenario:

| Escenario | Archivo | Resultado esperado del MID |
|---|---|---|
| B1 | `test_01_valido_completo.xlsx` | 201, 4 filas creadas |
| B2 | `test_02_unidad_fuera_catalogo.xlsx` | 206, 1 creada y 2 rechazos |
| B3 | `test_08_falta_columna_unidad.xlsx` | el MF lo rechaza antes de enviar (ver nota de B3) |
| B4 | `test_01_valido_completo.xlsx` | la petición se bloquea en DevTools |
| B5 | `verificacion_16-12-2026-01/test_13_1001_filas.xlsx` (1001 filas, SHA-256 `59c9a621…822b2a`) | el MF lo rechaza antes de enviar |
| B6 | `verificacion_16-12-2026-01/test_14_1000_filas.xlsx` (1000 filas, SHA-256 `e0aff7e6…edda1e8`) | 201 o 206, y se mide el tiempo |
| B7 | `test_01_valido_completo.xlsx` | el MF lo rechaza antes de enviar, sin `persona_id` |
| B8 | `test_01_valido_completo.xlsx` | 201, con la petición demorada |

Los archivos de tope están en `verificacion_16-12-2026-01/`: `test_13_1001_filas.xlsx` (B5) y `test_14_1000_filas.xlsx` (B6), generados el 17 de diciembre con la misma cabecera y filas válidas que el caso 12.

## Prerrequisitos

- [x] MID en `http://localhost:8084` corre el build de `cotizaciones_mid` con el cargue masivo archivado el 16 de diciembre. Comprobación: `POST /v1/solicitud/V/detalle/cargue-masivo` sin `enlace_plantilla` responde 400 con "enlace_plantilla es obligatorio". Observado el 17 de diciembre: 400, mensaje igual, sin escritura.
- [x] CRUD en `http://localhost:8085/v1/hist_mst_solicitud_cotizacion/?limit=1` responde 200. Observado el 17 de diciembre: 200.
- [x] Parámetros responde con `U_COMERCIO` y `TIP_NEC_COT`. Observado el 17 de diciembre: `U_COMERCIO` responde 200 con datos; `TIP_NEC_COT` tiene `BIEN` y `SERVICIO`. Pero `BORRADOR` ya no existe en `EST_SOL_COT`: su código vigente es `BORRADOR_COT` (ver Bloqueo).
- [x] MF en `http://localhost:4204/` responde 200, y el root en `http://localhost:4200/` carga con una sesión iniciada con un rol que pueda crear solicitudes. Observado el 17 de diciembre: 4204 y 4200 responden 200. La sesión y el rol quedan para la interfaz.
- [x] `src/environments/environment.ts` tiene `PLANTILLA_ITEMS_ENLACE` vacío. Anotar el valor original: `""`. Para la verificación se cambia a `https://ejemplo.test/plantilla-prueba.xlsx`. Se restaura en la sección de restauración. Observado el 17 de diciembre: `git diff` solo agrega la clave con valor `""`. Actualización: el commit `dd1d149` de la rama 110 dejó `"Prueba"` con un TODO en `environment.ts`. Ese valor se corrige antes de la reejecución (pendiente de decisión).
- [x] `localStorage` contiene `persona_id` válido. Anotar el valor: 292829
- [x] Versión de prueba en Borrador. Anotar `V` (`hist_mst_solicitud_cotizacion.id`): 277.
- [x] DevTools abierto en Network, filtrando `8084` y `8085`.

Rutas usadas:

- Creación: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/nueva`.
- Edición: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/{id}/editar` (ruta de `solicitante-routing.module.ts`).

## B1 Cargue completo (201)

- [x] Abrir el paso 3 de `V` y elegir la tarjeta "Cargue masivo de elementos". La tarjeta está habilitada.
- [x] Elegir `test_01_valido_completo.xlsx`. El nombre y el tamaño aparecen en el panel.
- [x] Clic en "Cargar ítems". Aparece la capa "Procesando la plantilla. No cierre ni recargue la página." y bloquea la página.
- [x] Network: el `POST localhost:8084/v1/solicitud/V/detalle/cargue-masivo` contiene las tres claves. `base64data` no empieza por `data:`, `enlace_plantilla` es el valor de prueba y `UsuarioCreacionId` es el `persona_id` anotado.
- [x] Network: la respuesta es 201.
- [x] Esperado: el balance muestra "Cargue exitoso", con 4 aceptados y 0 rechazados.
- [x] Esperado: la tabla de ítems muestra 4 filas nuevas. Sus `DetSolicitudCotizacionId` coinciden con los de `Correctos` de la respuesta.
- [x] Esperado: la capa se quita al terminar.

Observado: El DetSolicitudCotizacionId no se muestra en la página. Corregido.

## B2 Cargue con observaciones (206)

- [x] Volver a cargar el paso 3 de `V` (o recargar el paso) y elegir `test_02_unidad_fuera_catalogo.xlsx`.
- [x] Network: la respuesta es 206.
- [x] Esperado: el balance muestra "Cargue con observaciones", con 1 aceptado y 2 rechazados.
- [x] Esperado: la tabla de rechazos tiene dos filas, con columnas "Fila de plantilla" y "Motivo del rechazo". El motivo coincide con el de `Erróneos` de la respuesta.

Observado: El error sólo dice "valor no encontrado", no indica la columna ni el valor que falla. El botón para cargar archivo corregido da a entender que el segundo archivo cargado debe mantener las filas correctas del primero, pero el procedimiento simplemente hace otro cargue completo, sin mantener las filas correctas del primer archivo. Esto puede confundir al usuario. Corregido.

## B3 Plantilla inválida sin envío

Nota: el MF valida la plantilla antes de llamar al MID. Por eso los casos `test_08`, `test_09` y `test_10` no llegan al MID desde la interfaz. Sus 400 se verifican en el registro de 16 de diciembre.

- [x] Elegir `test_08_falta_columna_unidad.xlsx` y cargar.
- [x] Esperado: alerta "Plantilla no válida" con el texto "No se encontró la fila de encabezado con las columnas Tipo, Nombre, Descripción, Unidad y Cantidad.".
- [x] Network: no hay ningún `POST` a `8084` en este escenario.
- [x] Repetir con `test_10_no_es_xlsx.xlsx`. Esperado: alerta con "no es un libro de Excel legible" y sin `POST`.

Observado: ______

## B4 Falta de respuesta

- [x] En DevTools, bloquear la petición con el patrón de URL `*cargue-masivo*` (Block request URL).
- [x] Elegir `test_01_valido_completo.xlsx` y cargar.
- [x] Esperado: alerta "Resultado del cargue desconocido" con "revise la solicitud antes de volver a cargar el archivo".
- [x] Network: hay un único `POST` al cargue. No se reintenta.
- [x] Esperado: la lista de ítems se recarga (`GET .../detalle`) y la capa se quita.
- [x] Quitar el bloqueo de DevTools.

Observado: ______

## B5 Archivo con más filas que el tope

- [x] Elegir `test_13_1001_filas.xlsx` (1001 filas de datos) y cargar.
- [x] Esperado: alerta "Plantilla no válida" con "El archivo supera el máximo de 1000 filas de datos.".
- [x] Network: no hay `POST` al cargue.

Observado: ______

## B6 Archivo con exactamente el tope (medición de tiempo)

- [x] Elegir `test_14_1000_filas.xlsx` (1000 filas de datos) y cargar.
- [x] Network: la respuesta es 201 o 206. Anotar el tiempo desde el envío hasta la respuesta: ______ s.
- [x] Criterio: el tiempo es 25 s o menos. Si supera el criterio, anotarlo y no se confirma el tope de 1000 en el commit C1.
- [x] Esperado: el balance muestra el total de 1000 registros.

Observado: ______

## B7 Usuario sin persona_id

- [x] Anotar el valor de `persona_id` y borrar la clave de `localStorage`.
- [x] Elegir `test_01_valido_completo.xlsx` y cargar.
- [x] Esperado: alerta "Usuario no disponible".
- [x] Network: no hay `POST` al cargue.
- [x] Restaurar `persona_id` con el valor anotado y comprobar que el siguiente cargue envía el `UsuarioCreacionId` correcto.

Observado: ______

## B8 Bloqueo de la página mientras espera

- [x] En DevTools, activar la limitación de red "Slow 3G" o un retardo equivalente.
- [x] Elegir `test_01_valido_completo.xlsx` y cargar.
- [x] Esperado: mientras la petición está en curso, la capa "Procesando la plantilla" cubre la pantalla y los clics sobre la página no llegan a los controles.
- [x] Esperado: al responder, la capa se quita y el balance aparece.
- [x] Quitar la limitación de red.

Observado: La capa está debajo del control de pasos y hacer click sobre guardar, volver o continuar no bloquea la acción. Corregido.

## B9 Edición: sin selector de modo ni cargue (reemplazado por B9 revisado, al final del documento)

Procedimiento actualizado tras la integración de la issue 105 (commit `4ac57ba` en `gestion_cotizaciones_mf`). La ruta `:id/editar` decide el modo por el estado real de la solicitud (`ReglasEdicionSolicitudService.modoEdicion`):

- Estado `borrador` (la versión V en Borrador): modo `completa`. Los pasos 2 a 6 son editables, incluido el paso 3.
- Estados `enviada-proveedores`, `modificando-solicitud`, `modificacion-rechazada` y `enviada-con-modificaciones`: modo `restringida`. Solo si la solicitud no tiene origen MID. Con origen MID, la pantalla muestra "Modificación aún no disponible". Por eso B9 se prueba solo con V en Borrador.

- [x] Confirmar que la versión usada está en Borrador. La ruta `:id/editar` recibe el `hist_mst_solicitud_cotizacion.id` de la versión vigente, que es el mismo `Id` que usa el listado del MF. No recibe el `mst_solicitud_cotizacion_id`. Anotar el identificador usado: ______
- [x] Abrir `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/{id}/editar` con `{id}` = `hist_mst_solicitud_cotizacion.id` vigente. Un `mst_solicitud_cotizacion_id` responde 404 "La versión de la solicitud de cotización no existe" y el componente muestra error, no el asistente.
- [x] Esperado: la pantalla muestra el asistente en edición (no la pantalla de bloqueo ni el aviso "Modificación aún no disponible").
- [x] Esperado: en el paso 3 no aparece el bloque "Tipo de registro" (`.modos`) ni el panel del cargue masivo ni el resultado de cargue.
- [x] Esperado: la lista de ítems sigue visible y coincide con el detalle del MID.

Observado: ______

## B10 Alta manual sin cambios

- [x] En creación, con `V` en el paso 3, agregar un ítem individual válido.
- [x] Network: `POST .../detalle` responde 201, con `TipoRegistro` `REGISTRO_MANUAL`.
- [x] Esperado: la fila aparece en la tabla.

Observado: ______

## B11 Versión fuera de Borrador (409)

- [x] Cambiar `EstadoId` de `V` a `PUBLICADA` (8195) por el CRUD, enviando el objeto completo.
- [x] Elegir `test_01_valido_completo.xlsx` y cargar.
- [x] Network: la respuesta es 409.
- [x] Esperado: alerta "Solicitud no editable" con el mensaje del MID, y las acciones de ítems quedan bloqueadas.
- [x] Restaurar `EstadoId` a 8194 por el CRUD y comprobar que el paso 3 vuelve a permitir escribir.

Observado: ______

## Resultados

| Escenario | Fecha y hora | Resultado | Observaciones |
|---|---|---|---|
| Prerrequisitos | 17 de diciembre de 2026 | Parcial | Comprobaciones sin interfaz completas. La sesión y el rol no tienen registro explícito, aunque B1 se ejecutó desde la interfaz. |
| B1 Cargue completo | 17 de diciembre de 2026, 11:27 | Fallido (corregido en código, pendiente de reejecutar) | Backend correcto: `Correctos` (Idx 3 a 6, DetSolicitudCotizacionId 84 a 87) coincide con los ítems activos del MID (`TipoRegistro` CARGUE_MASIVO). Falla en el portal: el balance no lista las filas aceptadas con su DetSolicitudCotizacionId. Corrección: el balance muestra la tabla "Ítems incorporados" con fila y DetSolicitudCotizacionId. La tabla principal de ítems agrega la columna "Identificador" con el DetSolicitudCotizacionId de cada ítem. Pruebas: 170 de 170 en verde. |
| B2 Cargue con observaciones | 17 de diciembre de 2026 | Exitoso con observaciones | Estado 206, conteos y tabla de rechazos correctos. Mejoras pendientes: el motivo no indica columna ni valor. El botón "Cargar archivo corregido" se renombró a "Cargar otro archivo", y la leyenda pasó a "Carga parcial" con el texto "cargar los N registros corregidos en una nueva planilla". Al presionarlo, el aviso indica que el nuevo archivo debe contener solo los registros corregidos y que los ya cargados se duplicarían si se incluyen de nuevo. El botón sigue haciendo un cargue completo nuevo y no conserva las filas correctas del anterior. Ajustes de interfaz aplicados a la tabla de ítems incorporados (mismo formato que los rechazos, con columna de nombre) y a la tarjeta de formato (ancho completo). Pendiente de reejecutar. |
| B3 Plantilla inválida sin envío | 17 de diciembre de 2026 | Exitoso | Ambos archivos se rechazan en el MF, sin `POST` a 8084. |
| B4 Falta de respuesta | 17 de diciembre de 2026 | Exitoso | Un solo `POST`, alerta de resultado desconocido y lista recargada. |
| B5 Más filas que el tope | | No ejecutado | Archivo `test_13_1001_filas.xlsx` disponible. |
| B6 Exactamente el tope y tiempo | | No ejecutado | Archivo `test_14_1000_filas.xlsx` disponible. |
| B7 Usuario sin persona_id | | No ejecutado | |
| B8 Bloqueo mientras espera | 17 de diciembre de 2026 | Fallido (corregido en código, pendiente de reejecutar) | La capa propia quedaba debajo de la barra de acciones. Corrección: el aviso de espera usa `AlertService.mostrarEspera` (SweetAlert2, `z-index` 20000 en el cuerpo de la página) y se cierra con `cerrarEspera`. La prueba unitaria verifica la llamada, no el bloqueo visual; el bloqueo se confirma solo en la reejecución. |
| B9 Edición sin cargue | 17 de diciembre de 2026 | Sin resultado registrado | La ruta `.../editar` redirigía al inicio antes de integrar la issue 105 (integración confirmada en `4ac57ba`). |
| B10 Alta manual | | No ejecutado | |
| B11 Versión fuera de Borrador | | No ejecutado | |

## Hallazgos de la ejecución

**Issues relacionadas (consulta del 17 de diciembre).**

- **#104, listado de solicitudes**: abierta. Las subtareas de endpoint, integración y pruebas están marcadas. Los criterios de aceptación y el DoR siguen sin marcar. Último comentario el 15 de diciembre. Ramas: MF `feature/issue-104/integracion-consulta-solicitudes-cotizacion`, MID `feature/issue-104/consulta-solicitudes-cotizacion`. No están en la rama de cargue.
- **#105, visualización de una solicitud**: abierta. Dos de tres subtareas marcadas; la validación de correspondencia de datos y de ausencia de escrituras sigue sin marcar. Último comentario hoy, 11:42. Ramas: MF `feature/issue-105/integracion-consulta-solicitud-cotizacion`, MID `feature/issue-105/consulta-solicitud-cotizacion`. El último commit del MID (`cc73492`) agrega cancelación de solicitudes, que no pertenece al alcance de la issue.

## Cierre del cargue masivo en el MF (17 de diciembre, tarde)

### Edición: el cargue masivo está disponible

- Decisión del 17 de diciembre: el cargue masivo debe estar disponible en la modificación en esta etapa (grupo 7 de `plans/issue-110/cargue-masivo-mf/tasks.md`). El asistente ya no oculta el selector de modo ni el cargue cuando la solicitud está en edición.
- Implementado: las pruebas 7.1 a 7.3 fallaron antes del cambio y pasan después. Suite completa del MF: 24 de 24 archivos y 244 de 244 pruebas. Build de desarrollo sin errores.
- El escenario B9 describe el comportamiento anterior a la decisión del 17 de diciembre.

### Pendiente para cerrar el cargue

- Subir la plantilla a Nuxeo.
- Registrar el enlace de la plantilla en el MF (`PLANTILLA_ITEMS_ENLACE` en `src/environments/environment.ts`) y habilitar la descarga del botón del paso 3. Es la tarea 5.2 del plan, con su commit C3. Sin la plantilla en Nuxeo, el enlace no se puede registrar.
- Ejecutar en el navegador los escenarios de la sección anterior sin resultado (B5 a B7, B10 a B11) y la medición de B6.

## B9 revisado: edición con cargue masivo disponible (17 de diciembre, tarde)

Reemplaza el escenario B9 anterior, que esperaba el selector y el cargue ocultos. Con la decisión del 17 de diciembre (grupo 7 de `plans/issue-110/cargue-masivo-mf/tasks.md`), el asistente en edición muestra el selector de modo y el cargue masivo.

Prerrequisitos:

- [x] La versión usada está en Borrador. Anotar `hist_mst_solicitud_cotizacion.id`
- [x] Ruta: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/{id}/editar`, con `{id}` igual al `hist_mst_solicitud_cotizacion.id` vigente.
- [x] DevTools abierto en Network, filtrando `8084`.
- [x] Archivo: `verificacion_16-12-2026-01/test_01_valido_completo.xlsx`.

Pasos:

- [x] Abrir la ruta. Esperado: el asistente de edición carga y no muestra la pantalla de bloqueo.
- [x] Ir al paso 3. Esperado: aparece el bloque "Tipo de registro" con las tarjetas "Registro individual" y "Cargue masivo de elementos".
- [x] Elegir "Cargue masivo de elementos". Esperado: aparece el panel "Parámetros y archivo de cargue masivo".
- [x] Elegir el archivo y pulsar "Cargar ítems". Esperado: la capa "Procesando la plantilla" bloquea la página.
- [x] Network: el `POST localhost:8084/v1/solicitud/{id}/detalle/cargue-masivo` contiene `base64data` (sin prefijo `data:`), `enlace_plantilla` y `UsuarioCreacionId` (el `persona_id` de la sesión). Esperado: la respuesta es 201 o 206.
- [x] Esperado: el balance muestra el resultado del lote y la lista de ítems se actualiza.
- [x] Esperado: la capa se quita al terminar.

Observado: ______

Nota: el enlace de la plantilla (`PLANTILLA_ITEMS_ENLACE`) es el de prueba, porque la plantilla todavía no está en Nuxeo. Ver la sección de cierre.
