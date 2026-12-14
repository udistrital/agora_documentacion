# Inventario de parametrías de Cotizaciones

**Issue:** #86 - Creación de scripts SQL para paramétricas de Cotizaciones

**Repositorio:** `agora_documentacion`

**Rama:** `docs/issue-86/catalogos-parametricos-cotizaciones`

**Estado:** Análisis técnico preliminar - pendiente de validación funcional e institucional

## 1. Objetivo

Identificar las referencias paramétricas requeridas por el modelo y los procesos de Cotizaciones, contrastarlas con las matrices de migración, los antecedentes funcionales y los catálogos existentes en el repositorio.

El inventario permitirá determinar cuáles referencias requieren reutilización, cuáles necesitan validación y cuáles podrían requerir la creación o ajuste de registros en el servicio Parámetros.

Este documento es un insumo de análisis. No constituye aprobación funcional de códigos, nombres, descripciones ni valores de los catálogos.

## 2. Fuentes revisadas

- Issue #86: alcance y criterios de aceptación de los scripts de parametrización.
- Issue #83: implementación del MID de Cotizaciones y decisiones sobre el consumo de parámetros.
- Issue #78 y modelo relacionado: referencias preliminares a `parametros.parametro`.
- Issue #41: antecedentes y decisiones sobre catálogos específicos de Cotizaciones.
- Issue #32: propuestas funcionales y antecedentes de valores de Cotizaciones.
- Issue #34: definición de reglas, estados, roles y permisos.
- Issue #73: actualización del modelo de datos de Cotizaciones.
- Matrices `tablas_cotizaciones.xlsx` y `tablas_proveedores.xlsx`.
- Modelo `agora_modelo_extendido.dbml.txt`.
- Scripts SQL existentes en `docs/`, especialmente CIIU, SNIES y unidades de medida.

## 3. Criterios de clasificación

- **Identificado en matriz:** la matriz de migración señala la referencia a Parámetros o instruye crear/mapear el parámetro.
- **Existente / reutilización candidata:** hay antecedentes de un catálogo o scripts en el repositorio que podrían cubrir la referencia.
- **Por validar:** falta confirmar identidad, código, valores, alcance o correspondencia funcional.
- **Pendiente de identificar:** todavía no se ha determinado el catálogo institucional que debe reutilizarse.
- **Fuera del primer flujo / alcance por confirmar:** aparece en el modelo o en funcionalidades relacionadas, pero no se ha confirmado su necesidad en el primer flujo de la Issue #83.

Estas clasificaciones no implican que se deba insertar un catálogo nuevo. La existencia de una llave foránea hacia `parametros.parametro` demuestra la referencia técnica, pero no determina por sí sola el código del catálogo ni sus valores.

## 4. Inventario de referencias paramétricas

La siguiente tabla consolida las doce referencias explícitas del modelo extendido de Cotizaciones hacia `parametros.parametro.id`.

| Referencia del modelo | Origen identificado en matriz | Catálogo o fuente candidata | Estado y observaciones |
|---|---|---|---|
| `hist_mst_solicitud_cotizacion.estado_id` | `objeto_cotizacion.estado_cotizacion` | Estados de solicitud de Cotizaciones | Identificado. `EST_SOL_COT` (#41) es antecedente provisional; validar estados y transiciones con la Issue #34. |
| `hist_mst_solicitud_cotizacion.medio_pago_id` | `objeto_cotizacion.medio_pago` | Catálogo institucional de medios de pago | Identificado. Mantener separado de la condición de pago. Resolver diferencias entre propuestas V1/V2. |
| `hist_mst_solicitud_cotizacion.metodo_seleccion_id` | `objeto_cotizacion.forma_seleccion_id` (`agora.forma_seleccion.id`) | Catálogo de métodos de selección en Parámetros | La matriz propone `parametros.parametro.id` como destino e indica crear tipos de métodos de selección en Parámetros y mapear el ID. La hoja `forma_seleccion` documenta `id`, `nombre`, `estado` y `descripcion`. `MEDIA ARITMÉTICA`, `MEDIA GEOMÉTRICA` y `MENOR PRECIO` son ejemplos, no una lista aprobada. Pendiente confirmar códigos, valores, definición funcional y existencia institucional. |
| `hist_mst_solicitud_cotizacion.tipo_contrato_id` | `objeto_cotizacion.tipo_contrato` | Catálogo institucional de tipos de contrato | Identificado. Issue #41 indica consultar el catálogo existente; falta confirmar identidad y homologación V1/V2. |
| `hist_det_solicitud_cotizacion.tipo_bien_servicio_id` | `item_cotizacion_padre.tipo_necesidad` (`administrativa.tipo_necesidad.id`) | Catálogo `TIP_NEC_COT` de la Issue #41 | La matriz indica crear tipo de bien o servicio y mapear el ID. Define `BIEN` o `SERVICIO` como significado funcional. Se identifica `TIP_NEC_COT` como candidato de reutilización; `BIENES_SERVICIOS` existe en el catálogo anterior, pero no está contemplado para esta referencia de detalle. |
| `hist_det_solicitud_cotizacion.unidad_medida_id` | `item_cotizacion_padre.unidad` | Catálogo institucional de unidades | Identificado. Resolver discrepancia entre `UNIDAD DE COMERCIALIZACIÓN`/`U_COMERCIO` y `UNIDAD DE MEDIDA`/`UNIDAD_MEDIDA`. |
| `forma_pago.tipo_forma_pago_id` | `forma_pago.tipo_condicion` | `TIP_FOR_PAG_COT` — Issue #41 | Correspondencia funcional respaldada por el comentario de `solicitud_cotizacion.tipo_forma_pago_id` en el DDL de Cotizaciones. Pendiente reconciliar la diferencia entre la referencia de la matriz y el modelo físico, y verificar existencia institucional. No crear catálogo duplicado. |
| `hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id` | Referencia de matriz antigua: `relacion_estado_solicitud_modif.estado_solicitud` | Estado histórico pendiente de definición | La matriz propone `parametros.parametro.id` como destino. Issue #18 menciona una estructura de modificaciones del modelo anterior. Swagger documenta `EstadoHistId`, `Justificacion` y `ResponsableTerceroId`, pero en el DDL y los modelos Go revisados de `cotizaciones_crud` no se encontró la tabla ni su implementación. No está demostrada la correspondencia entre la referencia antigua y el modelo vigente, ni el significado de los valores. No asumir catálogo independiente ni equivalencia con `estado_id`. |
| `solicitud_cotizacion_actividad_economica.actividad_economica_id` | `objeto_cotizacion_actividad_cii.subclase` | Catálogo CIIU cuya fuente maestra es Core | La documentación de la Issue #18 identifica Core como fuente según el responsable y `core.ciiu_subclase` como referencia. La correspondencia con `parametros.parametro.id` no está demostrada. No duplicar los 507 registros del script existente. |
| `solicitud_cotizacion_nucleo_basico.nucleo_basico_id` | `objeto_cotizacion_nucleo_basico.nucleo` | Catálogos SNIES | Existe script con 8 tipos y 69 parámetros. Falta confirmar correspondencia con núcleo básico y los códigos requeridos. |
| `decision_solicitante.resultado_id` | `respuesta_cotizacion_solicitant.resultado` | Catálogo de resultados de decisión | La matriz propone `parametros.parametro.id` como destino. Swagger define `DecisionSolicitante.ResultadoId` y su relación con `RelSolicitudCotizacionProveedor`, que contiene la solicitud y el proveedor. `APROBADO`, `RECHAZADO` y `RECOTIZAR` corresponden a resultados de respuesta del proveedor; no está demostrada su equivalencia con la decisión del solicitante. No se encontró implementación Go ni DDL en los repositorios revisados. Valores definitivos y reutilización institucional pendientes. |
| `notificacion.estado_envio_id` | Referencia del modelo extendido | Catálogo de estados de envío de notificación | Identificado en el modelo. Confirmar alcance funcional, código y valores antes de crear scripts. |

## 5. Referencias y funcionalidades adicionales

Las siguientes referencias requieren revisar su alcance funcional y su correspondencia con el primer flujo. No deben convertirse automáticamente en carpetas o scripts de creación.

| Referencia o funcionalidad | Observación |
|---|---|
| Estados de postulación | Issue #34 menciona estados de postulaciones ofertadas. Confirmar si se parametrizan en esta entrega y cuál es su catálogo institucional. |
| Motivos de rechazo de cargue | Issue #41 identifica antecedentes como `TIPO_DATO`, `VALOR_NO_HOMOLOGADO` y `CAMPO_OBLIGATORIO`. Validar contra RF-008 y el flujo vigente. |
| Estado de cargue | Issue #41 registra como hipótesis `PROCESADO`, `PROCESADO_PARCIAL` y `RECHAZADO`. Requiere validación funcional. |
| Clasificación de documentos (`CLAS_REQ_DOC_COT`) | Antecedentes de códigos `OBLIGATORIO` y `COMPLEMENTARIO`. Validar alcance y relación con los requerimientos de documentos. |
| Tipo de documento (`TIP_DOC_COT`) | Issue #41 contiene antecedentes como `ESTUDIOS_PREVIOS`, `ANEXO_TECNICO` y `CDP`. No confundir con catálogos generales de documentos de terceros. |
| Tipo de proceso | Antecedentes funcionales mencionan `COTIZACIÓN` y `ESTUDIO DE MERCADO`, pero no se identifica el campo en la versión DBML revisada. Confirmar modelo y alcance antes de incluirlo. |

## 6. Hallazgos técnicos y funcionales

### 6.1 Consumo de catálogos

Según las decisiones revisadas de la Issue #83:

- El microfrontend consulta directamente los catálogos del servicio `parametros`.
- El MID utiliza las referencias para validar y enriquecer información.
- El MID no tiene como responsabilidad entregar los catálogos al microfrontend ni crear sus parametrizaciones.
- Se conservan los identificadores de las referencias externas.

Por lo tanto, la Issue #86 debe asegurar la disponibilidad y consistencia de los datos paramétricos, sin trasladar a los scripts responsabilidades propias del MID o del microfrontend.

### 6.2 Diferencia entre tipo de necesidad y tipo bien/servicio

El modelo y la matriz presentan dos referencias distintas:

- `tipo_bien_servicio_id` se origina en `item_cotizacion_padre.tipo_necesidad` y tiene instrucción explícita de parametrización.
- `tipo_necesidad_id` se origina en `administrativa.tipo_necesidad`.

La matriz de migración de `item_cotizacion_padre` establece expresamente que `tipo_necesidad` referencia `administrativa.tipo_necesidad.id` y se transforma en `hist_det_solicitud_cotizacion.tipo_bien_servicio_id`, con destino `parametros.parametro.id`. La instrucción funcional es crear el tipo de bien o servicio y mapear su ID; el significado indicado para el detalle es `BIEN` o `SERVICIO`.

El catálogo `TIP_NEC_COT` de la Issue #41 contiene `BIEN`, `SERVICIO` y `BIENES_SERVICIOS`. Los dos primeros coinciden con los valores indicados por la matriz. El tercero no está contemplado para esta referencia de detalle, por lo que no debe asignarse automáticamente a ella. Se recomienda reutilizar el catálogo existente, sujeto a comprobar su disponibilidad institucional y conservar el tercer valor mientras no se determine si tiene otros consumidores.

La referencia `tipo_necesidad_id`, presente en el modelo anterior y asociada a `administrativa.tipo_necesidad`, debe mantenerse diferenciada de `tipo_bien_servicio_id` en el modelo extendido.

### 6.3 Estados de solicitud e historial

La matriz identifica dos orígenes diferentes:

- `estado_id`: `objeto_cotizacion.estado_cotizacion`.
- `estado_hist_id`: `relacion_estado_solicitud_modif.estado_solicitud`.

Ambas referencias apuntan a parámetros, pero esto no demuestra que deban utilizar el mismo catálogo. Se deben contrastar sus valores, transiciones y responsabilidades con la Issue #34 y el CRUD correspondiente.

### 6.4 Forma o condición de pago y medio de pago

`tipo_forma_pago_id` y `medio_pago_id` son referencias diferentes.

La matriz relaciona `tipo_forma_pago_id` con `forma_pago.tipo_condicion`. El DDL de Cotizaciones documenta `solicitud_cotizacion.tipo_forma_pago_id` como referencia lógica a `parametros.tipo_forma_pago`, con significado de contraentrega o pagos parciales. `TIP_FOR_PAG_COT` (#41) es candidato de reutilización por correspondencia funcional. Sigue pendiente reconciliar la diferencia entre la referencia de la matriz y el modelo físico. Los medios de pago deben mantenerse separados.

Las propuestas funcionales V1 y V2 no contienen listas idénticas para medios de pago. No se deben fusionar sin aprobación.

### 6.5 Tipo de contrato

La Issue #41 indica consultar el catálogo institucional existente y confirmar la correspondencia con los valores de los mockups.

Los antecedentes V1 y V2 presentan listas diferentes. Se debe identificar el catálogo existente y acordar la homologación antes de crear registros.

### 6.6 Unidades de medida

Los scripts existentes presentan diferencias:

- El INSERT utiliza el tipo `UNIDAD DE COMERCIALIZACIÓN`, código `U_COMERCIO`.
- El script de verificación consulta `UNIDAD DE MEDIDA`, código `UNIDAD_MEDIDA`, y utiliza un ID de área fijo.

La Issue #41 también contiene la indicación de reutilizar unidades existentes. No ejecutar ni reutilizar automáticamente el INSERT o el ROLLBACK. Primero se debe identificar el catálogo que corresponde a `unidad_medida_id` en el ambiente institucional.

### 6.7 CIIU

La documentación de la Issue #18 (`issue-18-dependencias-y-alcance.md`) identifica a Core como fuente del catálogo de códigos de actividad económica, según lo indicado por el responsable. También identifica la tabla `core.ciiu_subclase` y diferencia la propiedad del catálogo de la asociación entre proveedor y actividad económica.

La documentación complementaria de la Issue #18 señala que el mecanismo o API de consulta está pendiente y que deben precisarse la versión del catálogo y sus equivalencias. También registra 810 códigos sin correspondencia encontrados en pruebas, cuya revisión continúa pendiente.

El modelo extendido de Cotizaciones, por su parte, define `solicitud_cotizacion_actividad_economica.actividad_economica_id` como referencia a `parametros.parametro.id`. La relación entre la fuente maestra Core y el identificador esperado por Cotizaciones no está demostrada con la evidencia disponible.

En `docs/actividades-economicas-ciiu/` existe un INSERT de 507 parámetros (502 clases CIIU Rev. 4 A.C. y 5 códigos propios de la DIAN). Este script no acredita que sus registros sean equivalentes al catálogo maestro de Core ni que constituyan la fuente institucional vigente. No debe ejecutarse ni reutilizarse como fuente definitiva sin validar esa correspondencia.

El CHECK existente filtra principalmente por nombres y no acredita equivalencia con la fuente maestra. El ROLLBACK elimina los parámetros asociados al tipo CIIU sin distinguir registros preexistentes ni comprobar referencias. Por tanto, no constituye una reversión controlada para un ambiente compartido.

**Tratamiento en la Issue #86:** no duplicar el catálogo CIIU. Confirmar el mecanismo de consulta o sincronización Core–Parámetros, la versión, las equivalencias y la cobertura de códigos antes de definir cómo se resolverá la FK `actividad_economica_id`.

### 6.8 SNIES y núcleo básico

Existe un conjunto de scripts en `docs/snies/` que contempla ocho áreas de conocimiento y 69 parámetros.

No está confirmado que esos registros correspondan directamente a los núcleos básicos requeridos por Cotizaciones. Se debe validar la relación funcional y técnica antes de reutilizar o ampliar el catálogo.

### 6.9 Idempotencia y seguridad del rollback

Los scripts de referencia del repositorio ofrecen antecedentes útiles, pero deben revisarse individualmente.

Los nuevos INSERT deben evitar duplicados y detectar conflictos entre códigos, nombres y tipos de parámetro. La idempotencia no debe limitarse a omitir silenciosamente registros que tengan coincidencias parciales.

Los ROLLBACK deben identificar y limitar la eliminación a los registros creados por la migración correspondiente. No deben eliminar catálogos o parámetros preexistentes ni depender de identificadores numéricos fijos de otro ambiente.

## 7. Pendientes de validación

1. Confirmar los estados de solicitud y su correspondencia con los diagramas y transiciones de la Issue #34.
2. Identificar y validar por separado los estados del historial (`estado_hist_id`).
3. Verificar en el ambiente institucional la disponibilidad de `TIP_NEC_COT` y confirmar el mapeo de `BIEN` y `SERVICIO` hacia `tipo_bien_servicio_id`; no asignar `BIENES_SERVICIOS` a esta referencia sin validación funcional.
4. Determinar el uso vigente de `tipo_necesidad_id` y su relación con el campo de detalle.
5. Resolver la identidad del catálogo de unidades de medida.
6. Reconciliar la referencia `forma_pago.tipo_forma_pago_id` de la matriz con `solicitud_cotizacion.tipo_forma_pago_id` del DDL de Cotizaciones; verificar la existencia institucional y los valores de `TIP_FOR_PAG_COT`.
7. Identificar el catálogo institucional de medios de pago y acordar sus valores.
8. Identificar el catálogo institucional de tipos de contrato y homologar las propuestas V1/V2.
9. Confirmar los métodos de selección que requiere Cotizaciones.
10. Confirmar los resultados de decisión y sus reglas funcionales.
11. Precisar el mecanismo/API de consulta del catálogo CIIU en Core, su versión y equivalencias con Parámetros; revisar los 810 códigos sin correspondencia reportados en las pruebas y demostrar la cobertura requerida por Cotizaciones.
12. Confirmar la correspondencia entre SNIES, núcleo básico y `nucleo_basico_id`.
13. Determinar qué referencias pertenecen al primer flujo de la Issue #83 y cuáles a historias posteriores.
14. Consultar los datos del ambiente institucional para evitar duplicados y no depender de identificadores fijos.

## 8. Organización y próximos pasos técnicos

La documentación y los scripts de esta issue deben organizarse con el siguiente criterio:

- Una carpeta independiente por cada tabla o catálogo paramétrico que efectivamente requiera scripts en esta entrega.
- Cada carpeta debe contener tres archivos: `INSERT`, `ROLLBACK` y `VERIFICATION`.
- Los catálogos institucionales que deban reutilizarse se documentarán como tales; no se crearán carpetas de inserción para duplicarlos.
- Las referencias pendientes de validación no se tratarán como catálogos aprobados ni recibirán datos provisionales.

Secuencia de trabajo:

1. Completar las validaciones funcionales y la identificación de catálogos institucionales.
2. Clasificar cada referencia como reutilización, ajuste o creación.
3. Crear la estructura de carpetas por catálogo confirmado.
4. Elaborar INSERT idempotentes, ROLLBACK controlados y VERIFICATION para cada catálogo que corresponda.
5. Probar la primera y segunda ejecución en un ambiente controlado.
6. Comprobar que no existan duplicados, conflictos ni dependencias de IDs fijos.
7. Documentar resultados y evidencias.
8. Preparar la revisión y el Pull Request para entrega.

## 9. Restricciones

- No utilizar identificadores numéricos fijos provenientes de otro ambiente.
- No insertar valores provisionales como si estuvieran aprobados.
- No duplicar catálogos institucionales existentes.
- No asumir que dos referencias del modelo comparten catálogo por tener nombres o valores similares.
- No ejecutar rollback sobre datos institucionales sin identificar previamente los registros creados por la migración.
- No modificar scripts existentes de otras funcionalidades sin validar su impacto.
- No considerar una referencia técnica a `parametros.parametro` como aprobación de sus códigos o valores funcionales.

## 10. Verificación del modelo extendido y del reporte de migración

Se contrastó el inventario con `output/agora_modelo_extendido.dbml` y `results.txt`, generados a partir de las matrices `tablas_cotizaciones.xlsx` y `tablas_proveedores.xlsx` incluidas en el paquete de análisis.

### 10.1 Referencias explícitas de Cotizaciones a `parametros.parametro`

El modelo extendido declara las siguientes doce relaciones FK desde Cotizaciones hacia `parametros.parametro.id`:

| Tabla y campo de Cotizaciones | Referencia funcional identificada | Observación |
|---|---|---|
| `hist_mst_solicitud_cotizacion.estado_id` | Estado de solicitud | No equiparar automáticamente con el estado del historial. |
| `hist_mst_solicitud_cotizacion.medio_pago_id` | Medio de pago | Catálogo distinto de la condición/forma de pago. |
| `hist_mst_solicitud_cotizacion.metodo_seleccion_id` | Método de selección | La matriz propone `parametros.parametro.id` como destino y crear tipos de métodos de selección en Parámetros. Los tres nombres identificados son ejemplos; falta aprobación de la lista definitiva. |
| `hist_mst_solicitud_cotizacion.tipo_contrato_id` | Tipo de contrato | Contrastar con el catálogo institucional y las propuestas V1/V2. |
| `hist_det_solicitud_cotizacion.tipo_bien_servicio_id` | Tipo de bien/servicio | La matriz lo relaciona con `item_cotizacion_padre.tipo_necesidad`. |
| `hist_det_solicitud_cotizacion.unidad_medida_id` | Unidad de medida | Resolver la discrepancia con el catálogo/script existente antes de insertar. |
| `forma_pago.tipo_forma_pago_id` | Condición o forma de pago | El origen de matriz es `forma_pago.tipo_condicion`; no confundir con medio de pago. |
| `hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id` | Estado del historial | Swagger documenta el recurso y sus atributos históricos; los valores y la reutilización del catálogo de estados de solicitud siguen pendientes de validación. |
| `solicitud_cotizacion_actividad_economica.actividad_economica_id` | Actividad económica | CIIU es candidato a reutilización; no duplicar el catálogo. |
| `solicitud_cotizacion_nucleo_basico.nucleo_basico_id` | Núcleo básico | SNIES es candidato, pero la equivalencia debe confirmarse. |
| `decision_solicitante.resultado_id` | Resultado de decisión | Existe evidencia contractual en Swagger, pero no implementación Go ni DDL localizados. No equiparar los resultados de respuesta del proveedor con los de decisión. Valores y catálogo institucional pendientes de confirmación. |
| `notificacion.estado_envio_id` | Estado de envío de notificación | La FK existe en el modelo; alcance funcional de esta entrega por confirmar. |

La FK confirma el destino técnico (`parametros.parametro.id`), pero no acredita por sí sola el código del tipo de parámetro, los registros requeridos ni sus valores funcionales. No deben generarse INSERT a partir únicamente de estas relaciones.

### 10.2 Observaciones de las matrices

- Las hojas `tipo_condicion`, `estado_cotizacion` y `forma_seleccion` contienen estructura, pero no una lista de registros funcionales para insertar.
- La matriz relaciona `tipo_condicion` con `forma_pago.tipo_forma_pago_id`. El DDL de Cotizaciones respalda funcionalmente `TIP_FOR_PAG_COT` para contraentrega y pagos parciales; queda pendiente reconciliar las referencias y verificar su disponibilidad institucional.
- `estado_cotizacion` se relaciona con `hist_mst_solicitud_cotizacion.estado_id`; no compartir catálogo con `estado_hist_id` sin decisión funcional.
- `forma_seleccion` se relaciona con `metodo_seleccion_id`. La matriz propone migrar la referencia hacia `parametros.parametro.id` y crear tipos de métodos de selección en Parámetros, mapeando los identificadores. La hoja documenta la estructura histórica (`id`, `nombre`, `estado`, `descripcion`), pero no contiene registros funcionales. `MEDIA ARITMÉTICA`, `MEDIA GEOMÉTRICA` y `MENOR PRECIO` aparecen como ejemplos, no como catálogo aprobado. La búsqueda textual en `parametros_crud` no encontró una definición del catálogo; esto no demuestra su ausencia en la base institucional.
- `item_cotizacion_padre.tipo_necesidad` se mapea a `tipo_bien_servicio_id`; no se debe inferir un segundo campo `tipo_necesidad_id` en el modelo nuevo a partir de esa fila.
- `medio_pago`, `tipo_contrato`, `resultado` y `estado_hist` tienen instrucciones de crear/mapear o referencias a Parámetros, pero los valores definitivos deben validarse con las fuentes funcionales e institucionales.

### 10.3 Resultado del parser de las matrices

El reporte `results.txt` registra:

- 49 hojas analizadas; 30 con estructura de migración.
- 252 filas con destino: 245 válidas y 7 fallidas.
- 36 tablas generadas y una tabla placeholder.
- 210 campos generados; 35 duplicados fusionados.
- 76 referencias generadas.
- 5 filas pendientes sin `Destino Modelo Nuevo`.

Las siete filas fallidas son:

| Archivo / hoja / fila | Campo o destino | Motivo reportado |
|---|---|---|
| `tablas_cotizaciones.xlsx!modificacion_item!R7` | `//cotizaciones.solicitud_modificacion_detalle.solicitud_item_id` | Destino no reconocido como ruta `esquema.tabla.campo`. |
| `tablas_cotizaciones.xlsx!objeto_cotizacion!R20` | `//cotizaciones.anexo_objeto.id` | Destino no reconocido como ruta `esquema.tabla.campo`. |
| `tablas_cotizaciones.xlsx!objeto_cotizacion!R21` | `//cotizaciones.cotizacion.proveedor_convocado_id` | Destino no reconocido como ruta `esquema.tabla.campo`. |
| `tablas_proveedores.xlsx!informacion_proveedor!R12` | `puntaje_evaluacion` | Destino marcado `EN PAUSA`. |
| `tablas_proveedores.xlsx!informacion_proveedor!R13` | `clasificacion_evaluacion` | Destino marcado `EN PAUSA`. |
| `tablas_proveedores.xlsx!informacion_proveedor!R23` | `regimen_contributivo` | Marcado `NO SE USA; NO MIGRAR`. |
| `tablas_proveedores.xlsx!informacion_persona_juridica!R21` | `genero` | Marcado `SOLO TIENE NO APLICA NO SE MIGRA`. |

Adicionalmente, hay cinco filas pendientes en `tablas_proveedores.xlsx!parametro_estandar` y hojas sin columna `Destino Modelo Nuevo`, entre ellas `estado_solicitud_modificacion`, `resultado_cotizacion`, `codigo_validacion` y `relacion_item_solicitud_modific`. El reporte también crea un placeholder para `kronos.unidad_ejecutora`, referenciado por `cotizaciones.hist_mst_solicitud_cotizacion.unidad_ejecutora_id`; no es una referencia a `parametros.parametro`.

Estos resultados son advertencias de calidad/completitud de la matriz y del modelo generado. No se deben convertir automáticamente en nuevos catálogos de esta issue.

## 11. Estado de los scripts de esta rama

La rama contiene siete paquetes bajo `migrations/parametrics/`, cada uno con cuatro archivos (`01_insert.sql`, `02_rollback.sql`, `03_verification.sql` y `README.md`), para un total de 28 archivos.

La reorganización de la estructura trasladó los siete paquetes a `migrations/parametrics/`. Además, se actualizaron los nombres `tipo-bien-servicio` a `tipo-necesidad` y `estados-solicitud` a `estado-solicitud-cotizacion`. Los otros cinco paquetes conservaron sus nombres.

La revisión de su contenido identifica:

- `tipo-necesidad` (anteriormente `tipo-bien-servicio`): scripts de inserción, rollback y verificación implementados. Cuenta con pruebas locales documentadas de primera ejecución, segunda ejecución y rollback.
- `estado-solicitud-cotizacion` (anteriormente `estados-solicitud`): scripts de inserción, rollback y verificación implementados. Cuenta con pruebas locales documentadas de primera ejecución, segunda ejecución, verificación y rollback.
- `condicion-pago`: inserción y rollback documentados como no aplicables para evitar duplicar el catálogo de la Issue #41; incluye verificación de solo lectura. Se ejecutaron siete controles en una base local, en un escenario donde el catálogo no estaba presente.
- `estados-historial-solicitud`, `medio-pago`, `metodo-seleccion` y `resultado-decision`: conservan archivos SQL como plantillas pendientes de definiciones funcionales y técnicas confirmadas.

Las pruebas realizadas corresponden exclusivamente a escenarios locales. No acreditan disponibilidad ni validación en ambientes institucionales. Los valores propuestos para `estado-solicitud-cotizacion` continúan pendientes de aprobación funcional.

Por tanto, la existencia de scripts no implica que todos los criterios de aceptación estén cumplidos. Los cuatro paquetes pendientes no deben completarse mediante códigos, IDs o valores inferidos. Se requiere confirmar por catálogo su código institucional, valores funcionales, tipo y área de parámetro, así como la estrategia segura para identificar los registros creados por cada migración.

## 12. Clasificación de cierre técnico

| Referencia | Tratamiento recomendado en esta issue | Condición para avanzar |
|---|---|---|
| Actividad económica CIIU | Integración Core–Parámetros pendiente de definición | Core (`core.ciiu_subclase`) está identificado como fuente maestra según la documentación de la Issue #18. Precisar API/mecanismo, versión y equivalencias; revisar los 810 códigos sin correspondencia. No duplicar los 507 registros del script local ni ejecutar su rollback. |
| Núcleo básico | Reutilización candidata / por validar | Confirmar que el catálogo SNIES existente corresponde exactamente a `nucleo_basico_id`. |
| Unidad de medida | Por validar | Resolver discrepancia entre `UNIDAD DE COMERCIALIZACIÓN`/`U_COMERCIO` y `UNIDAD DE MEDIDA`/`UNIDAD_MEDIDA`; no reutilizar ni ejecutar el script inconsistente. |
| Estado de solicitud | Por validar | Aprobar catálogo y transiciones funcionales. |
| Estado de historial | Por validar | Definir independientemente del estado de solicitud. |
| Tipo bien/servicio | Reutilización candidata: `TIP_NEC_COT` (#41) | Confirmar disponibilidad institucional y correspondencia de `BIEN` y `SERVICIO` con `tipo_bien_servicio_id`; no asignar automáticamente `BIENES_SERVICIOS`. |
| Condición/forma de pago | Por validar | Confirmar denominación y valores; mantener separado de medio de pago. |
| Medio de pago | Por validar | Resolver catálogo institucional y diferencias V1/V2. |
| Método de selección | Por validar | Aprobar lista definitiva; los ejemplos de matriz no bastan. |
| Tipo de contrato | Por validar | Identificar catálogo institucional y homologación aprobada. |
| Resultado de decisión | Por validar | Aprobar valores y reglas funcionales. |
| Estado de envío de notificación | Alcance por confirmar | Confirmar si pertenece a esta entrega o a una historia posterior. |

**Conclusión:** el análisis de modelo y matrices permite identificar doce referencias técnicas de Cotizaciones a `parametros.parametro`, pero no aporta por sí solo los códigos y valores necesarios para construir INSERT seguros. De las siete carpetas SQL actuales, `tipo-necesidad` y `estado-solicitud-cotizacion` contienen operaciones SQL; las otras cinco permanecen como plantillas sin implementación. La existencia de operaciones no acredita por sí sola aprobación funcional ni ejecución satisfactoria de todos los criterios de aceptación. La issue no puede declararse técnicamente terminada ni sus criterios de ejecución/idempotencia marcados como cumplidos hasta implementar y probar los scripts con definiciones funcionales confirmadas.

## 13. Revisión técnica de los paquetes operativos

El 9 de diciembre de 2026 se realizó una revisión estática de los tres scripts SQL de los paquetes `tipo-bien-servicio` y `estados-solicitud`. Esta revisión no implicó ejecutar sentencias en PostgreSQL.

### 13.1 Inserción e idempotencia

Los dos INSERT siguen una estructura equivalente:

- Validan preventivamente la identidad del área `Gestión de Cotizaciones`, código `COTIZACIONES`.
- Validan la identidad del tipo de parámetro mediante nombre y código.
- Insertan el área y el tipo cuando no existen.
- Insertan los valores esperados mediante condiciones `NOT EXISTS`.

Las validaciones preventivas del área y del tipo detectan colisiones entre nombre y código y duplicidades preexistentes.

La revisión posterior confirmó que ambos INSERT incorporan validaciones preventivas de identidad para los valores del catálogo. Estas validaciones detectan coincidencias parciales por código o nombre y duplicidades, y generan excepciones ante conflictos.

Después de las pruebas locales documentadas se incorporaron tres ajustes adicionales en los INSERT para exigir la identidad del área `Gestión de Cotizaciones` mediante su nombre y el código `COTIZACIONES`: uno en `estado-solicitud-cotizacion` y dos en `tipo-necesidad`. Estos cambios son posteriores a las pruebas descritas; por tanto, deben repetirse las pruebas PostgreSQL de primera ejecución, segunda ejecución, verificación y rollback que correspondan antes de considerar validadas las versiones actuales.

La inserción final conserva condiciones `NOT EXISTS` para evitar insertar valores ya existentes con identidad coincidente.

La ausencia de restricciones `UNIQUE` en la migración de esquema revisada implica que estas comprobaciones no garantizan por sí solas protección frente a ejecuciones concurrentes. Esta limitación permanece abierta.

### 13.2 Trazabilidad y rollback

Los dos rollback utilizan estrategias diferentes:

- `tipo-bien-servicio`: identifica los registros mediante códigos y la marca `[Semilla: issue #41]`. Comprueba dependencias de `parametro_periodo` y parámetros hijos antes de eliminar los valores. También intenta eliminar el tipo y el área cuando quedan vacíos. No incorpora las validaciones preventivas de identidad y trazabilidad implementadas en el rollback de estados.
- `estados-solicitud`: valida la identidad del área y del tipo, comprueba duplicidades, exige la marca literal `[Semilla: issue #86 - EST_SOL_COT]` en el tipo y en cada parámetro, y comprueba dependencias antes de eliminar. No elimina el área compartida.

Las marcas permiten reconocer registros que contienen determinado texto, pero no demuestran que hayan sido creados por la ejecución que se pretende revertir. El patrón `LIKE '%[Semilla: issue #41]%'` utilizado en `tipo-bien-servicio` busca esa secuencia de texto; en PostgreSQL, los corchetes no son comodines de `LIKE`. Los comodines aplicables en este patrón son `%`, que permite contenido antes y después de la marca.

Los modelos Go de `AreaTipo`, `TipoParametro` y `Parametro` revisados no muestran campos específicos de procedencia o identificación de la migración. La estructura de tablas inspeccionada tampoco mostró dichos campos.

**Riesgo:** un registro preexistente que coincida en identidad y marca podría ser eliminado. Las comprobaciones de dependencias reducen riesgos de integridad, pero no acreditan la propiedad de los registros.

**Ajuste requerido:** definir una estrategia de trazabilidad verificable, revisar el rollback de `tipo-bien-servicio` y no ejecutar ninguno de los dos rollback en ambientes institucionales o compartidos hasta resolver la procedencia de los registros.

### 13.3 Verificación de los catálogos

Los scripts de verificación tienen alcances diferentes:

**`tipo-bien-servicio`:**
1. Lista los parámetros encontrados con código, nombre, orden y estado activo.
2. Compara los tres códigos esperados, sus nombres, orden y estado.
3. Cuenta los registros del tipo de parámetro.
4. Detecta duplicados por código y nombre.
5. Comprueba la cantidad de tipos encontrados.

Limitaciones identificadas: no detecta expresamente parámetros adicionales no contemplados en los tres valores esperados, no compara las descripciones completas, no valida explícitamente la unicidad del área ni comprueba `parametro_padre_id`.

**`estados-solicitud`:**
1. Comprueba la identidad y cantidad de áreas y tipos.
2. Lista los nueve parámetros propuestos y comprueba su marca.
3. Compara individualmente código, nombre, orden, estado activo y marca.
4. Cuenta los valores esperados.
5. Identifica parámetros adicionales.
6. Detecta duplicados por código o nombre.

Limitaciones identificadas: no compara las descripciones completas ni comprueba explícitamente `parametro_padre_id`.

**Ajuste requerido:** ampliar prioritariamente la verificación de `tipo-bien-servicio` y completar los controles pendientes de ambos paquetes sobre descripciones y relaciones jerárquicas. Las verificaciones estáticas no sustituyen las pruebas de ejecución en base de datos.

### 13.4 Longitud de las descripciones

Se comprobó mediante análisis estático la longitud de las descripciones con sus respectivos sufijos de semilla.

- `tipo-bien-servicio`: máximo de 62 caracteres.
- `estados-solicitud`: máximo de 96 caracteres.
- `CANCELADA`: 94 caracteres.

Los valores revisados respetan el límite de `varchar(100)`. La descripción de `CANCELADA` fue ajustada durante la revisión de la Issue #86 y ya no alcanza el límite máximo.

Los estados de solicitud continúan siendo propuestas pendientes de aprobación funcional. Las referencias a hipótesis de la Issue #32 no deben interpretarse como reglas aprobadas.

### 13.5 Fuentes y referencias de los catálogos

- `TIP_NEC_COT`: el encabezado identifica como fuentes el modelo refinado de la Issue #73 y los antecedentes del catálogo de la Issue #41.
- `EST_SOL_COT`: el encabezado identifica la Issue #32 y los diagramas de estado de la Issue #34. Sus valores siguen pendientes de aprobación funcional.

Los comentarios internos que mencionan la Issue #41 describen antecedentes de implementación y no sustituyen la identificación de la fuente funcional de cada catálogo.

### 13.6 Estado de la revisión estática y pruebas locales

| Paquete | INSERT | ROLLBACK | VERIFICATION |
|---|---|---|---|
| `tipo-bien-servicio` | Revisado y probado localmente; segunda ejecución sin duplicados | Probado localmente; eliminó los dos parámetros incorporados y preservó registros preexistentes | Revisado y probado en el escenario local; persisten observaciones sobre parámetros adicionales, descripciones y relaciones |
| `estados-solicitud` | Revisado y probado localmente; primera ejecución creó el tipo y nueve parámetros, segunda ejecución sin duplicados | Probado dentro de transacción; eliminó los registros incorporados y preservó el área compartida | Revisado y probado localmente; detecta faltantes, adicionales y duplicados. Persisten controles pendientes sobre descripciones y relaciones |
| `condicion-pago` | No aplica: no se crea un catálogo que debe reutilizarse desde la Issue #41 | No aplica: no se debe revertir desde este paquete el catálogo de la Issue #41 | Siete controles de solo lectura ejecutados localmente en escenario de catálogo ausente |
| `estados-historial-solicitud` | Plantilla pendiente de definición | Plantilla pendiente de definición | Plantilla pendiente de definición |
| `medio-pago` | Plantilla pendiente de definición | Plantilla pendiente de definición | Plantilla pendiente de definición |
| `metodo-seleccion` | Plantilla pendiente de definición | Plantilla pendiente de definición | Plantilla pendiente de definición |
| `resultado-decision` | Plantilla pendiente de definición | Plantilla pendiente de definición | Plantilla pendiente de definición |

Las pruebas corresponden exclusivamente a la base local `parametros_issue41_test`; no acreditan ejecución ni disponibilidad en ambientes institucionales. En `estados-solicitud`, los nueve valores continúan pendientes de aprobación funcional. En `condicion-pago`, la verificación ejecutada corresponde al escenario en el que el catálogo y sus valores esperados no estaban presentes.

Las observaciones de la revisión estática siguen vigentes: las marcas de descripción utilizadas por algunos scripts no demuestran por sí solas la procedencia de los registros; además, deben completarse controles de identidad, descripciones y relaciones jerárquicas donde se señalaron.

### 13.7 Pendientes técnicos derivados

1. Definir una estrategia de trazabilidad verificable para identificar los registros creados por cada migración; una marca en la descripción no constituye prueba suficiente de propiedad.
2. Revisar el rollback de `tipo-bien-servicio`, especialmente la validación de identidad y procedencia, las comprobaciones preventivas y la protección del área compartida.
3. Ampliar la verificación de `tipo-bien-servicio` para detectar parámetros adicionales y completar los controles de descripciones, área y relaciones jerárquicas.
4. Completar en los paquetes operativos las verificaciones de descripciones y `parametro_padre_id` que permanecen pendientes.
5. Confirmar funcionalmente los nueve estados propuestos para `estados-solicitud` antes de tratarlos como catálogo definitivo.
6. Definir y aprobar los valores funcionales y códigos institucionales de los cuatro paquetes que continúan como plantillas.
7. Confirmar en un ambiente institucional la disponibilidad de los catálogos que se propone reutilizar, sin asumir que los resultados de las bases locales son equivalentes.
8. Evaluar la protección frente a ejecuciones concurrentes, dado que el esquema revisado no garantiza unicidad por nombre o código.

## 14. Revisión del esquema y modelos de Parámetros CRUD

**Fecha de revisión:** 2026-12-09.

Se revisó la migración inicial `parametros_crud/database/scripts/20211220_191816_initial_from_sql.up.sql`, los modelos Go `area_tipo.go`, `tipo_parametro.go` y `parametro.go`, y las declaraciones de índices y restricciones presentes en `parametros_crud/database/`.

### 14.1. Restricciones de base de datos

En la migración SQL disponible (`20211220_191816_initial_from_sql.up.sql`) y en los archivos inspeccionados de `parametros_crud/database/` no se identificaron índices únicos ni restricciones `UNIQUE` para los campos `nombre` o `codigo_abreviacion` de las tablas:

- `parametros.area_tipo`
- `parametros.tipo_parametro`
- `parametros.parametro`

El directorio revisado contiene la migración inicial `20211220_191816_initial_from_sql.up.sql` y su archivo de migración Go asociado; la búsqueda de declaraciones `UNIQUE`, `CREATE UNIQUE INDEX` y restricciones únicas no produjo coincidencias. Las tablas tienen claves primarias sobre `id` y relaciones mediante claves foráneas. Por tanto, los archivos de esquema disponibles no garantizan la unicidad de las áreas, tipos o parámetros por nombre o código. Esta conclusión no sustituye una consulta al esquema de los ambientes desplegados.

### 14.2. Relaciones y comportamiento de eliminación

La migración define relaciones entre:

- `tipo_parametro.area_tipo_id` y `area_tipo.id`.
- `parametro.tipo_parametro_id` y `tipo_parametro.id`.
- `parametro.parametro_padre_id` y `parametro.id`.
- `parametro_periodo.parametro_id` y `parametro.id`.
- `parametro_periodo.periodo_id` y `periodo.id`.

Se identificó una inconsistencia en las acciones de eliminación: las columnas `area_tipo_id`, `tipo_parametro_id`, `parametro_periodo.parametro_id` y `parametro_periodo.periodo_id` están declaradas `NOT NULL`, mientras que sus respectivas claves foráneas utilizan `ON DELETE SET NULL`. La eliminación de un registro padre podría fallar al intentar asignar `NULL` a una columna obligatoria.

La relación `parametro_padre_id` sí admite valores nulos, por lo que su acción `ON DELETE SET NULL` no presenta esa misma contradicción de definición.

### 14.3. Revisión de modelos Go

Los modelos `AreaTipo`, `TipoParametro` y `Parametro` representan los campos de identificación mediante `Nombre` y `CodigoAbreviacion`. En las estructuras inspeccionadas no se encontraron etiquetas ORM de unicidad para esos campos.

Los métodos `AddAreaTipo`, `AddTipoParametro` y `AddParametro` crean un ORM y ejecutan directamente `o.Insert(m)`. En esos métodos no se observan validaciones previas de duplicidad. Tampoco se identifican campos destinados a registrar la procedencia de una semilla en las estructuras revisadas.

### 14.4. Implicaciones para los scripts de Issue #86

Los scripts deberán:

1. Validar conjuntamente código y nombre para áreas, tipos y parámetros.
2. Reutilizar un registro únicamente cuando su identidad coincida completamente y no existan coincidencias múltiples.
3. Detener la ejecución ante coincidencias parciales o conflictos de identidad, en lugar de omitirlos silenciosamente.
4. Resolver las relaciones mediante consultas por identidad funcional, sin asumir IDs fijos de otros ambientes.
5. No considerar una marca escrita en la descripción como prueba suficiente de propiedad para ejecutar un rollback.
6. Ampliar las verificaciones para detectar registros adicionales, diferencias de descripción, orden, estado y relaciones jerárquicas.

Las comprobaciones `NOT EXISTS` no garantizan por sí solas la protección ante ejecuciones concurrentes. La solución integral de concurrencia requeriría evaluar restricciones o mecanismos transaccionales adicionales.

**Alcance de la revisión:** estos hallazgos corresponden a los archivos y modelos inspeccionados. No constituyen una consulta directa a todos los ambientes de base de datos ni permiten asegurar que no existan restricciones adicionales aplicadas fuera de los archivos revisados.
