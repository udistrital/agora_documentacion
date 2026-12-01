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

## 3. Regla de omisión

Esta regla rige en creación y en actualización:

- **Campo omitido:** no cambia.
- **Campo con valor o con `null`:** es una intención. `null` borra el valor.
- **Lista vacía:** reemplaza la lista existente.
- **Cadena vacía (`""`):** reemplaza la cadena existente.

> Decisión (1 de diciembre): la cadena vacía (`""`) se mantiene como reemplazo intencional. El MF es responsable de enviar solo los campos que cambiaron o de cargar el borrador completo antes de enviarlo. El MID no infiere intención a partir de la interfaz.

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
- Referencias a los anexos cargados (identificador UUID, nombre, peso, formato, autor). El payload no lleva archivos.

G. **Revisión (paso 7).** No aporta datos.

**Respuesta.** El objeto enriquecido con los datos de `parametros` y de `terceros`, y con el identificador del borrador.

**Usuario creador.** El MID lo toma de la sesión. La fuente de la identidad todavía no está definida (duda 8).

### 4.2 Actualizar borrador

**Intención.** Reemplazar los valores de un borrador existente, conservando su identificador. Aplica la regla de omisión de la sección 3.

**Origen.** Asistente en modo edición. El autoguardado envía los cambios al MID; hoy guarda en `localStorage`, y eso cambia con esta historia.

**Componentes del payload.** Los mismos de la sección 4.1, con la regla de omisión aplicada por campo.

Además:
- **Versión base.** Versión y revisión que el MF mostró al abrir el borrador. Sirve para detectar cambios concurrentes. Ver la duda 11.
- **Justificación.** El paso 7 de la edición la exige. Solo se envía si el flujo la requiere para un borrador; esto está por confirmar.

**Respuesta.** Igual que en creación: devuelve el objeto enriquecido con los datos de `parametros` y `terceros`, y con el identificador del borrador. Confirmado el 1 de diciembre.

### 4.3 Listar solicitudes

**Intención.** Mostrar solicitudes en una tabla paginada con filtros.

**Origen.** `listado-solicitudes.component.ts`.

**Criterios:**
- Vigencia: 2026, 2025, 2024 o histórico.
- Unidad ejecutora. Vacío significa todas.
- Estado. Vacío significa todos.
- Tipo de cotización: bienes, servicios, mixto o todos. El modelo usa `BIEN_Y_SERVICIO`.
- Búsqueda libre: número, palabra clave o título.
- Página (base 0) y tamaño de página.

**Respuesta.** Filas con identificador, vigencia, unidad ejecutora, título, apertura, cierre, dependencia, tipo, estado y los campos opcionales de versión, revisión y última modificación. Total de filas que cumplen el filtro.

**Visibilidad.** Por decidir (duda 9). Se deja abierta.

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

**Solicitud inexistente.** La respuesta es nula. El MF la muestra como "solicitud no encontrada".

## 5. Reparto de escrituras

Según la decisión de esta sesión, el MID escribe en tres recursos:

| Recurso | Escritura en esta historia |
|---|---|
| Cotizaciones (solicitud y sus relaciones) | Sí. Es el objeto de la historia. |
| Proveedores | No. La captura CIIU/SNIES no escribe proveedores. |
| Terceros | No. El responsable y el ordenador deben existir antes de la llamada. El MID solo los lee (decisión del 1 de diciembre). |

## 6. Dudas abiertas

Cada duda indica su estado y el comentario que la acompaña.

1. **Justificación de selección.** Es `NOT NULL` en el CRUD (confirmado en el DBML, el SQL y la tabla de #84). En el MF es el texto que S-11 exige al enviar a validación. Para desbloquear la creación, el MF no lo adjunta y el MID guarda una cadena vacía.
   > Comentario: si el campo participa en una actualización en un segundo paso o posterior, la nulidad debe reconsiderarse. Cadena vacía no es lo ideal. Hay que confirmarlo con el equipo.

2. **Plan de acción.** El CRUD lo guarda como entero (`plan_accion_id`). El esquema antiguo lo referencia como `administrativa.plan_accion`, que no aparece en `parametros` ni en las issues. El MF lo captura como texto libre.
   > Comentario: que se capture como texto es probablemente un error. Queda para análisis. Desde el MID se asume que llega un valor numérico.

3. **Responsable y ordenador.** Son enteros que referencian `terceros.tercero.id`. El MF los entrega como IDs.
   > **Resuelta (1 de diciembre):** el responsable y el ordenador deben existir en `terceros`, porque son usuarios logueados. El MID no los crea ni modifica `terceros`. Queda pendiente, en el MF, resolver el código del ordenador (`ORD-0042`) a su ID.

4. **Criterio de selección.** El CRUD lo define como `varchar(250)`. El MF lo captura como texto enriquecido.
   > Observación: el texto enriquecido incluye etiquetas, y no se puede garantizar 250 caracteres. Probablemente el campo cambie a `TEXT`.

5. **Número de necesidad.** Se asume entero, igual que la duda 3.
   > Comentario: el MF muestra la etiqueta `NEC-2026-…`. El valor enviado debe ser el número, no la etiqueta. Confirmar el formato.

6. **Listas vacías y cadenas vacías.** Se mantiene la regla de la sección 3.
   > **Resuelta (1 de diciembre):** se mantiene `""` como reemplazo intencional. El MF envía solo los campos modificados o carga el borrador completo antes de enviarlo. El MID no infiere intención.

7. **Captura de CIIU y SNIES.** Sí entra en el alcance. Ver la sección 4.1, E.

8. **Usuario creador (fuente de la identidad).** Abierta. Confirmado el 1 de diciembre: `UsuarioCreacionId` es nullable y mutable. Las pruebas de integración del CRUD (`mst_solicitud_cotizacion.go` y `TestMstSolicitudCotizacionUsuarioCreacionIdOpcionalOmitido`) y el último comentario de #78 lo confirman. La documentación de #78 que lo describe como obligatorio en el POST está desactualizada. Falta definir de dónde toma el MID la identidad del usuario.

9. **Visibilidad del listado.** Abierta por ahora. En el futuro, un servicio especializado dará el rol de cada usuario. La visibilidad se definirá también por datos de la base, como el usuario creador.

10. **Forma de pago.** Se define la forma de pago en el contrato para que el frontend funcione. Confirmado: al final del registro, los porcentajes suman 100 %. Abierto (1 de diciembre): no es claro si el plan de pagos se registra completo desde el inicio, o si cada pago se registra conforme se hace. Esa diferencia cambia la semántica de `forma_pago`: un plan de la solicitud o pagos registrados 1:N. Mientras tanto, la historia 1 no implementa ninguna regla de porcentajes.
    > Comentario: esto huele mal. Mantenerlo así por ahora y revisarlo cuando se defina la semántica de `forma_pago`.

11. **Control de versión en la actualización.** Abierta. Lo que sí se garantiza es una base para que el guardado y el autoguardado funcionen desde el MID. La gestión o decisión desde el MF queda fuera del alcance.

12. **Respuesta del PUT.** Resuelta (1 de diciembre): igual que el POST, devuelve el objeto enriquecido.

## 7. Discrepancias con otros documentos

Estas discrepancias quedan pendientes de corregir en los documentos del plan:

- `plan.md` y `README.md` dicen que el MF llama a SICAPITAL por HTTP. En el código, el cruce es simulado. La decisión de esta sesión es que el MF lee SICAPITAL.
- El plan de #50 da por hecho que los catálogos de Cotizaciones se leen de `parametros`. En el código, los catálogos son constantes locales.
- #78 dice que `UsuarioCreacionId` es obligatorio en el POST. Las pruebas dicen lo contrario, y el 1 de diciembre se confirmó que es nullable y mutable. Se corrige la documentación de #78 y del spec.
- Reintentos: ninguna especificación de `agora_mid` define reintentos automáticos. El MID no reintenta escrituras. Ver `spec_study.md`, sección 2.
