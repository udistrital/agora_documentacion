# Verificación en vivo de la integración de ítems en el MF, 11 de diciembre de 2026

Registro de la verificación en vivo del grupo 9 de `plans/issue-93/integracion-mf-items-solicitud/tasks.md`. La prueba se hizo contra la API del MID de cotizaciones, con las mismas peticiones que envía el cliente `SolicitudItemsMidService` del MF (`gestion_cotizaciones_mf:src/app/modules/cotizaciones/services/solicitud-items-mid.service.ts`). La interfaz del MF no se recorrió en navegador, así que los casos de pantalla quedan sin verificar en vivo (ver "Pendiente").

## Entorno (9.1)

| Servicio | Puerto | Estado | Prueba | Resultado |
|---|---|---|---|---|
| `cotizaciones_mid` | 8084 | Abierto | `GET /v1/solicitud/275/detalle` tras la restauración | 404. El proceso sirve el contrato actual: `GET /v1/solicitud/{id}` incluye `MaxDetSolicitudCotizacionId` |
| `cotizaciones_crud` | 8085 | Abierto | `GET /v1/hist_mst_solicitud_cotizacion/275` | 200 |
| Base `cotizaciones_db` | 5432 | Abierto | `SELECT count(*)` en las cinco tablas de la solicitud | Línea base: 0 filas en cada tabla |
| `gestion_cotizaciones_mf` | 4204 | Abierto | No se usó en esta prueba | No aplica |
| `agora_root_mf` | 4200 | Abierto | `GET /` | 200 |
| Parámetros (host de pruebas del MID) | 8510 | Respondió | `GET /v1/parametro/8194` y catálogo `U_COMERCIO` | 200. Unidad `UND` (8216) activa. Tipo `BIEN` (8213) activo |

Parámetros no es un servicio local. Lo usa el MID desde `pruebasapi.intranetoas.udistrital.edu.co:8510`, según `cotizaciones_mid:.env`.

## Resultados (9.2 a 9.5, parte de API)

La solicitud de prueba fue la 1046 (maestro), versión 275 (`hist_mst_id`).

| Caso | Petición del MF | Esperado | Obtenido |
|---|---|---|---|
| Alta de solicitud (paso 1) | `POST /v1/solicitud` | 201, `BORRADOR` | 201, `BORRADOR` |
| Máximo antes del primer ítem | `GET /v1/solicitud/275` | `MaxDetSolicitudCotizacionId` 0 | 0 |
| Alta de bien | `POST /v1/solicitud/275/detalle` con `DetSolicitudCotizacionId` 1, `TipoBienServicioId` 8213 | 201 | 201, `TipoRegistro` `REGISTRO_MANUAL` |
| Alta de servicio | `POST` con `DetSolicitudCotizacionId` 2, `TipoBienServicioId` 8214 | 201 | 201 |
| Máximo tras dos altas | `GET /v1/solicitud/275` | 2 | 2 |
| Lectura de la pestaña | `GET /v1/solicitud/275/detalle` | 2 ítems activos | 2 ítems |
| Edición sin `DetSolicitudCotizacionId` | `PUT /v1/solicitud/275/detalle/98` | 200, nombre y cantidad actualizados | 200, `Monitor 27 IPS editado`, cantidad 15 |
| Baja | `DELETE /v1/solicitud/275/detalle/99` | 200 | 200 |
| Lectura tras la baja | `GET /v1/solicitud/275/detalle` | 1 ítem | 1 ítem (98) |
| Máximo tras la baja | `GET /v1/solicitud/275` | 2 (el ítem eliminado cuenta) | 2 |
| Alta con nombre en blanco | `POST` con `Nombre` "  " | 400 sin escribir | 400 |
| Alta con cantidad 0 | `POST` con `Cantidad` 0 | 400 sin escribir | 400 |
| Versión inexistente (caso "sin versión" del lado del MID) | `POST /v1/solicitud/999999999/detalle` | 404 sin escribir | 404 |
| Edición de ítem eliminado | `PUT /v1/solicitud/275/detalle/99` | 404 | 404 |
| Baja de ítem ya eliminado | `DELETE /v1/solicitud/275/detalle/99` | 404 | 404 |
| Versión no Borrador (409) | Estado de la versión cambiado a `PUBLICADA` (8195) por el CRUD, luego `POST /v1/solicitud/275/detalle` | 409 sin escribir | 409, "La solicitud de cotización no está en estado Borrador" |
| Lectura con versión no Borrador | `GET /v1/solicitud/275/detalle` | 200 | 200 |
| Restauración de estado | PUT del CRUD con `EstadoId` 8194 | `BORRADOR` | `BORRADOR` en el CRUD y en el MID |
| Dependencia caída (502) | Instancia temporal del MID con `PARAMETROS_SERVICE` apuntando a un puerto cerrado. `POST /v1/solicitud/275/detalle` | 502 sin escribir | 502, "No fue posible consultar la clasificación de la solicitud en Parámetros". Conteo de ítems antes y después: 3 |

Al terminar se detuvo la instancia temporal del MID en 8094. Su única función fue la prueba del 502. Parámetros del host de pruebas no se tocó.

## Hallazgos

- El CRUD `PUT /v1/hist_mst_solicitud_cotizacion/{id}` exige el objeto completo, incluido `RegistroActual`. Un cuerpo parcial responde 400.
- En la preparación del caso 409 hubo un error de procedimiento. El primer intento de cambiar el estado falló, y un `POST` de prueba (ítem 100, `DetSolicitudCotizacionId` 3) se guardó con la versión todavía en `BORRADOR`. No es un defecto del MID: el MID aceptó la escritura porque la versión sí estaba en Borrador. El registro se borró en la restauración.

## Pendiente (no verificable con los medios disponibles)

- 9.2 en la interfaz: flujo completo en el MF, revisión de la pestaña "Ítems" y su conteo. Requiere navegador.
- 9.3 ventana de error sin borrador en el paso 3. El MF no llama al MID en ese caso, y la ventana es de la interfaz. Desde el MID solo se confirmó que una versión inexistente responde 404.
- 9.4 bloqueo del paso 3 con 409. Solo se verificó la respuesta del MID; el bloqueo de la interfaz requiere navegador.
- 9.5 mensaje de 502 en la interfaz. Solo se verificó la respuesta del MID.

Las pruebas unitarias del MF cubren los casos de interfaz (`pestana-items.component.spec.ts`, `paso-items.component.spec.ts`, `items-mid-mensajes.spec.ts`).

## Verificación en la interfaz (esqueleto, pendiente de ejecutar)

Marcar cada casilla cuando el escenario pase y anotar el resultado obtenido. Si un paso no se puede ejecutar, anotar el motivo en lugar de marcarlo.

### Prerrequisitos

- [x] MID responde en `http://localhost:8084/v1/solicitud/999999/detalle` con 404.
- [x] CRUD responde en `http://localhost:8085/v1/hist_mst_solicitud_cotizacion/?limit=1` con 200.
- [x] MF responde en `http://localhost:4204/` con 200.
- [x] Sesión iniciada en `http://localhost:4200` con un usuario de rol `JEFE_DEPENDENCIA` u `ORDENADOR_DEL_GASTO`.
- [x] El menú del root incluye la URL `/gestion-cotizaciones/cotizaciones/solicitudes`.
- [x] DevTools abierto en Network, filtrando `8084` y `8085`.
- [ ] Regla de la prueba: no recargar la página entre crear el borrador y abrir su detalle.

Rutas usadas:

- Listado: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes`
- Nueva solicitud: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/nueva`
- Detalle: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/{id}`, y pestaña "Ítems" en `/items`. El `{id}` es `SOL-{vigencia}-{1000 + Id}`, donde `Id` es el que devuelve el POST del paso 1.

### 9.2 Flujo completo

- [x] Paso 1: al pulsar Continuar, `POST localhost:8084/v1/solicitud` responde 201. Anotar `Data.Id` como `V`: ______
- [x] Paso 2: al pulsar Continuar, `PUT localhost:8084/v1/solicitud/V` responde 200.
- [x] Paso 3, bien: `GET /v1/solicitud/V` y luego `POST /v1/solicitud/V/detalle` con `DetSolicitudCotizacionId` 1. La tabla muestra la fila con el `Id` del MID.
- [x] Paso 3, servicio: `POST` con `DetSolicitudCotizacionId` 2 y `TipoBienServicioId` 8214.
- [x] Edición del bien: `PUT /v1/solicitud/V/detalle/{Id}` responde 200. El cuerpo no contiene `DetSolicitudCotizacionId`.
- [x] Baja del servicio: `DELETE /v1/solicitud/V/detalle/{Id}` responde 200 y la fila sale de la tabla.
- [x] Pestaña "Ítems" de `SOL-{vigencia}-{1000+V}`: `GET /v1/solicitud/V/detalle` devuelve 1 ítem, y la unidad se muestra con texto.

### 9.3 Sin borrador guardado

- [x] En `/nueva`, sin completar los pasos 1 y 2, se abre el paso 3 desde el encabezado.
- [x] Al agregar un ítem válido aparece el aviso "Guarde el borrador primero".
- [x] No hay peticiones de ítems a `8084` durante la acción.

### 9.4 Bloqueo 409

- [x] Con la versión `V` abierta en el paso 3, su estado cambia a `PUBLICADA` (8195) por el CRUD. Se envía el objeto completo, incluido `RegistroActual`.
- [x] Al pulsar "Agregar ítem", `POST` responde 409 y aparece el banner con el mensaje del MID.
- [x] Los botones de agregar, editar y eliminar quedan deshabilitados.
- [x] Restauración: `EstadoId` vuelve a 8194 por el CRUD, y al recargar la página el bloqueo desaparece.

### 9.5 Dependencia caída

Hay dos escenarios. Son independientes.

**9.5-A. Catálogo U_COMERCIO no disponible (el navegador llama a Parámetros).** El catálogo lo pide el propio paso 3 al abrirse, por la ruta `autenticacion.portaloas.udistrital.edu.co/apioas/parametros/v1/`. Hay que bloquear esa ruta antes de abrir el paso, porque la petición ya no se repite si el paso ya cargó.

- [x] En DevTools > Network > Request blocking, agrega `*autenticacion.portaloas.udistrital.edu.co/apioas/parametros/*`.
- [x] Recarga la página y abre el paso 3 de un borrador (`/nueva`, paso 3 desde el encabezado).
- [x] Esperado: aparece el aviso "Catálogo no disponible".
- [x] Quita el bloqueo al terminar.

**9.5-B. 502 del MID por Parámetros caído.** No requiere bloqueos. El servicio de pruebas de Parámetros (`pruebasapi.intranetoas.udistrital.edu.co:8510`), del que depende el MID, no respondió el 11 de diciembre a las 16:00. Basta con intentar un alta de ítem con el servicio en esa condición.

- [x] Con una versión con borrador en el paso 3, agrega un ítem válido.
- [x] Esperado en Network: `GET /v1/solicitud/V` responde 502 con el mensaje "No fue posible consultar el estado de la solicitud en Parámetros". No hay `POST` de ítem.
- [x] Esperado en la interfaz: aviso "Operación no confirmada" y recarga de la lista (`GET /v1/solicitud/V/detalle`).
- [x] Si Parámetros ya responde, este escenario no se puede reproducir y se anota como no reproducido, sin marcarlo.

**9.5-C. Resultado desconocido (error de red).** Opcional. Bloquea `localhost:8084/v1/solicitud/*/detalle` y agrega un ítem. Esperado: aviso "Resultado desconocido" y recarga de la lista. Quita el bloqueo al terminar.

Resultado observado (16:25): con el bloqueo activo, el aviso que aparece es "Lista no disponible: No fue posible cargar los ítems de la solicitud." El aviso "Resultado desconocido" no se ve. El alta envía el `POST` bloqueado, el MF muestra "Resultado desconocido" y, de inmediato, la recarga bloqueada muestra "Lista no disponible". El segundo aviso reemplaza al primero.

Corrección aplicada en `gestion_cotizaciones_mf` (paso 3): si la recarga falla después de un error de escritura, se muestra un solo aviso con el resultado de la operación y la nota "Tampoco fue posible recargar la lista". Prueba: `si la recarga también falla, muestra un solo aviso con el resultado desconocido`. Suite: 117 de 117.

Repetido el 11 de diciembre a las 16:30 con la corrección cargada. La tabla de resultados registra 9.5 como exitoso.

Pendiente de diseño: los botones deshabilitados del paso 3 no tienen estilo visible. La regla de `.boton-recto` solo cambia el aspecto con `:not(:disabled)`. Anotado en el README como pendiente.

### Resultados

| Escenario | Fecha y hora | Resultado | Observaciones |
|---|---|---|---|
| 9.2 Flujo completo | 11 de diciembre de 2026 a las 15:30 | Exitoso | |
| 9.3 Sin borrador | 11 de diciembre de 2026 a las 15:45 | Exitoso | |
| 9.4 Bloqueo 409 | 11 de diciembre de 2026 a las 15:50 | Exitoso | No hay indicador visual de que los botones han sido desactivados, aunque funcionalmente lo están. |
| 9.5 Dependencia caída | 11 de diciembre de 2026 a las 16:30 | Exitoso | |

### Datos de la verificación en la interfaz

Anotar los ids creados (maestro, versión, historial, ítems y relaciones) y restaurarlos con el mismo procedimiento de esta sección 9.7: borrar en una transacción, en orden de dependencia, y comprobar que las cinco tablas vuelven a 0 filas.

- Maestro: 1047
- Versión `V`: 276
- Ítems: 
  - Bien: 101, 1
  - Servicio: 102, 2 (inactivo)
  - Otro bien: 103, 3 (con 102 inactivo)
- Relaciones:
  - Bien: 64, 101
  - Servicio: 65, 102 (inactivo)
  - Otro bien: 66, 103 (con 102 inactivo)

## Datos y restauración (9.7)

Registros creados por la prueba:

- Maestro de solicitud 1046.
- Versión 275, con su historial de estado 48.
- Ítems 98, 99 y 100.
- Relaciones de versión con ítem 61, 62 y 63.

Restauración: se borraron en una transacción, en orden de dependencia (relaciones, ítems, historial, versión y maestro). Después, las cinco tablas de la solicitud volvieron a 0 filas, igual que la línea base. Otras tablas del esquema `cotizaciones` no tenían filas de la prueba. `GET /v1/solicitud/275` responde 404.
