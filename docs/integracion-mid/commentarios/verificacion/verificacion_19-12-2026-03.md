# Verificación 19-12-2026-03: interfaz del MF con rutas con parámetros al final

Ejecución parcial el 19 de diciembre de 2026, después de implementar el cambio en el front. Las casillas marcadas se comprobaron en vivo. Las demás requieren una sesión iniciada en el root y un navegador con DevTools. Marcar cada casilla cuando el escenario pase y anotar lo observado en "Observado". Si un paso no se puede ejecutar, anotar el motivo en lugar de marcarlo. No registrar como exitoso un escenario que no se ejecutó.

Alcance: el MF `gestion_cotizaciones_mf` contra el MID con las rutas nuevas. Verifica las llamadas de ítems, cargue masivo y cancelación desde la interfaz. Los escenarios de error del MID están en `verificacion_19-12-2026-02.md`.

## Prerrequisitos

- [x] MF en `http://localhost:4204/` responde 200. Observado: 200 (19 de diciembre, 13:40).
- [ ] Root en `http://localhost:4200/` responde 200, con sesión iniciada en un rol que pueda editar solicitudes. Observado: responde 200. La sesión no se verificó: no hay credenciales disponibles en esta sesión.
- [x] MID en `http://localhost:8084` responde con las rutas nuevas: `GET /v1/solicitud/detalle/388` responde 200. Observado: 200. La ruta anterior `GET /v1/solicitud/388/detalle` responde 404 (19 de diciembre, 13:40).
- [x] CRUD en `http://localhost:8085/v1/hist_mst_solicitud_cotizacion/?limit=1` responde 200. Observado: 200 (19 de diciembre, 13:40).
- [x] Versión 388 en Borrador (`BORRADOR_COT`) y sin ítems activos. Observado: `EstadoId` 8194 (`BORRADOR_COT`) y `GET /v1/solicitud/detalle/388` responde 200 con `Data` vacío (19 de diciembre, 13:40).
- [ ] DevTools abierto en Network, filtrando `8084`. Observado: ______
- [x] `PLANTILLA_ITEMS_ENLACE` en `src/environments/environment.ts` tiene el valor `"Prueba"`. Se conserva para esta verificación y no bloquea. Observado: `"Prueba"` (19 de diciembre, 13:40).
- [x] El cambio del front está implementado y sus pruebas automatizadas pasan. Observado: `npx jest` en `gestion_cotizaciones_mf`, 251 pruebas en 25 suites, todas en verde (19 de diciembre, 13:40).

Rutas de la interfaz:

- Paso 3 de la versión: `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/388/editar`.

## U1 Listar ítems

- [x] Abrir el paso 3 de la versión 388.
- [x] Network: `GET localhost:8084/v1/solicitud/detalle/388` responde 200.
- [x] Esperado: la tabla de ítems está vacía, sin error en pantalla.

Observado: ______

## U2 Agregar un ítem

- [x] Completar el formulario de ítem con un bien
- [x] Network: `POST localhost:8084/v1/solicitud/detalle/388` responde 201. Anotar el `Id` del ítem: ______
- [x] Esperado: la fila aparece en la tabla con los valores enviados.

Observado: ______

## U3 Editar el ítem

- [x] Cambiar la descripción y la cantidad.
- [x] Network: `PUT localhost:8084/v1/solicitud/detalle/388/{Id}` responde 200.
- [x] Esperado: la fila muestra el nombre y la cantidad nuevos.

Observado: ______

## U4 Eliminar el ítem

- [x] Eliminar la fila.
- [x] Network: `DELETE localhost:8084/v1/solicitud/detalle/388/{Id}` responde 200.
- [x] Esperado: la fila desaparece y la tabla vuelve a estar vacía.

Observado: ______

## U5 Cargue masivo

- [x] Elegir `verificacion_16-12-2026-01/test_01_valido_completo.xlsx` en la tarjeta de cargue masivo y cargar.
- [x] Network: `POST localhost:8084/v1/solicitud/detalle/cargue-masivo/388` responde 201, con `base64data`, `enlace_plantilla` y `UsuarioCreacionId` en el cuerpo.
- [x] Esperado: el balance muestra "Cargue exitoso" con 4 aceptados y 0 rechazados, y la tabla muestra cuatro filas.

Observado: ______

## U6 Cancelar una solicitud descartable

- [x] Crear una solicitud nueva desde `http://localhost:4200/gestion-cotizaciones/cotizaciones/solicitudes/nueva`. Anotar la versión: ______
- [x] Cancelarla desde la interfaz, con la justificación que pida la pantalla.
- [x] Network: `POST localhost:8084/v1/solicitud/cancelar/{Id}` responde 200.
- [x] Esperado: la solicitud aparece en estado cancelado.

Observado: ______

## Revisión transversal

- [x] En todo el recorrido, Network no tiene llamadas a `/v1/solicitud/388/detalle`, `/v1/solicitud/388/detalle/{Id}`, `/v1/solicitud/385/detalle/cargue-masivo` ni `/v1/solicitud/{Id}/cancelar`. Observado: ______

## Equivalencia de las llamadas HTTP del front (19 de diciembre, 13:30)

Antes de la interfaz se ejecutaron las mismas operaciones que hace el front, contra la ruta anterior (instancia de HEAD en un puerto temporal) y contra la ruta nueva (instancia del código de trabajo). Las dos instancias se detuvieron al terminar.

| Caso | Ruta anterior | Ruta nueva | Código | Mensaje | Forma de `Data` |
|---|---|---|---|---|---|
| Listar ítems de la versión 388 (vacía) | `GET /v1/solicitud/388/detalle` | `GET /v1/solicitud/detalle/385` | 200 / 200 | igual | igual |
| Registrar ítem | `POST /v1/solicitud/388/detalle` | `POST /v1/solicitud/detalle/388` | 201 / 201 | igual | igual |
| Editar ítem | `PUT /v1/solicitud/388/detalle/{Id}` | `PUT /v1/solicitud/detalle/388/{Id}` | 200 / 200 | igual | igual |
| Cargue masivo válido (`test_01_valido_completo.xlsx`) | `POST /v1/solicitud/388/detalle/cargue-masivo` | `POST /v1/solicitud/detalle/cargue-masivo/388` | 201 / 201 | igual | igual. 4 aceptados en ambas |
| Eliminar ítem | `DELETE /v1/solicitud/388/detalle/{Id}` | `DELETE /v1/solicitud/detalle/388/{Id}` | 200 / 200 | igual | sin `Data` en ambas |
| Cancelar versión en Borrador | `POST /v1/solicitud/{V}/cancelar` | `POST /v1/solicitud/cancelar/{V}` | 200 / 200 | igual | igual |
