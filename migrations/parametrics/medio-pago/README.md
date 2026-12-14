# Medio de pago — Issue #86

## 1. Propósito

Documentar el catálogo de medios de pago requerido por el módulo de Cotizaciones y su correspondencia con los catálogos institucionales existentes.

## 2. Estado de la definición funcional

La definición del catálogo y de sus valores está pendiente de confirmación funcional e institucional.

Se requiere establecer qué medios de pago contempla el proceso de Cotizaciones, sus códigos, descripciones y reglas de utilización.

Un medio de pago identifica la forma o instrumento mediante el cual se realiza un pago. No debe confundirse con una condición de pago, que corresponde a las condiciones o términos bajo los cuales se efectúa.

## 3. Validación de catálogos existentes

Está pendiente consultar los registros existentes en Parámetros y determinar si hay un catálogo institucional reutilizable.

La existencia de referencias relacionadas con pagos, como `TIP_FOR_PAG_COT`, no demuestra por sí sola equivalencia funcional con este catálogo.

## 4. Estado de los scripts

Los tres archivos son plantillas sin implementación SQL:

- `01_insert.sql`: pendiente de definición del catálogo y sus valores.
- `02_rollback.sql`: pendiente de implementación del INSERT y de una estrategia segura de reversión.
- `03_verification.sql`: pendiente de definición de los registros y reglas que se deben verificar.

No contienen operaciones SQL de inserción, eliminación ni verificación. No ejecutar como scripts funcionales.

## 5. Pendientes

1. Confirmar la definición funcional de medio de pago.
2. Identificar los códigos y descripciones institucionales.
3. Consultar los catálogos existentes en Parámetros.
4. Determinar si corresponde reutilizar un catálogo existente o crear uno nuevo.
5. Implementar scripts idempotentes, reversión y verificación una vez aprobada la definición.
6. Documentar las pruebas y sus evidencias.

## 6. Conclusión

El paquete está preparado únicamente como estructura documental. La implementación SQL depende de la confirmación funcional e institucional del catálogo y de la revisión de los registros existentes en Parámetros.

## 7. Hallazgos de trazabilidad técnica y funcional

### 7.1 Referencia en el modelo físico

En `cotizaciones_crud/database/agora_cotizaciones.sql` se identifica
el campo:

`cotizaciones.solicitud_cotizacion.medio_pago_id`

El comentario del DDL establece que corresponde a una llave foránea
lógica al catálogo de medios de pago que estará en Parámetros.

Por tanto, se confirma la referencia funcional y técnica al catálogo,
pero el DDL no establece su código de tipo de parámetro ni sus valores.

### 7.2 Diferencia respecto a la forma de pago

El mismo modelo contiene `tipo_forma_pago_id`, cuyo comentario lo
relaciona con `parametros.tipo_forma_pago` y especifica las modalidades
contraentrega y pagos parciales.

Esta referencia es independiente de `medio_pago_id`.

No se debe reutilizar `TIP_FOR_PAG_COT` como catálogo de medios de pago.

### 7.3 Búsqueda en parametros_crud

Se realizó una búsqueda en el repositorio `parametros_crud` de
referencias a:

- medio_pago
- medio de pago
- MEDIO_PAGO
- forma de pago

No se encontraron coincidencias en los archivos SQL y Go examinados.

Este resultado no demuestra la inexistencia de un catálogo en otros
repositorios o ambientes institucionales.

### 7.4 Fuente funcional identificada en Issue #41

El documento `docs/issue-41-cotizaciones-sql/README.md` registra
cuatro medios mencionados en los mockups del análisis:

- Tarjeta de crédito institucional.
- Transferencia electrónica.
- Consignación bancaria.
- Cheque de gerencia.

La misma fuente establece que estos valores están pendientes de
confirmación y que debe verificarse la fuente institucional responsable
y la posible reutilización de un servicio existente antes de crear
registros.

En consecuencia, estos elementos se consideran candidatos funcionales,
no valores aprobados para inserción.

### 7.5 Estado y decisiones pendientes

- Referencia física `medio_pago_id`: confirmada.
- Catálogo institucional equivalente: no identificado.
- Código del tipo de parámetro: pendiente.
- Valores definitivos: pendientes de aprobación.
- Correspondencia entre propuestas V1 y V2: pendiente de reconciliación.
- Necesidad de crear un catálogo nuevo: pendiente de decisión.

No se implementan operaciones INSERT ni ROLLBACK hasta resolver
la fuente institucional y la definición funcional.

## 8. Conclusión actualizada

El modelo físico confirma que Cotizaciones requiere una referencia
lógica al catálogo de medios de pago en Parámetros. Sin embargo,
la investigación realizada no permite identificar todavía un catálogo
institucional reutilizable ni aprobar los cuatro valores mencionados
en los mockups.

La implementación SQL permanece pendiente de validación funcional
e institucional.
