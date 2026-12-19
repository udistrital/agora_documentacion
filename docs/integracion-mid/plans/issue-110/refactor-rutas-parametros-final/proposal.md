# Propuesta: rutas con parámetros al final (front)

## Motivo

En la review de `cotizaciones_mid` PR #10 (`udistrital/cotizaciones_mid#10`, review del 17 de diciembre de 2026) se pidió que los parámetros de ruta vayan al final del endpoint. El equipo confirmó que la convención aplica a todas las rutas y que el cambio se hace bajo la issue 110. Incluye también las rutas publicadas en la issue 93.

## Decisión

Se usa la opción A: segmentos fijos primero y parámetros consecutivos al final.

- Las rutas de un parámetro se escriben `/solicitud/detalle/:id`.
- Las rutas de dos parámetros se escriben `/solicitud/detalle/:id/:detalleId`.
- No se mantienen rutas anteriores como alias. Un alias dejaría en Swagger las rutas que la convención quiere eliminar.
- El MID y el front se actualizan en el mismo despliegue.

## Rutas afectadas

| Método | Ruta actual (MID) | Ruta propuesta | Origen |
|---|---|---|---|
| GET | `/v1/solicitud/:id/detalle` | `/v1/solicitud/detalle/:id` | Issue 93 |
| POST | `/v1/solicitud/:id/detalle` | `/v1/solicitud/detalle/:id` | Issue 93 |
| PUT | `/v1/solicitud/:id/detalle/:detalleId` | `/v1/solicitud/detalle/:id/:detalleId` | Issue 93 |
| DELETE | `/v1/solicitud/:id/detalle/:detalleId` | `/v1/solicitud/detalle/:id/:detalleId` | Issue 93 |
| POST | `/v1/solicitud/:id/detalle/cargue-masivo` | `/v1/solicitud/detalle/cargue-masivo/:id` | Issue 110 |
| POST | `/v1/solicitud/:id/cancelar` | `/v1/solicitud/cancelar/:id` | Issue 92 |

Las rutas `/v1/solicitud/:id` (GET y PUT), `/v1/solicitud` (POST), `/v1/documento/solicitud/:idSolicitud` y `/v1/documento/solicitud/:idSolicitud/:idDocumento` ya cumplen la convención, porque sus parámetros están al final. No cambian.

## Alcance en el front

- Cambio de rutas en los servicios HTTP de `gestion_cotizaciones_mf` y de sus pruebas.
- La copia de los mismos servicios en `gestion_proveedores_cotizaciones_mf`, si sigue vigente.
- Actualización de `cotizaciones/plan-endpoints-mid.md` y `README.md` de `docs/integracion-mid`. Los planes ya cerrados de las issues 93 y 110 no se modifican.

Fuera de alcance: cambios en el MID (`cotizaciones_mid`), que tendrán su propio cambio de OpenSpec, y cambios en el API Store de WSO2.
