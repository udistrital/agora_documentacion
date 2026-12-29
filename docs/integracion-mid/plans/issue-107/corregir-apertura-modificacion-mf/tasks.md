# Tareas: corregir la apertura de la modificación en el front

Los cambios se hacen solo en `gestion_cotizaciones_mf`, en la rama
`feature/issue-107/crear-modificacion-solicitud`. No requieren cambios en
`cotizaciones_mid` ni en `cotizaciones_crud`.

## 1. Pruebas del componente

Crear `gestion_cotizaciones_mf:src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.spec.ts`.

- [x] 1.1 Escribir una prueba que verifique que, tras un `POST` exitoso, la
  navegación usa `["cotizaciones", "solicitudes", <id nuevo>,
  "solicitar-modificacion"]` con `replaceUrl`, sin el prefijo
  `/gestion-cotizaciones`, y que el `GET` del MID carga el id nuevo. Debe
  fallar con el código actual. Verificado el 27-12-2026: falla por el prefijo
  `/gestion-cotizaciones` en los comandos de navegación.
- [x] 1.2 Escribir una prueba que verifique que, después de abrir la
  modificación, `volverAlDetalle` y `alGuardar` navegan al detalle del id
  nuevo y no al de la ruta inicial. Debe fallar con el código actual.
  Verificado el 27-12-2026: falla porque usan el id `393` de la ruta inicial.
- [x] 1.3 Escribir una prueba que verifique que, si la navegación se rechaza,
  se muestra un aviso y el editor igualmente carga la versión nueva. Debe
  fallar con el código actual. Verificado el 27-12-2026: falla porque
  `showAlert` no se llama.
- [x] 1.4 Escribir una prueba que verifique que una versión en
  `modificando-solicitud` no llama `mid.modificar` y abre el editor con esa
  versión. Debe fallar con el código actual. Verificado el 27-12-2026: falla
  porque `mid.modificar` se llamó dos veces.

## 2. Cambio en `editar-solicitud.component.ts`

- [x] 2.1 Corregir los comandos de navegación de D1 y comprobar su resultado:
  cargar la versión nueva en ambos desenlaces y mostrar el aviso cuando la
  navegación falle. Verificar que las pruebas 1.1 y 1.3 pasan. Verificado el
  28-12-2026: ambas pruebas pasan.
- [x] 2.2 Reemplazar el `solicitudId` de solo lectura por el id de versión
  vigente de la edición, actualizarlo con el `Data.Id` de la respuesta y
  usarlo en `alGuardar` y `volverAlDetalle` (D2). Verificar que la prueba 1.2
  pasa. Verificado el 28-12-2026: la prueba 1.2 pasa.
- [x] 2.3 Agregar la condición de D3 en `evaluar` para omitir el `POST` cuando
  la versión ya es la modificación abierta; verificar que la prueba 1.4 pasa
  y que los estados de origen siguen llamando al MID. Verificado el
  28-12-2026: la prueba 1.4 pasa; los estados de origen siguen llamando al
  MID, lo confirman las pruebas 1.1 a 1.3, que parten de una versión enviada.

## 3. Verificación

- [x] 3.1 Ejecutar las pruebas unitarias del componente y la suite completa
  del proyecto, y registrar el resultado con fecha y conteo. Ejecutado el
  28-12-2026: `npx jest src/app/modules/cotizaciones/solicitante/pages/editar-solicitud/editar-solicitud.component.spec.ts --runInBand`
  pasó 4 de 4; `npx jest --runInBand` pasó 260 de 260 en 26 suites.
- [x] 3.2 Verificar en vivo contra el MID: abrir una modificación desde una
  versión enviada y comprobar que la URL y el `GET` usan el id nuevo; elegir
  «Continuar modificación» en la versión de modificación y comprobar que no
  hay un segundo `POST` y que el editor abre. Registrar el resultado en
  `commentarios/verificacion/` por fecha y anotar los registros restaurados
  después de la prueba. Completada el 28-12-2026: la verificación en vivo
  con navegador se ejecutó en su totalidad con resultado satisfactorio
  (U1 creó la versión `2110` del maestro `1589`; U2 abrió el editor sin
  repetir el `POST`); registro en
  `commentarios/verificacion/verificacion_28-12-2026.md`.

## 4. Documentación viva

- [x] 4.1 Registrar en el plan `crear-modificacion-solicitud` que la tarea 2.3
  queda resuelta por este cambio, y corregir en su tarea 4.2 la referencia a
  `commentarios/verificacion/verificacion_22-12-2026-01.md` por el nombre real
  del archivo, `verificacion_22-12-2026.md`. Completada el 28-12-2026.
- [x] 4.2 No modificar los planes cerrados de las issues 93 y 110 ni los
  comentarios `commentarios/comment_*`. Cumplido el 28-12-2026.
