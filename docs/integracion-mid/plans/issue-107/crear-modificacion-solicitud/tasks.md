# Tareas: crear la modificación de una solicitud (front)

Los cambios se hacen solo en `gestion_cotizaciones_mf`, en la rama `feature/issue-107/crear-modificacion-solicitud`. El MID debe estar desplegado con `POST /v1/solicitud/modificar/{idMst}` antes de verificar en vivo.

## 1. Pruebas del servicio

- [x] 1.1 En el servicio HTTP de solicitud, escribir una prueba que verifique que `POST /v1/solicitud/modificar/{idMst}` se llama con `idMst` igual a `mid.solicitudId` y con `UsuarioCreacionId` tomado del `persona_id`. Debe fallar con el código actual.
- [x] 1.2 Escribir una prueba que verifique que `Data.Id` de la respuesta se guarda como `mid.versionId` de la fila. Debe fallar con el código actual.
- [x] 1.3 Escribir pruebas de los errores de D3: `409` no navega al editor y muestra el mensaje del MID; `502` no cambia el estado de la fila y muestra el aviso de revisar la solicitud. Deben fallar con el código actual.

## 2. Cambio en la acción de modificación

- [x] 2.1 Agregar el método de llamada en el servicio HTTP de solicitud y que las pruebas de 1.1 pasen.
- [x] 2.2 Cambiar `iniciarEdicionRestringida` para llamar al servicio real cuando la fila tiene `mid.solicitudId`, y conservar el comportamiento actual en otro caso. Verificar que las pruebas de 1.2 y 1.3 pasan.
- [x] 2.3 Verificar que, después de la apertura, la pantalla de edición carga el borrador con el `mid.versionId` nuevo: la ruta, el `GET` del MID y los ítems deben apuntar a la versión de modificación. Escribir la prueba antes de confirmarlo. Observado el 22-12-2026: el `GET` y los ítems cargaron la versión 394, pero la URL permaneció en la versión anterior 393; tarea pendiente. Quedó resuelta por el cambio `corregir-apertura-modificacion-mf`: sus pruebas 1.1 y 1.2 cubren la ruta y el `GET` con el id nuevo (28-12-2026) y la confirmación en vivo queda registrada en `commentarios/verificacion/verificacion_28-12-2026.md`.

## 3. Cargue masivo en modo restringido

- [x] 3.1 Escribir una prueba del asistente de ítems: con `modoEdicion` igual a `restringida`, la tarjeta de cargue masivo no aparece; con `completa`, sí. Debe fallar con el código actual.
- [x] 3.2 Ocultar la tarjeta masiva en modo restringido en `paso-items`, y pasar a individual un borrador que venía en modo masivo. Verificar que la prueba de 3.1 pasa.

## 4. Verificación

- [x] 4.1 Ejecutar las pruebas unitarias de los servicios y del asistente afectados, y registrar el resultado. Ejecutado el 22 de diciembre de 2026: 256 pruebas en 25 suites pasan; el build de desarrollo compila.
- [ ] 4.2 Verificar en vivo contra el MID: abrir una modificación desde una solicitud enviada; comprobar que el editor carga la versión nueva y que el cargue masivo no aparece. Registrar el resultado en `commentarios/verificacion/` y anotar los registros restaurados después de la prueba. Ejecución del 22-12-2026 registrada en `commentarios/verificacion/verificacion_22-12-2026.md`; la URL no quedó apuntando a la versión nueva y el listado sigue devolviendo la vigente, por lo que la integración queda pendiente.

## 5. Documentación viva

- [x] 5.1 Agregar `POST /v1/solicitud/modificar/{idMst}` en `cotizaciones/plan-endpoints-mid.md` y en `README.md` de `docs/integracion-mid`. Registrado el 21 de diciembre de 2026, con la sección de decisiones del README y una fila en la tabla de endpoints.
- [x] 5.2 No modificar los planes cerrados de las issues 93 y 110 ni los comentarios `commentarios/comment_*`.
