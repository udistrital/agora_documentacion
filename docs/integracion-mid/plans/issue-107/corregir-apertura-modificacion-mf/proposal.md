# Propuesta: corregir la apertura de la modificación en el front

## Motivo

Dos defectos del flujo de modificación en `gestion_cotizaciones_mf`, ambos en
`gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.ts`:

1. Al solicitar una nueva modificación, la URL permanece en el id de la versión
   vigente y no cambia al de la versión de modificación. Observado el 22-12-2026
   en
   `agora_documentacion:docs/integracion-mid/commentarios/verificacion/verificacion_22-12-2026.md`
   (tarea 2.3 de `crear-modificacion-solicitud`).
2. Al elegir «Continuar modificación» en una versión que ya es la modificación
   abierta, el front vuelve a llamar `POST /v1/solicitud/modificar/{idMst}` y el
   MID responde `409` con el mensaje de que ya existe una modificación activa.

La causa de ambos está en `evaluar`: la navegación de apertura incluye el
prefijo del `APP_BASE_HREF`, que no pertenece al árbol de rutas, y la condición
del `POST` no distingue una versión que ya es la modificación. Desde
`cotizaciones_mid:services/modificacion_solicitud.go`, la versión de modificación
se crea en estado `MODIFICANDO_SOL_COT`, que el MF mapea a `modificando-solicitud`;
por eso toda versión de modificación existente vuelve a disparar la apertura.

## Decisión

- La navegación de apertura usa los comandos de ruta sin el prefijo del base
  href y con el `Data.Id` de la respuesta; se comprueba el resultado y, si
  falla, se muestra un aviso sin bloquear el editor, porque la modificación ya
  quedó creada.
- El componente rastrea el id de versión que se está editando y lo usa al
  guardar y al volver al detalle, en lugar del id tomado de la ruta al iniciar.
- `evaluar` no llama `POST /v1/solicitud/modificar/{idMst}` cuando la versión
  cargada ya es la modificación abierta (estado `modificando-solicitud`): en ese
  caso abre el editor con esa versión. Los estados de origen
  (`enviada-proveedores`, `enviada-con-modificaciones` y `modificacion-rechazada`)
  conservan el `POST`.
- `modificacion-rechazada` sigue comportándose como hoy: cómo debe corregirse
  una modificación rechazada se define cuando el MID implemente el flujo de
  rechazo.

## Alcance

- `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.ts`
  y su especificación (nueva).
- Registro en el plan `crear-modificacion-solicitud` de que la tarea 2.3 queda
  resuelta por este cambio, y corrección de su referencia rota a
  `verificacion_22-12-2026.md`.

## Fuera de alcance

- Cambios en `cotizaciones_mid` y `cotizaciones_crud`.
- El flujo de aprobación y rechazo de la modificación.
- El listado del MF: el MID ya devuelve la versión de modificación prioritaria,
  por lo que la fila «Continuar modificación» no requiere cambios en el listado.
- Las demás vistas que aún usan datos en memoria.
