# Tipo de forma de pago — Issues #41 y #86

## Versión única del catálogo

Esta carpeta contiene el catálogo `TIP_FOR_PAG_COT` creado por la Issue #41,
ya cargado en el ambiente de pruebas. La Issue #86 lo revisó en la carpeta
`condicion-pago/`, cuyos `01_insert.sql` y `02_rollback.sql` no hacían nada
(solo documentaban que el catálogo se reutiliza) y cuyo `03_verification.sql`
era más completo que el de la Issue #41. Se deja una sola carpeta:

- `01_insert_tipo_forma_pago.sql`: de la Issue #41, sin cambios.
- `02_rollback_tipo_forma_pago.sql`: reescrito con la lógica de rollback
  de la Issue #86 (la misma de `estado-solicitud-cotizacion`) sobre la marca
  `[Semilla: issue #41]`. La versión anterior borraba sin revisar
  dependencias.
- `03_verificacion_tipo_forma_pago.sql`: la verificación de la Issue #86,
  con `SET client_encoding TO 'UTF8'` (depuración de la Issue #82, D6) y
  una consulta de procedencia por la marca `[Semilla: issue #41]`.

La carpeta `condicion-pago/` se elimina. Su contenido queda en el historial
de `main`.

## 1. Catálogo

- Código del tipo: `TIP_FOR_PAG_COT`.
- Nombre: Tipo de forma de pago.
- Área: `COTIZACIONES` (Gestión de Cotizaciones).

| Código | Nombre | Orden |
|---|---|---:|
| `CONTRAENTREGA` | Contraentrega | 1 |
| `PAGOS_PARCIALES` | Pagos parciales | 2 |

En pruebas (consulta del 2026-12-15): tipo 222 y valores 8211 y 8212, con
nombres, orden y descripciones idénticos al insert y la marca
`[Semilla: issue #41]`.

No se debe crear una segunda parametrización con estos valores.

## 2. Uso en Cotizaciones

La tabla `cotizaciones.forma_pago` (repositorio `cotizaciones_crud`, rama
`develop`) guarda N formas de pago por solicitud:

| Columna | Tipo | Obligatoria |
|---|---|---|
| `mst_solicitud_cotizacion_id` | `integer`, FK a `mst_solicitud_cotizacion` | Sí |
| `tipo_forma_pago_id` | `integer`, referencia a este catálogo sin FK | Sí |
| `condicion` | `text` | Sí |
| `porcentaje_pago` | `numeric(5,4)` | Sí |

El medio de pago (`medio_pago_id`) es una referencia independiente. No
deben fusionarse los catálogos de medio de pago y forma de pago.

## 3. Rollback y dependencias

El rollback valida la identidad del área, del tipo y de cada valor, y se
cancela ante duplicados, identidades incompatibles o dependencias en
`parametros` (registros en `parametro_periodo` o parámetros hijos). Solo
borra los valores con la marca `[Semilla: issue #41]`, borra el tipo si
queda vacío y nunca borra el área compartida `COTIZACIONES`.

**Limitación:** no puede ver Cotizaciones, que guarda estos ids sin llave
foránea en otra base (`forma_pago.tipo_forma_pago_id`).

No ejecutar el rollback en un ambiente donde Cotizaciones ya tenga formas
de pago. Antes, confirmar en la base de Cotizaciones, en solo lectura:

```sql
SELECT COUNT(*) FROM cotizaciones.forma_pago
WHERE tipo_forma_pago_id IN (<ids de CONTRAENTREGA y PAGOS_PARCIALES>);
```

## 4. Pendientes de decisión

Resuelto en la Issue #91 (2026-12-17):

- Cotizaciones maneja solo estos dos tipos. El anticipo de V1 tiene una sola
  solicitud en producción (2020), que combina anticipo y pagos parciales; se
  migra como `PAGOS_PARCIALES`.
- La descripción de `CONTRAENTREGA` pasa a "Pago único del 100 % del valor pactado contra la condición de entrega.",
  aprobada por el líder técnico. El insert la corrige también donde el valor
  ya estaba cargado (paso 4), sin cambiar el id. Aplicado en pruebas el
  2026-12-17.

## 5. Prueba de la versión única (2026-12-15)

Base local desechable (PostgreSQL 17) cargada con la estructura y los
catálogos de pruebas usados en el ensayo de la Issue #82.

| Escenario | Resultado |
|---|---|
| Copia de pruebas: primera y segunda inserción | 0 registros nuevos; ids y totales sin cambios |
| Copia de pruebas: verificación | Área y tipo OK; los 2 valores OK con marca `#41`; sin adicionales ni duplicados |
| Base vacía: primera inserción | 1 área, 1 tipo y 2 parámetros |
| Base vacía: segunda inserción | 0 registros nuevos |
| Base vacía frente a pruebas | Nombres, códigos, orden y descripciones idénticos |
| Rollback en la copia y en la vacía | Elimina los 2 parámetros y el tipo; conserva el área. El reinsert vuelve al estado inicial |
| Rollback ejecutado dos veces | El segundo avisa que el tipo no existe y no borra nada |
| Rollback con un parámetro hijo bajo `CONTRAENTREGA` | Se cancela sin borrar nada. La versión anterior de la Issue #41 borraba los dos valores y dejaba el hijo sin padre |
| Código igual con nombre distinto | Se cancela por identidad incompatible |
| `CONTRAENTREGA` sin la marca `#41` | Se conserva; solo se borra `PAGOS_PARCIALES` y el tipo se mantiene |

No se probó la dependencia en `parametro_periodo`: la copia no tiene
períodos para crear el caso. La lógica es la misma del rollback de
`estado-solicitud-cotizacion`.

## 6. Pruebas anteriores de la Issue #86

Se hicieron con `condicion-pago/03_verification.sql` en la base local
`parametros_issue41_test` (PostgreSQL 18.6), donde el catálogo no existía.
Las siete consultas terminaron sin errores y reportaron el tipo como no
encontrado, que era lo esperado en esa base. No se ejecutaron el insert ni
el rollback de la Issue #41.
