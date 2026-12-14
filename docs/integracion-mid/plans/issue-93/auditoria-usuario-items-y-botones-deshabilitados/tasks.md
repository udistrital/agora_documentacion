# Tasks

> **Referencia.** Fuente de verdad: `cotizaciones_mid:openspec/changes/auditoria-usuario-items-solicitud/`.

Cada grupo sigue el mismo orden: escribir primero las pruebas del comportamiento, confirmar que fallan por la razón esperada, implementar lo mínimo para que pasen y ejecutar la suite. Las pruebas se ejecutan con `npx jest`, porque `npm test` falla antes de correr pruebas por un error de esquema en `angular.json`.

## Registro de avance (14 de diciembre)

Rama `feature/issue-93/correciones-item-solicitud` en `gestion_cotizaciones_mf`. Sin commit.

- Grupos 1, 2 y 3 implementados. Grupos 4.1 y 4.2 hechos el 14 de diciembre.
- `npx jest`: 132 pruebas en 8 suites, en verde. Las 117 previas más 15 nuevas.
- `tsc` sobre la aplicación y sobre los specs: sin errores.
- `ng build --configuration development`: código 0.
- ESLint: solo los dos errores previos de `paso-items.component.ts` (selector y `standalone`).
- Prettier: el cliente HTTP y el mapper pasan. El componente y su spec ya tenían diferencias de formato en `HEAD`, y no se tocaron.
- 4.2 hecho: API en `commentarios/verificacion/verificacion_14-12-2026-01.md` e interfaz, escenarios 9.1 a 9.4, en `commentarios/verificacion/verificacion_14-12-2026-02.md`. El MID del puerto 8084 ya corre el build del change.
- 3.1 y 3.3 pendientes: la captura de referencia y la revisión de las pantallas fuera del paso 3 no están registradas. El registro de interfaz no incluye el escenario 9.5 (botones en otras pantallas).
- Pendiente de registro: restauración de los datos de la verificación de interfaz (ítem 109, relación 72 y estado de la versión 277).

## 1. Usuario en el mapper y el servicio

- [x] 1.1 Escribir pruebas del mapper: el alta incluye `UsuarioCreacionId`; la edición incluye `UsuarioModificacionId`; un usuario ausente, cero o negativo produce error antes de cualquier llamada; la edición sigue sin `DetSolicitudCotizacionId`. Verificar: fallan antes de implementar.
- [x] 1.2 Implementar el parámetro de usuario en el mapper. Verificar: las pruebas de 1.1 pasan.
- [x] 1.3 Escribir pruebas del servicio con respuestas simuladas: el cuerpo enviado al MID incluye el usuario en alta y edición. Verificar: fallan antes de implementar.
- [x] 1.4 Pasar el usuario desde `SolicitudItemsMidService.registrar` y `editar`. Verificar: las pruebas de 1.3 pasan.

## 2. Obtención del usuario en el paso 3

- [x] 2.1 Escribir pruebas del paso 3: una escritura obtiene `persona_id`; si `getPersonaId()` rechaza, no llama al MID y muestra un aviso; sin versión, no se obtiene el usuario. Verificar: fallan antes de implementar.
- [x] 2.2 Implementar la obtención del usuario antes de cada escritura en `paso-items.component.ts`. Verificar: las pruebas de 2.1 pasan.

## 3. Estilo de botones deshabilitados

- [ ] 3.1 (Pendiente: requiere navegador; el entorno no tiene uno) Antes de cambiar el estilo, capturar el estado actual de un botón deshabilitado en el paso 3 con el estado 409 y de un botón deshabilitado en el detalle de solicitud.
- [x] 3.2 Aplicar la regla `:disabled` donde un botón de ese tipo se deshabilita, con gris claro y, en `.boton-recto`, la variante `--vino`. Verificado el 14 de diciembre: compilación de Sass y `ng build` sin errores. Cambios: tokens `--agora-deshabilitado-*` en `_tokens.scss`; reglas `:disabled` en los mixins `_paso-asistente.scss` y `_detalle-solicitud.scss`; `.boton-icono:disabled` y exclusión de hover en `paso-items` y `paso-documentos`; se quitó la regla local con `opacity: 0.55` en `mi-cotizacion-proveedor` y `resultado-proveedor`. Sin cambios, con motivo, en `design.md`, sección de archivos.
- [ ] 3.3 (Parcial: el paso 3 se revisó en la interfaz, escenario 9.4 de `verificacion_14-12-2026-02.md`. Faltan las demás pantallas) Revisar visualmente las pantallas de `design.md` con un botón deshabilitado. Verificar: cada botón deshabilitado tiene fondo, borde y texto grises, y el cursor no cambia en los habilitados.

## 4. Verificación

- [x] 4.1 Ejecutar `npx jest` completo y `tsc` sobre la aplicación y los specs. Verificar: pruebas en verde, salvo fallos previos que se nombran en el reporte.
- [x] 4.2 (Hecho el 14 de diciembre, ver el registro de avance) Verificación en vivo, después de desplegar el MID: alta y edición de un ítem, y comprobación de `usuario_creacion_id` y `usuario_modificacion_id` en la base. Restaurar los datos de prueba y anotarlo en el comentario de avance de la issue.
