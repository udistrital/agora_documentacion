# Tipo de necesidad — Issue #86

## Versión única del catálogo

Al integrar la rama con `main`, esta carpeta tenía dos versiones de los
scripts: la de la Issue #41 (ya ejecutada en el ambiente de pruebas) y la
de la Issue #86. Se deja una sola versión, con los nombres de la Issue #41
y la lógica de la Issue #86:

- `01_insert_tipo_necesidad.sql`
- `02_rollback_tipo_necesidad.sql`
- `03_verificacion_tipo_necesidad.sql`

Cambios frente a la versión de la Issue #86:

- La marca de procedencia es `[Semilla: issue #41]`, la que tienen los
  registros cargados en pruebas. Con la marca `#86` la verificación los
  reportaba como ajenos y el rollback no podía revertirlos.
- Los valores y descripciones son los de la Issue #41, idénticos a los
  cargados en pruebas.
- Se fija `SET client_encoding TO 'UTF8'` (depuración de la Issue #82, D6).

Lo que aporta la lógica de la Issue #86 frente a la versión anterior de
la Issue #41:

- Valida la identidad de cada valor antes de insertar y se detiene ante
  colisiones de código o nombre.
- Exige el código del área, no solo su nombre.
- El rollback se cancela si un parámetro tiene registros en
  `parametro_periodo` o parámetros hijos, y nunca elimina el área
  compartida `COTIZACIONES`.

### Prueba de la versión única (2026-12-14)

Base local desechable (PostgreSQL 17) cargada con la estructura y los
catálogos de pruebas usados en el ensayo de la Issue #82.

| Escenario | Resultado |
|---|---|
| Copia de pruebas: primera y segunda inserción | 0 registros nuevos; ids y totales sin cambios |
| Copia de pruebas: verificación | 3 valores con marca `#41`, sin duplicados |
| Base vacía: primera inserción | 1 área, 1 tipo y 3 parámetros |
| Base vacía: segunda inserción | 0 registros nuevos |
| Base vacía frente a pruebas | Nombres, códigos, orden y descripciones idénticos |
| Rollback en la copia y en la vacía | Elimina los 3 parámetros y el tipo; conserva el área |
| Rollback con un parámetro hijo | Se cancela sin borrar nada |
| Código igual con nombre distinto | El insert y el rollback se cancelan |

Las pruebas de la Issue #86 descritas más abajo se hicieron con la versión
anterior (marca `#86`) en la base local `parametros_issue41_test`.

**Limitación:** el rollback solo revisa dependencias dentro de
`parametros`. No puede ver las solicitudes de Cotizaciones que usan estos
ids, porque están en otra base y sin llave foránea. Consumidores conocidos:

- `cotizaciones.hist_det_solicitud_cotizacion.tipo_bien_servicio_id`
  (ítem: `BIEN` o `SERVICIO`).
- La clasificación de `cotizaciones.hist_mst_solicitud_cotizacion`
  (`tipo_necesidad_id` en `develop` del CRUD; `tipo_bien_servicio_id` en su
  PR #7), calculada por `cotizaciones_mid` con los tres valores.
- `gestion_cotizaciones_mf`, que hoy usa los ids 8213 y 8214 de pruebas.

No ejecutar el rollback en un ambiente donde Cotizaciones ya tenga ítems o
solicitudes. Antes, confirmar en la base de Cotizaciones, en solo lectura:

```sql
SELECT COUNT(*) FROM cotizaciones.hist_det_solicitud_cotizacion
WHERE tipo_bien_servicio_id IN (<ids de BIEN, SERVICIO y BIENES_SERVICIOS>);
```

## 1. Catálogo identificado

Se identifica `TIP_NEC_COT`, proveniente de la Issue #41, como candidato
de reutilización para `cotizaciones.hist_det_solicitud_cotizacion.tipo_bien_servicio_id`.

La matriz relaciona el origen `item_cotizacion_padre.tipo_necesidad`
(`administrativa.tipo_necesidad.id`) con el destino
`parametros.parametro.id`.

Los valores requeridos para esta referencia son:

- `BIEN`
- `SERVICIO`

El catálogo también contiene `BIENES_SERVICIOS`, pero no se asigna
automáticamente a la referencia de detalle.

## 2. Scripts entregados en la Issue #86

Scripts incorporados a esta carpeta:

- `01_insert_tipo_necesidad.sql`: inserción idempotente del catálogo `TIP_NEC_COT`,
  con validaciones preventivas de identidad y la marca de procedencia
  `[Semilla: issue #41]`.
- `02_rollback_tipo_necesidad.sql`: reversión controlada. Elimina exclusivamente
  los parámetros con la marca `[Semilla: issue #41]`, valida
  su identidad y dependencias, y elimina el tipo únicamente cuando
  tiene esa marca y queda vacío. Nunca elimina el área
  compartida `COTIZACIONES`.
- `03_verificacion_tipo_necesidad.sql`: comprueba identidad del área y del tipo,
  existencia, correspondencia, orden, estado, procedencia y duplicidad
  de los tres valores esperados.

Fuentes originales de la Issue #41 (su contenido anterior queda en el historial de `main`; hoy esos archivos contienen la versión única):

- `migrations/parametrics/tipo-necesidad/01_insert_tipo_necesidad.sql`
- `migrations/parametrics/tipo-necesidad/02_rollback_tipo_necesidad.sql`
- `migrations/parametrics/tipo-necesidad/03_verificacion_tipo_necesidad.sql`

Se conserva el código `TIP_NEC_COT` y sus valores originales.
Los scripts de la Issue #86 incorporan validaciones adicionales
para la reutilización del catálogo y la reversión selectiva.

Las marcas utilizadas son:

- Área, tipo y parámetros: `[Semilla: issue #41]`, la misma de los
  registros cargados en pruebas.

La marca identifica registros según su descripción; por sí sola
no constituye una garantía absoluta de procedencia o propiedad.

## 3. Ambiente de pruebas

- Base de datos: `parametros_issue41_test`.
- Motor: PostgreSQL 18.6.
- Distribución: Postgres.app.
- Plataforma: macOS, arquitectura ARM64.
- Esquema: `parametros`.

La inspección inicial confirmó que no existían registros del área
`COTIZACIONES`, del tipo `TIP_NEC_COT` ni de los tres parámetros
evaluados.

Las pruebas descritas corresponden exclusivamente a esta base local.
No acreditan disponibilidad en el ambiente institucional ni en producción.

## 4. Evidencias de ejecución de la Issue #86

Estas pruebas se hicieron con la versión anterior de la Issue #86
(archivos `01_insert.sql`, `02_rollback.sql` y `03_verification.sql`,
marca `[Semilla: issue #86 - TIP_NEC_COT]`), reemplazada por la versión única.

### 4.1 Primera ejecución del INSERT

Archivo ejecutado:

`migrations/parametrics/tipo-necesidad/01_insert.sql`

Resultado:

| Operación | Registros insertados |
|---|---:|
| Área `COTIZACIONES` | 1 |
| Tipo `TIP_NEC_COT` | 1 |
| Parámetros | 3 |

La transacción terminó correctamente con `COMMIT`.

### 4.2 Verificación del catálogo

Archivo ejecutado:

`migrations/parametrics/tipo-necesidad/03_verification.sql`

Resultados de identidad:

| Elemento | Coincidencias | Resultado |
|---|---:|---|
| Área `COTIZACIONES` | 1 exacta | OK |
| Tipo `TIP_NEC_COT` | 1 exacta | OK |

Resultados de parámetros:

| Código | Nombre esperado | Orden | Coincidencias | Resultado |
|---|---|---:|---:|---|
| BIEN | Bien | 1 | 1 | ISSUE_86 |
| SERVICIO | Servicio | 2 | 1 | ISSUE_86 |
| BIENES_SERVICIOS | Bienes y servicios | 3 | 1 | ISSUE_86 |

Validaciones adicionales:

- Cantidad encontrada: 3.
- Cantidad esperada: 3.
- Los tres parámetros tienen la marca de Issue #86.
- Los tres parámetros se encontraron activos.
- No se encontraron duplicados por código o nombre.

### 4.3 Segunda ejecución e idempotencia

Se ejecutó nuevamente:

`migrations/parametrics/tipo-necesidad/01_insert.sql`

Resultado:

| Operación | Registros insertados |
|---|---:|
| Área | 0 |
| Tipo | 0 |
| Parámetros | 0 |

La transacción terminó correctamente con `COMMIT`.

Se comprobó idempotencia secuencial: la segunda ejecución no generó
registros duplicados ni insertó nuevos elementos.

No se realizó prueba de concurrencia.

### 4.4 Ejecución del rollback

Se ejecutó:

`migrations/parametrics/tipo-necesidad/02_rollback.sql`

Resultado:

| Operación | Registros eliminados |
|---|---:|
| Parámetros marcados por Issue #86 | 3 |
| Tipo `TIP_NEC_COT` | 1 |
| Área `COTIZACIONES` | 0 |

La transacción terminó correctamente con `COMMIT`.

El área compartida no fue eliminada. El tipo fue eliminado después
de retirar los parámetros y comprobar que quedó vacío.

### 4.5 Verificación posterior al rollback

Se consultaron los registros asociados al área, tipo y parámetros.

Resultado:

| Elemento | Registros restantes | Resultado |
|---|---:|---|
| Área `COTIZACIONES` | 1 | OK |
| Tipo `TIP_NEC_COT` | 0 | OK |
| Parámetros del catálogo | 0 | OK |

La consulta confirmó que el rollback eliminó los registros creados
por la prueba y conservó el área compartida.

### 4.6 Reutilización de registros preexistentes

Se preparó un segundo escenario controlado en la base local
`parametros_issue41_test`, conservando el área `COTIZACIONES`
que había permanecido después de la primera prueba.

Se crearon previamente, sin la marca de Issue #86:

- Tipo `TIP_NEC_COT`.
- Parámetro `BIEN`.

Se ejecutó nuevamente `01_insert.sql`.

Resultado:

| Operación | Registros insertados |
|---|---:|
| Área `COTIZACIONES` | 0 |
| Tipo `TIP_NEC_COT` | 0 |
| Parámetros | 2 |

El script reutilizó el tipo y el parámetro `BIEN`, insertando
únicamente `SERVICIO` y `BIENES_SERVICIOS`.

La ejecución de `03_verification.sql` confirmó:

| Código | Coincidencias exactas | Procedencia |
|---|---:|---|
| BIEN | 1 | SIN_MARCA_ISSUE_86 |
| SERVICIO | 1 | ISSUE_86 |
| BIENES_SERVICIOS | 1 | ISSUE_86 |

La cantidad encontrada fue 3 de 3 y no se encontraron duplicados.

Posteriormente se ejecutó `02_rollback.sql`.

Resultado:

| Operación | Registros eliminados |
|---|---:|
| Parámetros creados por Issue #86 | 2 |
| Tipo `TIP_NEC_COT` | 0 |
| Área `COTIZACIONES` | 0 |

La consulta posterior confirmó que permanecieron el área,
el tipo y el parámetro preexistente `BIEN`, cuya descripción
también se conservó sin modificaciones.

### 4.7 Protección frente a dependencias padre-hijo

Se preparó un nuevo escenario de prueba:

1. Se volvió a ejecutar `01_insert.sql`, que insertó los dos
   parámetros faltantes.
2. Se creó el parámetro de prueba `SERVICIO_HIJO_TEST`,
   asociado a `SERVICIO` mediante `parametro_padre_id`.
3. Se ejecutó `02_rollback.sql`.

Resultado:

```text
BEGIN
ERROR: Rollback cancelado: el parámetro SERVICIO tiene dependencias.
CONTEXT: PL/pgSQL function inline_code_block line 125 at RAISE
```

La transacción fue abortada. Una consulta posterior confirmó
que permanecían los cuatro registros:

- `BIEN`
- `SERVICIO`
- `SERVICIO_HIJO_TEST`
- `BIENES_SERVICIOS`

No se produjo una eliminación parcial.

Se retiró exclusivamente el parámetro de prueba
`SERVICIO_HIJO_TEST`, mediante una transacción independiente.

Después se ejecutó nuevamente `02_rollback.sql`.

Resultado:

| Operación | Registros eliminados |
|---|---:|
| Parámetros de Issue #86 | 2 |
| Tipo `TIP_NEC_COT` | 0 |

La consulta final confirmó que permanecieron el área,
el tipo y el parámetro preexistente `BIEN`.

Esta prueba valida la detección de dependencias mediante
`parametro_padre_id` y el aborto transaccional del rollback.

No se probó la dependencia mediante `parametro_periodo`:
la tabla `parametros.periodo` no tenía registros disponibles
en la base local.

## 5. Conclusión

Las pruebas locales de los scripts de la Issue #86 finalizaron
satisfactoriamente para los escenarios ejecutados:

1. Inserción inicial desde catálogo vacío.
2. Verificación de identidad y contenido del catálogo.
3. Segunda ejecución para comprobar idempotencia secuencial.
4. Reutilización de un tipo preexistente.
5. Reutilización de un parámetro preexistente.
6. Verificación de procedencia de los registros.
7. Rollback selectivo de registros creados por Issue #86.
8. Conservación de registros preexistentes.
9. Detección de dependencias padre-hijo.
10. Aborto transaccional ante dependencias.
11. Ejecución exitosa del rollback después de retirar
    la dependencia de prueba.

Los resultados respaldan técnicamente la reutilización de
`TIP_NEC_COT` como candidato para `tipo_bien_servicio_id`,
sujeto a confirmación institucional y funcional.

Las pruebas no certifican el comportamiento concurrente,
la dependencia mediante `parametro_periodo` ni la compatibilidad
con todos los ambientes institucionales.

## 6. Pendientes y restricciones

- Confirmar disponibilidad del área y tipo en el ambiente institucional.
- Confirmar la correspondencia funcional de `BIEN` y `SERVICIO`.
- Determinar si `BIENES_SERVICIOS` tiene otros consumidores.
- Probar la protección frente a dependencias mediante
  `parametros.parametro_periodo` cuando exista un período válido.
- Evaluar el comportamiento ante ejecuciones concurrentes.
- Revisar dependencias y consumidores antes de cualquier rollback
  en ambientes compartidos.
- No trasladar identificadores locales a otros ambientes.
- No ejecutar el rollback institucional basándose únicamente
  en estas pruebas.

**Advertencia sobre rollback:** la marca
`[Semilla: issue #41]` permite identificar los registros
mediante su descripción, pero no constituye por sí sola una garantía
absoluta de trazabilidad o propiedad.

Antes de ejecutar el rollback en otro ambiente se debe verificar
la procedencia de cada registro, sus dependencias y sus consumidores.

La evidencia local no sustituye la validación institucional.
