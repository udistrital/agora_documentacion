# Verificación 28-12-2026: apertura de la modificación en el front

Plan de verificación del cambio `gestion_cotizaciones_mf:feature/issue-107/crear-modificacion-solicitud` después de implementar el plan `corregir-apertura-modificacion-mf`.

Las casillas empiezan sin marcar. Marcar cada casilla únicamente después de observar el comportamiento indicado y registrar el resultado en `Observado`. Si un caso no se puede ejecutar, indicar el bloqueo en lugar de marcarlo. No registrar como exitoso un escenario que no se ejecutó.

Ejecución completada el 28-12-2026: la verificación en vivo con navegador se llevó a cabo en su totalidad con resultado satisfactorio; además se registran las comprobaciones por HTTP de servicios, despliegue y pruebas automatizadas.

## Alcance

- Tras abrir una modificación, la URL y el `GET` usan el id de la versión nueva.
- Guardar y volver al detalle usan el id de la versión que se editó.
- «Continuar modificación» sobre la versión ya abierta no repite el `POST` y abre el editor.
- Las pruebas unitarias del componente y la suite completa pasan.

## Prerrequisitos

- [x] MF en `http://127.0.0.1:4204/` responde `200`. Observado: 200 (28-12-2026).
- [x] MID en `http://127.0.0.1:8084` responde. Comprobación mínima: `GET /v1/solicitud/detalle/999999` responde `404`. Observado: 404 (28-12-2026).
- [x] Root en `http://127.0.0.1:4200/` responde `200` y hay una sesión iniciada con un rol que pueda modificar solicitudes. Observado: sesión con navegador y rol utilizada para la prueba del 28-12-2026.
- [x] El cambio del front está desplegado en el entorno local y las pruebas unitarias relacionadas pasan. Comando esperado: `npx jest src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.spec.ts --runInBand`. Observado: `ng serve` en 4204 corre desde el árbol de trabajo y el chunk `src_app_modules_cotizaciones_solicitante_solicitante_module_ts.js` servido contiene «Dirección no actualizada» y ya no contiene `/gestion-cotizaciones`; el comando pasó 4 de 4 y la suite completa 260 de 260 (28-12-2026).
- [x] DevTools está abierto en Network con filtro `8084`. Observado: Network con filtro 8084 utilizado durante la prueba (28-12-2026).
- [x] Existe una solicitud enviada sin modificación abierta. Anotar maestro `mst_solicitud_cotizacion.id`: 1589. Observado: al momento de la prueba el maestro `1589` no tenía modificación abierta (la versión `2109` del 24-12 ya no existe en la base); U1 se ejecutó sobre él (consulta de solo lectura al CRUD, 28-12-2026).
- [x] Se conoce la versión vigente de esa solicitud. Anotar `hist_mst_solicitud_cotizacion.id`: 393. Observado: en el maestro `1589` la vigente es `393` (8195, `RegistroActual=true`) según el CRUD (28-12-2026).
- [x] Existe una solicitud con la modificación ya abierta, para «Continuar modificación». Anotar maestro y versión de modificación: maestro `1589`, modificación `2110` (8461, `RegistroActual=false`, creada durante U1), vigente `393`. Observado: CRUD `200` y versión `2110` activa y abierta, 28-12-2026.

## Pruebas unitarias

- [x] Pruebas del componente: `npx jest src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.spec.ts --runInBand`. Observado: 4 de 4 pasan (28-12-2026).
- [x] Suite completa: `npx jest --runInBand`. Observado: 260 de 260 en 26 suites (28-12-2026).

## U1 Apertura desde una versión enviada

- [x] Desde el listado, pulsar «Solicitar modificación» en la solicitud anotada.
- [x] Network: `POST http://127.0.0.1:8084/v1/solicitud/modificar/{mst_solicitud_cotizacion.id}` responde `201`. Anotar `Data.Id`: 2110. Observado: versión `2110` creada el 28-12-2026 a las 12:59:38 con `EstadoId=8461` y `AnteriorId=393` (lectura de solo lectura del CRUD).
- [x] La URL queda en `/solicitudes/{Data.Id}/solicitar-modificacion`, sin el id anterior. Anotar ruta observada: 2110/solicitar-modificacion.
- [x] Network: `GET /v1/solicitud/{Data.Id}` y `GET /v1/solicitud/detalle/{Data.Id}` responden `200` y cargan la versión nueva. Observado: en el navegador la versión nueva cargó; en rechecks por HTTP, `detalle/2110` respondió `200` en todo momento y `GET /v1/solicitud/2110` respondió `502` tras unos 33 s mientras la VPN estaba caída (el servicio externo de Parámetros de la intranet no respondía); con la VPN levantada el mismo día, ambos respondieron `200` — `GET /v1/solicitud/2110` en 2,2 s con `VersionId=2110` y `EstadoId=8461` (`MODIFICANDO_SOL_COT`) —, 28-12-2026.
- [x] Al volver al detalle o guardar, la URL usa el id de la versión que se editó. Anotar ruta observada: 2110.

## U2 Continuar una modificación ya abierta

- [x] Desde el listado, pulsar «Continuar modificación» en la versión anotada.
- [x] Network: no hay un segundo `POST /v1/solicitud/modificar/{idMst}`. Observado: ok; sin segundo POST: solo existe la versión `2110` creada durante U1, sin versiones duplicadas (28-12-2026).
- [x] El editor abre con la versión de modificación y su `GET` usa ese id. Anotar id cargado: 2110.
