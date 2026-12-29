# Diseño: corregir la apertura de la modificación en el front

## Contexto

- `editar-solicitud.component.ts` decide en `evaluar` si abre el editor. Con la
  ruta `:id/solicitar-modificacion` el modo es `restringida`; si la solicitud
  viene del MID y no está en Borrador, el componente llama
  `POST /v1/solicitud/modificar/{idMst}` y, con la respuesta, intenta navegar a
  la versión nueva.
- La navegación usa `["/gestion-cotizaciones", "cotizaciones", ...]`.
  `/gestion-cotizaciones` es el `APP_BASE_HREF` declarado en
  `gestion_cotizaciones_mf:src/app/app-routing.module.ts`, no un segmento de las
  rutas: el árbol arranca en `cotizaciones`, la navegación no encuentra
  coincidencia, su promesa se rechaza y `void` la descarta. La URL queda en el
  id anterior.
- `solicitudId` es `readonly` y se toma del `snapshot` al construir el
  componente. Después de abrir la modificación sigue apuntando a la versión
  anterior, y es el valor que usan `alGuardar` y `volverAlDetalle`.
- `iniciarEdicionRestringida` en
  `gestion_cotizaciones_mf:src/app/modules/cotizaciones/services/solicitudes.service.ts`
  ya no llama al MID cuando la fila está en `modificando-solicitud`; `evaluar`
  no aplica esa misma regla en su rama de origen MID.
- El MID crea la versión de modificación en `MODIFICANDO_SOL_COT`
  (`cotizaciones_mid:services/modificacion_solicitud.go`) y responde `409`
  cuando el maestro ya tiene una versión abierta en `MODIFICANDO_SOL_COT` o en
  `EN_REVISION_ORD_COT`. El MF mapea ese código a `modificando-solicitud` en
  `gestion_cotizaciones_mf:src/app/modules/cotizaciones/models/solicitud-cotizacion-listado.mapper.ts`.
- `ReglasEdicionSolicitudService.modoEdicion` devuelve `restringida` para
  `modificando-solicitud`, así que las dos rutas de edición llegan al mismo
  bloque de `evaluar`.
- El listado del MID ya selecciona la versión de modificación de forma
  prioritaria (`cotizaciones_mid:services/solicitud_listado.go` con
  `solicitudes-cotizacion/listado-versiones`), por lo que la fila puede mostrar
  «Continuar modificación» sin cambios en el MF.

## Decisiones

### D1. Navegación de apertura

Después de un `POST` exitoso, navegar con
`["cotizaciones", "solicitudes", String(respuesta.Id), "solicitar-modificacion"]`
y `{ replaceUrl: true }`, sin el prefijo del base href. El resultado se
comprueba: se carga la versión nueva en ambos desenlaces; si la navegación se
rechaza, se muestra un aviso con `AlertService` y el editor se abre de todos
modos, porque la modificación ya quedó creada y bloquearla dejaría al usuario
sin forma de continuar.

Alternativa descartada: navegar sin comprobar el resultado. Es el comportamiento
actual y deja la URL desalineada en silencio.

### D2. Id de versión de la edición

Reemplazar el `solicitudId` de solo lectura por el id de versión vigente de la
edición, que se actualiza con el `Data.Id` de la respuesta al abrir la
modificación y se conserva desde entonces. `alGuardar` y `volverAlDetalle` usan
ese valor para navegar al detalle de la versión que se editó. El id de la ruta
sigue siendo el punto de partida de `cargar`.

### D3. Condición del `POST`

`evaluar` omite el `POST` cuando la versión cargada está en
`modificando-solicitud` y continúa hacia el `abrirEdicion` con la versión
cargada. Los estados de origen (`enviada-proveedores`,
`enviada-con-modificaciones` y `modificacion-rechazada`) siguen llamando al MID
como hoy.

Alternativa descartada: condicionar por `registroActual === false`. Excluiría la
versión rechazada si no es vigente, y ese flujo todavía no está definido; además
la regla deseada es «no volver a abrir una modificación que ya está abierta», y
para eso basta el estado.

### D4. Errores del MID

Sin cambios respecto del plan `crear-modificacion-solicitud`: el `409` y el
`502` del `POST` se tratan igual que hoy. Con D3, un `409` solo puede llegar
cuando se pide abrir una modificación sobre un maestro que ya tiene otra
abierta, por ejemplo entrando por la URL de la versión vigente mientras existe
la modificación.

## Riesgos

- **Navegación rechazada.** Quedaría una URL incorrecta con el editor abierto.
  → D1 muestra el aviso; el reintento desde el listado abre la versión que ya
  aparece como prioritaria.
- **Reutilización del componente al cambiar el parámetro.** Angular reutiliza
  `EditarSolicitudComponent` al cambiar solo `:id`, y `ngOnInit` no se repite.
  → D2 actualiza el id en la apertura; la carga de la versión nueva se dispara
  de forma explícita, no depende del ciclo de vida.
- **Entrada directa por URL a una versión en `EN_REVISION_ORD_COT`.** La matriz
  de acciones no ofrece `modificar` en ese estado; con D3 seguiría llegando al
  `POST` y recibiría `409`. Es un caso sin entrada por interfaz y queda fuera de
  este cambio.
- **MID desplegado con el estado anterior.** Si la versión de modificación se
  creara en Borrador, la versión nueva no entraría al bloque del `POST` (estado
  `borrador`) y D3 no cambia ese camino.

## Verificación

- Pruebas del componente: la navegación usa los comandos sin el prefijo y el id
  nuevo, junto con el `GET` de ese id; guardar y volver usan el id nuevo; con
  navegación rechazada se muestra el aviso y el editor abre la versión nueva.
- Pruebas del componente: una versión en `modificando-solicitud` no llama
  `mid.modificar` y abre el editor con esa versión; los estados de origen siguen
  llamando al MID.
- Verificación en vivo contra el MID, siguiendo el registro de
  `agora_documentacion:docs/integracion-mid/commentarios/verificacion/`: abrir
  una modificación desde una versión enviada y comprobar la URL y la versión
  cargada; elegir «Continuar modificación» y comprobar que no hay un segundo
  `POST`.
