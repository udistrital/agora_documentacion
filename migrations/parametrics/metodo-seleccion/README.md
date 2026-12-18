# Método de selección — Issue #86

> **Aclaración (Issue #91, 2026-12-17).** Se propone **no crear este catálogo** y eliminar el paquete, pendiente de confirmación del equipo. Mientras tanto, los scripts siguen siendo plantillas sin implementación y no deben ejecutarse. Ver la sección 8.

## 1. Propósito

Documentar el catálogo de métodos de selección requerido por el módulo de Cotizaciones y su correspondencia con los catálogos institucionales existentes.

## 2. Evidencia de la matriz de migración

La matriz `tablas_cotizaciones.xlsx`, en la hoja `objeto_cotizacion`, documenta la siguiente correspondencia:

| Elemento | Definición |
|---|---|
| Campo de origen | `agora.objeto_cotizacion.forma_seleccion_id` |
| Referencia de origen | `agora.forma_seleccion.id` |
| Campo de destino | `cotizaciones.hist_mst_solicitud_cotizacion.metodo_seleccion_id` |
| Tipo de dato de destino | `integer` |
| Referencia propuesta | `parametros.parametro.id` |
| Nota de migración | Crear tipos de métodos de selección en Parámetros y mapear el ID. |

La hoja `forma_seleccion` documenta la estructura de la tabla histórica:

| Columna | Tipo | Restricción |
|---|---|---|
| `id` | `INTEGER(32,0)` | NOT NULL, PK |
| `nombre` | `CHARACTER VARYING(20)` | NOT NULL |
| `estado` | `BOOLEAN` | NOT NULL |
| `descripcion` | `CHARACTER VARYING(500)` | Opcional |

La matriz menciona los siguientes ejemplos en las observaciones del campo `forma_seleccion_id`:

- `MEDIA ARITMÉTICA`
- `MEDIA GEOMÉTRICA`
- `MENOR PRECIO`

Estos nombres son ejemplos documentados en la matriz. No se dispone de evidencia que permita afirmar que constituyen el catálogo completo ni que sus códigos y descripciones hayan sido aprobados funcionalmente.

## 3. Estado de la definición funcional e institucional

La matriz respalda la migración de la referencia histórica hacia `parametros.parametro.id` y propone crear tipos de métodos de selección en Parámetros.

Sin embargo, la búsqueda realizada en el repositorio `parametros_crud` no encontró referencias textuales a métodos de selección ni un catálogo específico documentado.

Esta ausencia en el repositorio no demuestra que el catálogo no exista en la base de datos institucional.

Queda pendiente confirmar:

1. El código de abreviación del tipo de parámetro.
2. Los códigos y descripciones definitivos de cada método.
3. La lista completa de métodos admitidos por Cotizaciones.
4. Los criterios funcionales de aplicación.
5. La existencia de un catálogo equivalente en la base institucional.
6. La correspondencia de los identificadores históricos con los nuevos registros de Parámetros.


## 4. Validación de catálogos existentes

Está pendiente consultar los registros existentes en Parámetros y determinar si hay un catálogo institucional reutilizable.

No se debe crear un catálogo nuevo sin verificar previamente la existencia de una referencia equivalente.

## 5. Estado de los scripts

Los tres archivos son plantillas sin implementación SQL:

- `01_insert.sql`: pendiente de definición del catálogo y sus valores.
- `02_rollback.sql`: pendiente de implementación del INSERT y de una estrategia segura de reversión.
- `03_verification.sql`: pendiente de definición de los registros y reglas que se deben verificar.

No contienen operaciones SQL de inserción, eliminación ni verificación. No ejecutar como scripts funcionales.

## 6. Pendientes

1. Confirmar la definición funcional del método de selección.
2. Identificar los códigos y descripciones institucionales.
3. Documentar los criterios de aplicación de cada método.
4. Consultar los catálogos existentes en Parámetros.
5. Determinar si corresponde reutilizar un catálogo existente o crear uno nuevo.
6. Implementar scripts idempotentes, reversión y verificación una vez aprobada la definición.
7. Documentar las pruebas y sus evidencias.

## 7. Conclusión

El paquete está preparado únicamente como estructura documental. La implementación SQL depende de la confirmación funcional e institucional del catálogo y de la revisión de los registros existentes en Parámetros.

## 8. Revisión de la Issue #91 (2026-12-17)

**Propuesta: no crear el catálogo.** Pendiente de confirmación del equipo y de funcionamiento.

| Fuente | Hallazgo |
|---|---|
| V1 en producción | `agora.forma_seleccion` tiene 1 MEDIA ARITMÉTICA, 2 MEDIA GEOMÉTRICA y 3 MENOR PRECIO, pero `objeto_cotizacion.forma_seleccion_id` está vacío en las 2.452 solicitudes (2018 a 2026). V1 nunca lo registró: no hay nada que migrar |
| CRUD | `hist_mst_solicitud_cotizacion.metodo_seleccion_id` es opcional y sin llave foránea |
| MF y MID | Ninguna pantalla pide ni envía el campo; el MID lo pasa al CRUD si llega |
| Parámetros | `MS` (Modalidad de Selección) es la modalidad de contratación, no el método para escoger la cotización; no sirve |
| Issues | La #34 dejó abierto si existe un método de selección; sin respuesta desde el 2026-10-23 |

Consecuencias:
- El campo queda opcional y sin catálogo.
- Si el equipo confirma, se elimina la carpeta, como el paquete `estados-historial-solicitud`.
- Si más adelante la evaluación usa un método, el catálogo se crea en una issue nueva con el patrón de los demás catálogos de `COTIZACIONES`.

Detalle y fuentes: `validacion/issue_91/paquete_06_metodo_seleccion.md`.
