# Diseño: rutas con parámetros al final (front)

## Contexto

El MID cambia sus rutas de detalle, cancelación y cargue masivo. El front llama a esas rutas desde servicios HTTP. Este diseño describe qué servicios cambian y cómo se coordinan con el MID.

## Servicios del front afectados

Las rutas se localizan en los servicios de `gestion_cotizaciones_mf` (`src/app/modules/cotizaciones/services/`):

- `solicitud-items-mid.service.ts`: listar, registrar, editar y eliminar ítems de la solicitud (rutas de detalle de la issue 93).
- `solicitud-cotizacion-mid.service.ts`: cancelación de la solicitud.
- Llamada de cargue masivo, planeada en `plans/issue-110/cargue-masivo-mf/`.

`gestion_proveedores_cotizaciones_mf` tiene copias de estos servicios. Quedan fuera de este cambio.

## Mapeo de llamadas

Cada llamada cambia solo su plantilla de ruta. Los valores de los parámetros no cambian:

- `GET /v1/solicitud/{id}/detalle` pasa a `GET /v1/solicitud/detalle/{id}`.
- `PUT /v1/solicitud/{id}/detalle/{detalleId}` pasa a `PUT /v1/solicitud/detalle/{id}/{detalleId}`.
- `POST /v1/solicitud/{id}/cancelar` pasa a `POST /v1/solicitud/cancelar/{id}`.
- `POST /v1/solicitud/{id}/detalle/cargue-masivo` pasa a `POST /v1/solicitud/detalle/cargue-masivo/{id}`.

## Coordinación

El MID y el front se despliegan juntos. Mientras no estén desplegados los dos, el front fallaría en las llamadas que cambian. Como no hay alias, no existe un estado intermedio que funcione con ambas versiones.

## Pruebas

- Por cada servicio afectado, las pruebas unitarias verifican que la URL construida coincide con la ruta propuesta y que los parámetros van en el orden correcto.
- Las pruebas de cada servicio se escriben antes de cambiar el código del servicio, y deben fallar sobre el código anterior.
- Se verifica en vivo, contra el MID con las rutas nuevas, que cada llamada responde lo mismo que respondía con la ruta anterior.

## Riesgos

- Un cambio de orden de parámetros puede pasar desapercibido si la prueba solo verifica el código de respuesta. Las pruebas comparan la URL completa.
- Si el API Store o algún cliente externo llama a estas rutas, no lo cubre este cambio. Hay que confirmarlo antes del despliegue.

## Dudas abiertas

- **Lista final de rutas.** Falta confirmar con el equipo del MID la lista de rutas de la tabla de `proposal.md`.
- **Clientes externos.** Falta confirmar que el API Store o cualquier cliente externo no llama a las rutas anteriores.
- **Fecha del despliegue conjunto.** Falta acordar con el equipo del MID la fecha en que se despliegan el MID y el front con las rutas nuevas.
