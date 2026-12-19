# Tareas: rutas con parámetros al final (front)

Los cambios se hacen solo en `gestion_cotizaciones_mf`.

## 2. Pruebas de los servicios

- [x] 2.1 En `solicitud-items-mid.service.spec.ts`, escribir pruebas que verifiquen la URL nueva de listar, registrar, editar y eliminar ítems. Deben fallar con el código actual.
- [x] 2.2 En `solicitud-cotizacion-mid.service.spec.ts`, escribir la prueba de la URL nueva de cancelación. Debe fallar con el código actual.
- [x] 2.3 Escribir la prueba de la URL nueva de cargue masivo, en el servicio que la use.

## 3. Cambio en los servicios

- [x] 3.1 Cambiar las plantillas de ruta en `solicitud-items-mid.service.ts` y que las pruebas de 2.1 pasen.
- [x] 3.2 Cambiar la ruta de cancelación en `solicitud-cotizacion-mid.service.ts` y que la prueba de 2.2 pase.
- [x] 3.3 Cambiar la ruta de cargue masivo y que la prueba de 2.3 pase.

## 4. Verificación

- [x] 4.1 Ejecutar las pruebas unitarias de los servicios afectados y registrar el resultado.
- [x] 4.2 Verificar en vivo contra el MID con las rutas nuevas que cada llamada responde igual que con la ruta anterior. Registrado en `commentarios/verificacion/verificacion_19-12-2026-03.md`: equivalencia HTTP de seis operaciones y verificación de interfaz. Sin marcar en ese archivo: la sesión del root y DevTools.

## 5. Documentación viva

- [x] 5.1 Actualizar `cotizaciones/plan-endpoints-mid.md` y `README.md` de `docs/integracion-mid` con las rutas nuevas.
- [x] 5.2 No modificar los planes ya cerrados de las issues 93 y 110 (`plans/`), ni los comentarios de `commentarios/comment_*`. Su contenido refleja la referencia vigente en el momento de su implementación.

## 6. Cierre

- [x] 6.2 Confirmar que no quedan referencias a las rutas anteriores en el código del front ni en `cotizaciones/plan-endpoints-mid.md` y `README.md`.
