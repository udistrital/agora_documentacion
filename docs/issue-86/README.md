# Issue #86 — Catálogos paramétricos de Cotizaciones

## 1. Objetivo

Consolidar y preparar los scripts SQL de los catálogos paramétricos requeridos por el módulo de Cotizaciones, tomando como referencia el modelo extendido, las matrices de migración y los catálogos existentes en la documentación.

El trabajo contempla la identificación de catálogos reutilizables, la documentación de correspondencias, la preparación de scripts idempotentes, su verificación y la reversión controlada cuando exista información funcional e institucional suficiente.

## 2. Fuentes de información

Se utilizaron como fuentes de análisis:

- Modelo extendido generado en la Issue #73.
- Matrices `tablas_cotizaciones.xlsx` y `tablas_proveedores.xlsx`.
- Reporte de procesamiento `results.txt`.
- Documentación y scripts SQL existentes en el repositorio.
- Antecedentes documentales de la Issue #41.
- Observaciones relacionadas con catálogos institucionales y su reutilización.

La existencia de una relación FK hacia `parametros.parametro.id` identifica el destino técnico, pero no demuestra por sí sola el código institucional, los valores funcionales ni la necesidad de crear un catálogo nuevo.

## 3. Referencias paramétricas identificadas

El modelo extendido identifica doce referencias desde Cotizaciones hacia `parametros.parametro.id`:

| Referencia | Campo de destino | Estado del análisis |
|---|---|---|
| Estado de solicitud | `hist_mst_solicitud_cotizacion.estado_id` | Catálogo identificado; valores sujetos a validación. |
| Medio de pago | `hist_mst_solicitud_cotizacion.medio_pago_id` | Fuente y valores institucionales pendientes de confirmar. |
| Método de selección | `hist_mst_solicitud_cotizacion.metodo_seleccion_id` | Ejemplos identificados; no existe lista definitiva aprobada. |
| Tipo de contrato | `hist_mst_solicitud_cotizacion.tipo_contrato_id` | Contrastar con catálogo institucional y propuestas V1/V2. |
| Tipo de bien/servicio | `hist_det_solicitud_cotizacion.tipo_bien_servicio_id` | Candidato de reutilización identificado. |
| Unidad de medida | `hist_det_solicitud_cotizacion.unidad_medida_id` | Resolver discrepancia con catálogo existente. |
| Condición o forma de pago | `forma_pago.tipo_forma_pago_id` | Valores y denominación institucional pendientes. |
| Estado del historial | `hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id` | Referencia documentada en Swagger. Definición física, origen, valores y correspondencia con el modelo vigente pendientes de confirmar. No asumir catálogo independiente ni equivalencia con `estado_id`. |
| Actividad económica | `solicitud_cotizacion_actividad_economica.actividad_economica_id` | CIIU identificado como candidato de reutilización. |
| Núcleo básico | `solicitud_cotizacion_nucleo_basico.nucleo_basico_id` | SNIES identificado como candidato; equivalencia pendiente. |
| Resultado de decisión | `decision_solicitante.resultado_id` | Ejemplos identificados; valores definitivos pendientes. |
| Estado de envío | `notificacion.estado_envio_id` | Alcance funcional y valores por confirmar. |

El detalle de las correspondencias y observaciones se encuentra en `inventario-parametricas-cotizaciones.md`.

## 4. Paquetes SQL incorporados

### 4.1 Tipo de bien o servicio

Directorio: `migrations/cotizaciones/tipo-bien-servicio/`

Archivos:
- `01_insert.sql`
- `02_rollback.sql`
- `03_verification.sql`
- `README.md`

Se identificó `TIP_NEC_COT`, procedente de la Issue #41, como candidato de reutilización para `tipo_bien_servicio_id`.

Se conservaron los valores originales:
- `BIEN`
- `SERVICIO`
- `BIENES_SERVICIOS`

La correspondencia de detalle utiliza `BIEN` y `SERVICIO`. El tercer valor se conserva en el catálogo y no se asigna automáticamente a dicha referencia.

**Evidencia:** se documentó un ciclo local de inserción, verificación, segunda ejecución y rollback en `parametros_issue41_test`. La segunda ejecución no insertó duplicados. La prueba no acredita disponibilidad ni equivalencia en el ambiente institucional.

### 4.2 Estados de solicitud

Directorio: `migrations/cotizaciones/estados-solicitud/`

Archivos:
- `01_insert.sql`
- `02_rollback.sql`
- `03_verification.sql`

Se tomaron como base los scripts de la Issue #41 y se adaptaron para la Issue #86. La revisión estática incorporó validaciones preventivas de identidad y duplicidad, marcas de semilla, comprobaciones de dependencias en el rollback y ajustes en las descripciones para respetar el límite de varchar(100). Las marcas y comprobaciones no demuestran por sí solas la procedencia de los registros.

Los nueve estados documentados son:
`BORRADOR`, `PUBLICADA`, `ABIERTA`, `CERRADA`, `EN_EVALUACION`, `SELECCIONADA`, `VALIDADA`, `DESIERTA` y `CANCELADA`.

Estos valores tienen carácter propuesto y están pendientes de aprobación funcional. Los tres scripts se derivan de las fuentes originales de la Issue #41 y fueron ajustados durante la revisión de la Issue #86.

**Evidencia:** revisión estática y prueba transaccional local en `parametros_issue41_test`. La primera ejecución insertó un tipo y nueve parámetros; la segunda no insertó registros adicionales. La verificación confirmó los nueve valores. El rollback eliminó los nueve parámetros y el tipo creado. Un `ROLLBACK` externo confirmó que no quedaron cambios persistidos. La aprobación funcional e institucional continúa pendiente.

## 5. Catálogos pendientes de definición o validación

### 5.1 Método de selección

Directorio: `migrations/cotizaciones/metodo-seleccion/`

Se identificó la relación entre `forma_seleccion` y `metodo_seleccion_id`.

La matriz presenta como ejemplos:
- MEDIA ARITMÉTICA.
- MEDIA GEOMÉTRICA.
- MENOR PRECIO.

No constituyen una lista definitiva aprobada. No se implementa una inserción de valores hasta confirmar el catálogo, sus códigos y su correspondencia institucional.

### 5.2 Condición o forma de pago

Directorio: `migrations/cotizaciones/condicion-pago/`

La matriz relaciona `tipo_condicion` con `forma_pago.tipo_forma_pago_id`. `TIP_FOR_PAG_COT`, documentado en la Issue #41, es candidato de reutilización para contraentrega y pagos parciales. No se debe confundir este catálogo con el medio de pago ni crear una parametrización duplicada.

El paquete declara `01_insert.sql` y `02_rollback.sql` como NO APLICA. Su `03_verification.sql` contiene siete controles de solo lectura. Se ejecutó localmente en `parametros_issue41_test`: el área fue encontrada, pero el tipo y sus parámetros estaban ausentes. La ejecución terminó sin errores y no modificó información. La disponibilidad institucional y el escenario de catálogo existente siguen pendientes.

### 5.3 Medio de pago

Directorio: `migrations/cotizaciones/medio-pago/`

Se identifica como una referencia independiente de la condición de pago. Debe verificarse la fuente institucional y la correspondencia con `core.medio_pago`, antes de definir códigos o registros.

### 5.4 Otros catálogos

Los directorios `migrations/cotizaciones/estados-historial-solicitud/` y `migrations/cotizaciones/resultado-decision/` requieren validación de sus valores funcionales y correspondencias institucionales antes de implementar inserciones definitivas.

La reutilización de CIIU, tipo de contrato, unidad de medida y Núcleo Básico también requiere verificar la equivalencia de los catálogos existentes.

## 6. Criterios técnicos para los scripts

Los scripts que se incorporen deberán cumplir las siguientes condiciones:

- No depender de identificadores numéricos fijos de otros ambientes.
- Evitar duplicados mediante criterios funcionales de identificación.
- Mantener la integridad referencial.
- Verificar los registros esperados y su estado.
- Revertir únicamente registros atribuibles a la semilla del script.
- No eliminar registros preexistentes ni registros referenciados.
- Documentar claramente los supuestos y las limitaciones de cada prueba.

No se deben ejecutar scripts de inserción con valores funcionales no aprobados ni realizar rollback en ambientes compartidos sin revisar previamente sus dependencias.

## 7. Estado de validaciones

| Actividad | Estado |
|---|---|
| Consolidación del inventario paramétrico | Realizada y documentada. |
| Contraste con el modelo extendido | Realizado: doce referencias identificadas. |
| Incorporación de tipo bien/servicio | Realizada. |
| Pruebas locales de tipo bien/servicio | Realizadas y documentadas. |
| Incorporación de estados de solicitud | Realizada. |
| Revisión estática de scripts de estados de solicitud | Realizada. |
| Pruebas locales de estados de solicitud | Realizadas: primera ejecución, segunda ejecución, verificación y rollback transaccional. Sin persistencia final. |
| Verificación local de condición de pago | Realizada: siete controles de solo lectura; escenario de catálogo ausente. |
| Definición de valores de método de selección | Pendiente de aprobación. |
| Validación institucional de catálogos existentes | Pendiente. |
| Pruebas adicionales de escenarios no cubiertos | Pendientes según definición funcional. |

## 8. Pendientes para el cierre de la Issue #86

1. Confirmar los códigos y valores funcionales de los catálogos sin definición aprobada.
2. Consultar y contrastar los catálogos existentes en el ambiente institucional.
3. Resolver las correspondencias de CIIU, Núcleo Básico, tipo de contrato y unidad de medida.
4. Completar los scripts de inserción, reversión y verificación para los catálogos cuyo alcance esté confirmado.
5. Completar los escenarios adicionales de prueba local: reutilización de registros preexistentes, conflictos de identidad, dependencias y reversión segura.
6. Conservar y completar las evidencias de ejecución y resultados ya documentadas.
7. Validar los criterios de aceptación y completar el flujo de revisión mediante PR.

## 9. Conclusión

La Issue #86 cuenta con un inventario de doce referencias paramétricas, pruebas locales documentadas para `tipo-bien-servicio` y `estados-solicitud`, y verificación de solo lectura para `condicion-pago`. Los resultados corresponden exclusivamente a bases locales y no acreditan disponibilidad institucional ni aprobación funcional de los valores propuestos.

Los demás catálogos requieren confirmaciones funcionales o institucionales antes de generar inserciones definitivas. Por tanto, el avance documentado permite identificar con precisión los entregables existentes, las pruebas realizadas y las dependencias que deben resolverse para completar la Issue #86.
