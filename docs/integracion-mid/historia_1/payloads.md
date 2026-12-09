# Historia 1: payloads por funcionalidad y origen en el MF

Fecha de corte: 1 de diciembre de 2026. Estado: contrato MID–MF en definición. Las dudas abiertas están en la sección 6.

## 1. Alcance

**Incluido:** crear borrador, actualizar borrador (incluido el autoguardado), listar y ver detalle. La captura de CIIU y SNIES del paso 5 sí entra.

**Excluido de esta historia:**
- Envío y publicación a proveedores, con sus invitaciones y notificaciones.
- Sugerencia o recuperación de una lista de proveedores elegibles.
- Cargue masivo de ítems.
- Radicación del paso 7.
- Historial de versiones y reversión de S-04 (D7).
- Foro, decisión y validación.

La lógica de negocio particular de los proveedores no se diseña en esta historia. El objetivo es fijar los intercambios entre MF y MID, y aplicar a cotizaciones la arquitectura que ya existe para proveedores.

## 2. Responsabilidades

- **MF.** Lee los catálogos desde `parametros` y los datos de necesidad desde SICAPITAL. Entrega al MID los datos en la forma que el MID espera. El presupuesto (CDP) lo muestra el MF; el CRUD no tiene dónde guardarlo.
- **MID.** Gestiona los datos: cruces entre esquemas, enriquecimiento, guardado y modificación. Consulta `parametros` solo para enriquecer campos, no para entregar catálogos al MF. Escribe solo en cotizaciones. No escribe en proveedores ni en terceros (decisión del 1 de diciembre). El responsable y el ordenador deben existir en `terceros` antes de la llamada; el MID los valida por lectura.
- **Fuente de verdad.** El MID. El `localStorage` del MF guarda solo datos de sesión y datos que necesitan varias vistas, incluido el identificador del borrador.
- **Autoguardado.** Cada guardado va al MID. El MID devuelve el objeto enriquecido al hacer POST. El MF muestra ese resultado.

## 3. Regla de objeto completo

Decisión de la reunión del 2 de diciembre, que reemplaza la regla de omisión de D-08/D-09:

- El MF envía el **objeto completo** en cada guardado, tanto en creación como en actualización. Ya no envía payloads parciales.
- **Todos los valores son finales e intencionales**, incluidas la cadena vacía (`""`) y `null`. No hay "campo omitido que no cambia": lo que el MF manda es el estado completo del borrador.
- El MID no infiere intención a partir de la interfaz ni fusiona contra el estado previo: recibe el objeto completo y lo persiste con `PUT` (el CRUD reemplaza todo el registro; no hay `PATCH`).

> Verificación (2 de diciembre, CRUD local): el `PUT` del CRUD reemplaza todo el registro. Como el MF envía siempre el objeto completo, no se necesita el ciclo leer–fusionar: el MID persiste lo recibido. Un `null` recibido se escribe como `nil`; una cadena vacía se escribe como `""`.
>
> Nota de modelo (cambio de CRUD acordado, pendiente): todos los campos de `hist_mst_solicitud_cotizacion` pasan a nullable excepto `estado`, que sigue `NOT NULL`. La creación inicia el estado en Borrador. Así, el objeto completo puede llevar `null` en cualquier campo distinto de `estado` mientras el borrador se completa por pasos.

## 4. Funcionalidades

### 4.1 Crear borrador

**Intención.** Guardar una solicitud nueva en borrador con los datos de los pasos 1 a 6. El MID asigna el identificador del borrador en el primer guardado y lo devuelve.

**Origen.** Asistente de creación (`asistente-solicitud`). Cada autoguardado y el botón "Guardar borrador" envían el paso actual al MID.

**Componentes del payload:**

A. **Necesidad (paso 1, datos que el MF lee de SICAPITAL).**
- Unidad ejecutora, vigencia y número de necesidad.
- Título, objetivo, requisitos, observaciones y plazo de ejecución. Son obligatorios en el CRUD.
- Ordenador del gasto y responsable. Se entregan como identificadores enteros que apuntan a `terceros.tercero.id`. Deben existir antes de la llamada (son usuarios autenticados). El MID no los crea ni los modifica.
- Justificación de selección. **No se adjunta en creación.** Ver la duda 1 de la sección 6.

B. **Datos generales (paso 2).**
- Dependencia solicitante y dependencia destino (identificadores de OIKOS).
- Fecha de apertura y fecha de cierre.
- Regla del cronograma: el MF valida los días hábiles con festivos (mínimo 3 entre apertura y cierre). Los festivos vienen de Nager.Date, que se queda en el MF (decisión del 1 de diciembre). El MID no repite esa validación ni consulta festivos.
- Criterio de selección. Texto enriquecido.
- Plan de acción. Se entrega como identificador numérico. Ver la duda 2 de la sección 6.

C. **Ítems (paso 3, modo individual).**
- Por cada ítem: tipo (bien o servicio), nombre, descripción, unidad, cantidad y valor unitario techo (opcional).
- El modo masivo queda fuera de alcance.

D. **Contratación y pago (paso 4).**
- Tipo de contrato, medio de pago y forma de pago. El MF entrega el valor seleccionado. El MID lo enriquece con `parametros`.
- Parámetros de pago: condición, porcentaje, y de forma opcional nota y requisitos.
- Los porcentajes deben sumar 100 % al final del registro. Falta decidir si el plan de pagos se registra completo desde el inicio o si cada pago se registra cuando ocurre (duda 10). La historia 1 no implementa ninguna regla de `forma_pago`.

E. **Proveedores objetivo (paso 5).**
- Actividades CIIU y área y núcleo SNIES. Este paso sí entra en el alcance.
- No hay sugerencia ni lista de proveedores elegibles.

F. **Documentos (paso 6).**
- Referencias a los anexos cargados (identificador UUID, nombre, peso, formato, autor). El payload no lleva archivos. Los metadatos viven en `gestor_documental`; el CRUD guarda solo UUID y la relación en la tabla `documento` (cambio acordado, pendiente).
- Documentos requeridos: la solicitud lleva una lista de requisitos documentales, cada uno con su descripción y la bandera obligatorio o complementario, que se guarda en la tabla `documentos_requeridos` asociada a la solicitud (cambio de CRUD acordado, pendiente). Esta lista describe lo que se exige; no contiene archivos.

G. **Revisión (paso 7).** No aporta datos.

**Respuesta.** El objeto enriquecido con los datos de `parametros` y de `terceros`, y con el identificador del borrador.

**Usuario creador.** El MID lo toma de la sesión. La fuente de la identidad todavía no está definida (duda 8).

### 4.2 Actualizar borrador

**Intención.** Reemplazar los valores de un borrador existente, conservando su identificador. Aplica la regla de objeto completo de la sección 3.

**Origen.** Asistente en modo edición. El autoguardado envía los cambios al MID; hoy guarda en `localStorage`, y eso cambia con esta historia.

**Componentes del payload.** Los mismos de la sección 4.1. El MF envía el objeto completo en cada guardado; `""` y `null` son valores finales.

Además:
- **Id de la versión.** El id de la versión del histórico viaja en el cuerpo. Una versión se modifica (con `PUT`) hasta que cambie de estado (decisión del 2 de diciembre).
- **Concurrencia.** Se asume que un solo usuario modifica cada solicitud a la vez; no hay control de concurrencia.

**Respuesta.** Igual que en creación: devuelve el objeto enriquecido con los datos de `parametros` y `terceros`, y con el identificador del borrador. Confirmado el 1 de diciembre.

### 4.3 Listar solicitudes

**Intención.** Mostrar solicitudes en una tabla paginada con filtros.

**Origen.** `listado-solicitudes.component.ts`.

**Criterios:**
- Vigencia: 2026, 2025, 2024 o histórico.
- Unidad ejecutora. Vacío significa todas.
- Estado. Vacío significa todos.
- Tipo de cotización: bienes, servicios, mixto o todos. El modelo usa `BIEN_Y_SERVICIO`.
- Búsqueda libre: número, palabra clave o título. El CRUD filtra por texto parcial con `__icontains` (verificado el 2 de diciembre). El filtro sin operador es exacto.
- Página (base 0) y tamaño de página.

**Respuesta.** Filas con identificador, vigencia, unidad ejecutora, título, apertura, cierre, dependencia, tipo, estado y los campos opcionales de versión, revisión y última modificación. Total de filas que cumplen el filtro.

**Contrato propuesto (3 de diciembre, pendiente de revisión con el equipo).**

- **Rutas.** `GET /v1/solicitudes-cotizacion/solicitante/:terceroId` lista las solicitudes creadas por el tercero (`usuario_creacion_id`). `GET /v1/solicitudes-cotizacion/encargado/:terceroId` lista las que tienen al tercero como encargado (`responsable_tercero_id`). Subrutas con id literal: los ids son enteros positivos y los literales se validan. Sin verificación de identidad en esta historia; el token más allá del gateway está por confirmar.
- **Parámetros opcionales.** `vigencia` (entero), `unidadEjecutora` (entero), `estado` (entero, `estado_id`), `pagina` (base 0, default 0), `tamanio` (default 10), `busqueda` (bloqueante 1) y `tipo` (bloqueante 2). Vacío o ausente significa todos. Nombres en PascalCase en el JSON.
- **Reglas.** Solo la versión vigente (`registro_actual = true`). Orden `Id` descendente. Un parámetro inválido responde 400. Una lista vacía responde 200 con `Total: 0`. El POST y el PUT exigen `TerceroId` en la raíz; las solicitudes con `usuario_creacion_id` nulo, anteriores a este contrato, no aparecen en el listado del solicitante.
- **Respuesta 200.** `{ "Total", "Pagina", "TamanioPagina", "Data": [ { "Id", "Vigencia", "UnidadEjecutoraId", "Titulo", "FechaApertura", "FechaCierre", "DependenciaSolicitanteId", "Tipo", "Estado" } ] }`.
- **`plan_accion`.** En el contrato viaja como texto. Su tratamiento en el procesamiento interno queda abierto y explícito.
- **`vigencia = histórico`.** Se retira: es un artefacto de la maquetación.

**Bloqueante 1: búsqueda libre.** El CRUD no tiene OR. Verificado el 3 de diciembre:
- `Titulo__icontains:verif|hola` devuelve `Total: 0`, aunque existe un título con "verif".
- `Id__in:1|2` devuelve 404, y `Id__in:1,2` devuelve 400, porque la coma separa condiciones.
- `Id__in` acepta un solo valor.

*Actualización del 4 de diciembre (cambio pendiente de despliegue):* `Id__in:1|2` devuelve los dos Ids y `Titulo__icontains:verif|hola` devuelve los registros que contienen cualquiera de los dos textos. Un `|` literal se escribe `\|`. El OR entre campos distintos (búsqueda libre sobre número, palabra clave y título) sigue sin existir en el CRUD.
- Las condiciones separadas por coma se combinan con AND.

Opciones: (a) tres consultas, una por campo, y unión en el MID, con paginación inexacta; (b) buscar solo por título en la primera iteración; (c) un campo de texto combinado en el CRUD, que es un cambio de CRUD. Recomendación preliminar: (b).

**Bloqueante 2: filtro por bien o servicio. Resuelto el 9 de diciembre.** Es requisito de la pantalla. El MID clasifica la solicitud en `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id` (8213 bien, 8214 servicio, 8215 mixta, NULL sin detalles), a partir de los detalles registrados. El detalle solo acepta 8213 u 8214. El MF filtra por ese campo con la consulta del maestro a través del MID. El campo `Tipo` de la respuesta del listado sale de ese mismo campo. No se implementa un endpoint especial en el CRUD. El endpoint `por-tipo` se aplicó en el PR #6 de `cotizaciones_crud` (https://github.com/udistrital/cotizaciones_crud/pull/6), que no se fusionará a `develop`. Se descartó el 9 de diciembre porque `hist_mst_solicitud_cotizacion.tipo_bien_servicio_id` (antes `tipo_necesidad_id`, por un error de migración) puede guardar la clasificación de la solicitud, y el filtro se hace sobre ese campo.

Ambos bloqueantes se revisan con el equipo antes de cerrar el contrato.

### 4.4 Ver detalle

**Intención.** Devolver la solicitud para la pantalla de detalle y para la edición.

**Origen.** `solicitud.resolver.ts` y `editar-solicitud.component.ts`.

**Respuesta del MID:**
- Datos de la solicitud del CRUD, con nombres de catálogos y de terceros resueltos desde `parametros` y `terceros`.
- Ítems y su cabecera.
- Contratación y pago, con parámetros de pago.
- Segmentación CIIU y SNIES.
- Documentos (referencias y metadatos).
- Historial. Solo eventos de creación y de edición de la solicitud, por ahora.

**Fuera de la respuesta del MID:**
- Necesidad, presupuesto y CDP. Los compone el MF desde SICAPITAL.
- Notificaciones y cotizaciones recibidas. Dependen de publicación y de ofertas, que están fuera de alcance.

**Solicitud inexistente.** Una solicitud bien formada pero inexistente responde `404` (decisión del 2 de diciembre). El MF la muestra como "solicitud no encontrada".

## 5. Reparto de escrituras

Según la decisión de esta sesión, el MID escribe en tres recursos:

| Recurso | Escritura en esta historia |
|---|---|
| Cotizaciones (solicitud y sus relaciones) | Sí. Es el objeto de la historia. |
| Proveedores | No. La captura CIIU/SNIES no escribe proveedores. |
| Terceros | No. El responsable y el ordenador deben existir antes de la llamada. El MID solo los lee (decisión del 1 de diciembre). |

## 6. Dudas abiertas

Cada duda indica su estado y el comentario que la acompaña.

1. **Justificación de selección.** Era `NOT NULL` en el CRUD y se rellenaba con una cadena vacía para desbloquear la creación.
   > **Resuelta (2 de diciembre):** el campo pasa a nullable (cambio de CRUD acordado, pendiente) y en la creación se deja en `null`, no en `""`. La creación no incluye la justificación. Cierra D-10.

2. **Plan de acción.** El CRUD lo guarda como entero (`plan_accion_id`). El esquema antiguo lo referencia como `administrativa.plan_accion`, que no aparece en `parametros` ni en las issues. El MF lo captura como texto libre.
   > **Abierta (2 de diciembre):** sigue sin resolverse; el equipo lo revisa el 3 de diciembre. Desde el MID se asume por ahora que llega un valor numérico.

3. **Responsable y ordenador.** Son enteros que referencian `terceros.tercero.id`. El MF los entrega como IDs.
   > **Resuelta (1 de diciembre):** el responsable y el ordenador deben existir en `terceros`, porque son usuarios logueados. El MID no los crea ni modifica `terceros`. Queda pendiente, en el MF, resolver el código del ordenador (`ORD-0042`) a su ID.

4. **Criterio de selección.** El CRUD lo define como `varchar(250)`. El MF lo captura como texto enriquecido.
   > Observación: el texto enriquecido incluye etiquetas, y no se puede garantizar 250 caracteres. Probablemente el campo cambie a `TEXT`.

5. **Número de necesidad.** Se asume entero, igual que la duda 3.
   > Comentario: el MF muestra la etiqueta `NEC-2026-…`. El valor enviado debe ser el número, no la etiqueta. Confirmar el formato.

6. **Listas vacías y cadenas vacías.** Rige la regla de objeto completo de la sección 3.
   > **Resuelta (2 de diciembre):** el MF envía el objeto completo en cada guardado; `""` y `null` son valores finales e intencionales. Se descarta la regla de omisión de D-08/D-09.

7. **Captura de CIIU y SNIES.** Sí entra en el alcance. Ver la sección 4.1, E.

8. **Usuario creador (fuente de la identidad).** Confirmado el 1 de diciembre: `UsuarioCreacionId` es nullable y mutable. *Actualización del 4 de diciembre:* por PUT solo se asigna cuando el registro no tiene valor. Las pruebas de integración del CRUD (`mst_solicitud_cotizacion.go` y `TestMstSolicitudCotizacionUsuarioCreacionIdOpcionalOmitido`) y el último comentario de #78 lo confirman. La documentación de #78 que lo describe como obligatorio en el POST está desactualizada.
   > **Resuelta (2 de diciembre):** el MF incluye el `terceroId` en el cuerpo de la petición, igual que en proveedores (`agora_mid:services/caracterizacion_natural.go` escribe la auditoría en el payload: `UsuarioCreacionId` y `UsuarioModificacionId` en el alta, solo `UsuarioModificacionId` en la actualización, con `aplicarAuditoriaAlta`/`aplicarUsuarioModificacion`). El MID no toma la identidad de sesión ni de token: usa el `terceroId` recibido como actor de auditoría. Este `terceroId` no identifica la solicitud ni aporta clave natural al borrador; la visibilidad de las consultas por rol es la duda 9, aparte.

9. **Visibilidad del listado.**
   > **Resuelta (2 de diciembre):** los solicitantes (creadores) ven sus solicitudes; los encargados (ordenadores) ven aquellas en que figuran como encargado. No hay más reglas. El MF resuelve el tercero del encargado.

10. **Forma de pago.**
    > **Resuelta (2 de diciembre):** el plan de pagos se registra completo desde el inicio (plan de la solicitud), con validación de que los porcentajes sumen 100 %. Se descarta la variante de pagos 1:N conforme ocurren.

11. **Control de versión en la actualización.**
    > **Resuelta (2 de diciembre):** se asume que un solo usuario modifica cada solicitud a la vez; no hay concurrencia. Una versión se modifica (con `PUT`) hasta que cambie de estado; el id de la versión viaja en el cuerpo.

12. **Respuesta del PUT.** Resuelta (1 de diciembre): igual que el POST, devuelve el objeto enriquecido.

## 7. Discrepancias con otros documentos

Estas discrepancias quedan pendientes de corregir en los documentos del plan:

- `plan.md` y `README.md` dicen que el MF llama a SICAPITAL por HTTP. En el código, el cruce es simulado. La decisión de esta sesión es que el MF lee SICAPITAL.
- El plan de #50 da por hecho que los catálogos de Cotizaciones se leen de `parametros`. En el código, los catálogos son constantes locales.
- #78 dice que `UsuarioCreacionId` es obligatorio en el POST. Las pruebas dicen lo contrario, y el 1 de diciembre se confirmó que es nullable y mutable. Se corrige la documentación de #78 y del spec.
- Reintentos: ninguna especificación de `agora_mid` define reintentos automáticos. El MID no reintenta escrituras. Si un registro falla, responde al MF con fallo. Ver `spec_study.md`, sección 2.
- Regla de datos: la regla de omisión de D-08/D-09 queda reemplazada por la regla de objeto completo (reunión del 2 de diciembre, sección 3). El MF envía siempre el objeto completo con valores finales.
