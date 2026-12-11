# Condición o forma de pago — Issue #86

## 1. Propósito

Documentar la correspondencia entre las referencias de pago del módulo de Cotizaciones y el catálogo paramétrico existente `TIP_FOR_PAG_COT`, identificado en la Issue #41.

## 2. Hallazgo funcional

El modelo SQL de `cotizaciones_crud` declara el campo:

- `solicitud_cotizacion.tipo_forma_pago_id`

Su comentario establece que es una llave foránea lógica al catálogo `parametros.tipo_forma_pago` y que representa si el pago es contraentrega o mediante pagos parciales.

El modelo Go `SolicitudCotizacion` también declara `TipoFormaPagoId`.

El Swagger documenta `models.FormaPago` con los campos:

- `Condicion`
- `PorcentajePago`
- `TipoFormaPagoId`
- `MstSolicitudCotizacionId`

Estos atributos describen condiciones y porcentajes de pago asociados a una solicitud de cotización.

## 3. Catálogo candidato de reutilización

La Issue #41 documenta el tipo de parámetro:

- Nombre: `Tipo de forma de pago`
- Código: `TIP_FOR_PAG_COT`
- Área: `Gestión de Cotizaciones`
- Código de área: `COTIZACIONES`

Valores documentados:

| Código | Nombre | Orden |
|---|---|---:|
| `CONTRAENTREGA` | Contraentrega | 1 |
| `PAGOS_PARCIALES` | Pagos parciales | 2 |

Las descripciones funcionales están documentadas en el INSERT de la Issue #41.

La correspondencia semántica con `solicitud_cotizacion.tipo_forma_pago_id` está respaldada por el comentario del DDL de Cotizaciones.

## 4. Distinción respecto al medio de pago

El campo `medio_pago_id` es una referencia independiente de `tipo_forma_pago_id`.

No deben fusionarse los catálogos de medios de pago y modalidades de pago.

## 5. Diferencias y aspectos pendientes

La matriz de migración relaciona `forma_pago.tipo_forma_pago_id` con `forma_pago.tipo_condicion`.

Sin embargo, el DDL inspeccionado de `cotizaciones_crud` declara `tipo_forma_pago_id` en `solicitud_cotizacion`, no en una tabla `forma_pago`.

El Swagger documenta `models.FormaPago`, pero la definición física de esa tabla no fue encontrada en el archivo SQL inspeccionado.

Por tanto, queda pendiente reconciliar la referencia de la matriz con el modelo físico y confirmar si corresponden a versiones o estructuras diferentes.

Tampoco se ha comprobado la existencia del catálogo en una base de datos institucional. La búsqueda en el repositorio `parametros_crud` no encontró coincidencias con el código ni los valores.

## 6. Tratamiento de scripts en Issue #86

No se debe crear una segunda parametrización con los mismos valores.

Los scripts de creación y rollback de la Issue #41 se conservan como antecedentes documentales. No se deben ejecutar automáticamente desde Issue #86 ni utilizar su rollback para eliminar registros compartidos.

La verificación de Issue #86 deberá comprobar la existencia, identidad y valores del catálogo en el ambiente correspondiente cuando se disponga de acceso.

## 7. Pendientes

1. Confirmar en la base institucional la existencia de `TIP_FOR_PAG_COT`.
2. Validar la identidad del área y del tipo de parámetro.
3. Verificar los dos valores, sus códigos, nombres, orden y estado.
4. Reconciliar la referencia `forma_pago.tipo_forma_pago_id` de la matriz con el modelo físico de Cotizaciones.
5. Confirmar la correspondencia definitiva con el responsable funcional.

## 8. Conclusión

`TIP_FOR_PAG_COT`, documentado en la Issue #41, es el candidato de reutilización respaldado por el modelo de Cotizaciones para representar contraentrega y pagos parciales.

Issue #86 no debe crear un catálogo duplicado. La implementación queda condicionada a verificar la parametrización en el ambiente institucional y resolver la diferencia entre la matriz de migración y el modelo físico inspeccionado.

## Evidencia de verificación local

Se realizaron consultas de diagnóstico y se ejecutó integralmente el
archivo `03_verification.sql` sobre la base local
`parametros_issue41_test`, utilizando PostgreSQL 18.6.

### 1. Diagnóstico de existencia

Se consultó el área `COTIZACIONES` y se buscaron coincidencias del tipo
de parámetro tanto por código (`TIP_FOR_PAG_COT`) como por nombre
(`Tipo de forma de pago`).

Resultados:

| Elemento | Resultado |
|---|---|
| Área `COTIZACIONES` | Encontrada, ID local 13 |
| Área activa | Sí |
| Tipo `TIP_FOR_PAG_COT` | No encontrado |
| Tipo `Tipo de forma de pago` | No encontrado |
| Parámetros asociados | 0 |

### 2. Ejecución integral de `03_verification.sql`

El archivo se ejecutó desde la Terminal mediante `psql`, con la opción
`ON_ERROR_STOP=1`. Las siete consultas finalizaron sin errores SQL.

| Control | Resultado observado |
|---|---|
| Identidad del área y del tipo | Área encontrada; tipo no encontrado |
| Existencia de `CONTRAENTREGA` | Tipo no encontrado |
| Existencia de `PAGOS_PARCIALES` | Tipo no encontrado |
| Parámetros adicionales | 0 filas |
| Duplicados por código | 0 filas |
| Duplicados por nombre | 0 filas |
| Conteo de valores esperados | 0 |
| Conteo de valores adicionales | 0 |
| Duplicados del tipo por código o nombre | 0 filas |

La ejecución confirmó el comportamiento esperado del verificador ante
la ausencia del catálogo en la base local.

### 3. Alcance y limitaciones

La evidencia corresponde exclusivamente a la base local
`parametros_issue41_test`. No demuestra la ausencia ni la disponibilidad
de `TIP_FOR_PAG_COT` en el ambiente institucional.

La ejecución validó el escenario de catálogo ausente. No se ha probado
todavía el comportamiento del verificador frente a un catálogo existente
con valores correctos, parámetros inactivos, identidad distinta,
duplicados o parámetros adicionales.

Tampoco se ha realizado una prueba de integración contra la base
institucional ni se ha modificado información durante estas
verificaciones. Los controles ejecutados son consultas de solo lectura.

### 4. Tratamiento de los scripts de inserción y rollback

Los archivos `01_insert.sql` y `02_rollback.sql` se declaran
expresamente como **NO APLICA** para este paquete de Issue #86.

La razón es que `TIP_FOR_PAG_COT` corresponde al catálogo documentado
en la Issue #41 y esta issue plantea su reutilización, no la creación
de una segunda parametrización.

No se ejecutó el INSERT ni el ROLLBACK original de Issue #41.
En particular, no debe utilizarse su rollback desde este paquete,
porque podría eliminar registros compartidos o pertenecientes a la
implementación original.

### 5. Pendientes

1. Confirmar la existencia e identidad del catálogo en el ambiente
   institucional.
2. Ejecutar el verificador en un ambiente autorizado donde el catálogo
   exista.
3. Probar los escenarios de identidad incorrecta, inactividad,
   duplicidad y parámetros adicionales.
4. Reconciliar la referencia de la matriz de migración con el modelo
   físico de Cotizaciones.
5. Obtener confirmación funcional de la correspondencia definitiva.
