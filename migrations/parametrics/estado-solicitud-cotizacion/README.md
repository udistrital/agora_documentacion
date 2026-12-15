# Estados de solicitud de cotización — Issue #86

## Versión única del catálogo

Al integrar la rama con `main`, esta carpeta tenía dos versiones de los
scripts: la de la Issue #41 (ya ejecutada en el ambiente de pruebas) y la
de la Issue #86. Se deja una sola versión, con los nombres de la Issue #41
y la lógica de la Issue #86:

- `01_insert_estado_solicitud_cotizacion.sql`
- `02_rollback_estado_solicitud_cotizacion.sql`
- `03_verificacion_estado_solicitud_cotizacion.sql`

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
| Copia de pruebas: verificación | 9 valores con marca `#41`, sin duplicados |
| Base vacía: primera inserción | 1 área, 1 tipo y 9 parámetros |
| Base vacía: segunda inserción | 0 registros nuevos |
| Base vacía frente a pruebas | Nombres, códigos, orden y descripciones idénticos |
| Rollback en la copia y en la vacía | Elimina los 9 parámetros y el tipo; conserva el área |
| Rollback con un parámetro hijo | Se cancela sin borrar nada. La versión anterior de la Issue #41 sí borraba los nueve estados en ese caso |
| Código igual con nombre distinto | El insert y el rollback se cancelan |

Las pruebas de la Issue #86 descritas más abajo se hicieron con la versión
anterior (marca `#86`) en la base local `parametros_issue41_test`.

**Limitación:** el rollback solo revisa dependencias dentro de
`parametros`. No puede ver las solicitudes de Cotizaciones que usan estos
ids, porque están en otra base y sin llave foránea. Consumidores conocidos:

- `cotizaciones.hist_mst_solicitud_cotizacion.estado_id`, obligatorio en
  cada versión de la solicitud.
- `cotizaciones.hist_mst_solicitud_cotizacion_estado_hist.estado_hist_id`,
  historial de cambios de estado.
- `cotizaciones_mid`, que resuelve los estados por código.
- `gestion_cotizaciones_mf`, que traduce los códigos a sus estados internos.

No ejecutar el rollback en un ambiente donde Cotizaciones ya tenga
solicitudes. Antes, confirmar en la base de Cotizaciones, en solo lectura:

```sql
SELECT COUNT(*) FROM cotizaciones.hist_mst_solicitud_cotizacion
WHERE estado_id IN (<ids de los nueve estados>);
SELECT COUNT(*) FROM cotizaciones.hist_mst_solicitud_cotizacion_estado_hist
WHERE estado_hist_id IN (<ids de los nueve estados>);
```

**Estado del catálogo:** esta versión deja en el repositorio los nueve
estados que hoy están en pruebas, sin cambiarlos. La lista no coincide con
el flujo de la Issue #34 ni con el acuerdo del 10 de diciembre (Issue #90);
su ajuste está pendiente de decisión en la Issue #91 y se hará con un
script aparte. Este insert no renombra ni inactiva estados.

## 1. Referencia del modelo

El modelo extendido de la Issue #73 define el campo:

`cotizaciones.hist_mst_solicitud_cotizacion.estado_id`

La referencia apunta a `parametros.parametro.id`.

### Historial de estados (`estado_hist_id`)

El historial de estados de la solicitud no tiene catálogo propio: usa este
mismo catálogo. Por eso se eliminó el paquete `estados-historial-solicitud/`
de la Issue #86, que tenía tres plantillas sin implementar y un README que
dejaba abierta esa pregunta. Su contenido queda en el historial de `main`.

Sustento:

- `cotizaciones_crud` (`develop`, `database/agora_cotizaciones.sql`): la
  tabla `hist_mst_solicitud_cotizacion_estado_hist` guarda
  `responsable_tercero_id`, `justificacion` y `estado_hist_id`, obligatorios.
- `cotizaciones_mid` (`feature/96-documentos-requeridos`,
  `services/solicitud.go`): al crear la solicitud registra en
  `EstadoHistId` el id de `BORRADOR` resuelto en `EST_SOL_COT`.
- Issue #111 (comentarios del 14 y 15 de diciembre): cada cambio de estado
  actualiza `estado_id` de la versión vigente y agrega un registro al
  historial con el estado nuevo, tomado de `EST_SOL_COT`.
- Issue #32 (c6, c8 y c11): "Historial de estados de la solicitud. Una fila
  por cambio de estado", con el estado en Parámetros.

`estado_id` es el estado vigente de la versión; `estado_hist_id` guarda cada
cambio. Ambos usan los mismos ids.

## 2. Fuente de los scripts

Los scripts de este paquete se derivan de los entregables de la Issue #41 (su contenido anterior queda en el historial de `main`; hoy esos archivos contienen la versión única):

- `migrations/parametrics/estado-solicitud-cotizacion/01_insert_estado_solicitud_cotizacion.sql`
- `migrations/parametrics/estado-solicitud-cotizacion/02_rollback_estado_solicitud_cotizacion.sql`
- `migrations/parametrics/estado-solicitud-cotizacion/03_verificacion_estado_solicitud_cotizacion.sql`

Se incorporaron ajustes para la Issue #86:

- Validaciones preventivas de identidad y duplicidad.
- Controles de trazabilidad mediante marcas de procedencia.
- Comprobaciones de dependencias en el rollback.
- Ajustes en las descripciones para respetar el límite de `varchar(100)`.

Por tanto, los scripts no son copias idénticas de los originales.

## 3. Catálogo propuesto

- Código del tipo: `EST_SOL_COT`.
- Área: `COTIZACIONES`.
- Nombre: Estado de solicitud de cotización.

Los nueve valores incluidos son:

| Código | Estado | Orden |
|---|---|---:|
| `BORRADOR` | Borrador | 1 |
| `PUBLICADA` | Publicada | 2 |
| `ABIERTA` | Abierta | 3 |
| `CERRADA` | Cerrada | 4 |
| `EN_EVALUACION` | En evaluación | 5 |
| `SELECCIONADA` | Seleccionada | 6 |
| `VALIDADA` | Validada | 7 |
| `DESIERTA` | Desierta | 8 |
| `CANCELADA` | Cancelada | 9 |

Estos valores son una propuesta heredada de la Issue #41 y permanecen pendientes de aprobación funcional. No deben considerarse una definición institucional definitiva.

## 4. Archivos del paquete

- `01_insert_estado_solicitud_cotizacion.sql`: inserción idempotente de los valores propuestos.
- `02_rollback_estado_solicitud_cotizacion.sql`: reversión controlada de los registros identificados con la marca de semilla.
- `03_verificacion_estado_solicitud_cotizacion.sql`: verificación de los nueve valores esperados, su estado y posibles duplicados.

## 5. Estado de validación local

Estas pruebas se hicieron con la versión anterior de la Issue #86
(archivos `01_insert.sql`, `02_rollback.sql` y `03_verification.sql`,
marca `[Semilla: issue #86 - EST_SOL_COT]`), reemplazada por la versión única.

### 5.1 Ambiente de pruebas

Las pruebas se realizaron sobre la base local:

- Base de datos: `parametros_issue41_test`.
- Motor: PostgreSQL 18.6 (Postgres.app).
- Esquema: `parametros`.

Se identificó el área `COTIZACIONES` previamente existente:

- ID local: 13.
- Nombre: Gestión de Cotizaciones.
- Código: `COTIZACIONES`.

Antes de la prueba no existía el tipo `EST_SOL_COT` ni sus nueve parámetros.

Los identificadores generados durante las pruebas son propios de la base local y no deben trasladarse a otros ambientes.

### 5.2 Revisión estática

Se revisaron los tres scripts:

- `01_insert.sql`: validación de identidad, detección de colisiones e inserción idempotente de valores faltantes.
- `02_rollback.sql`: validación de identidad y dependencias, conservación de registros preexistentes y eliminación selectiva de registros marcados como semillas de Issue #86.
- `03_verification.sql`: comprobación de identidad, parámetros esperados, estados, órdenes, registros adicionales y duplicados.

Se ajustó el rollback para conservar tipos y parámetros preexistentes sin marca de semilla.

También se modificó el verificador para distinguir parámetros creados por Issue #86 de parámetros preexistentes.

### 5.3 Verificación inicial

Se ejecutó `03_verification.sql` antes de la prueba de inserción.

Resultados:

| Elemento | Resultado |
|---|---|
| Área `COTIZACIONES` | 1 coincidencia exacta |
| Tipo `EST_SOL_COT` | No existía |
| Parámetros asociados | 0 |
| Parámetros adicionales | Ninguno |
| Duplicados | Ninguno |

Los resultados `REVISAR` y `TIPO_NO_EXISTE` correspondieron al estado inicial esperado.

### 5.4 Inserción inicial

Se ejecutó `01_insert.sql` dentro de una transacción de prueba controlada.

Resultado:

| Operación | Registros insertados |
|---|---:|
| Área `COTIZACIONES` | 0 |
| Tipo `EST_SOL_COT` | 1 |
| Parámetros | 9 |

El área existente fue reutilizada.

La verificación posterior confirmó:

- Una coincidencia exacta para el área.
- Una coincidencia exacta para el tipo.
- Nueve parámetros encontrados.
- Nueve parámetros activos.
- Códigos, nombres y órdenes coincidentes.
- Marca `[Semilla: issue #86 - EST_SOL_COT]` en los nueve parámetros.
- Ningún parámetro adicional.
- Ningún duplicado.

Los nueve parámetros obtuvieron el resultado `OK_SEMILLA`.

### 5.5 Segunda ejecución e idempotencia

Se ejecutó nuevamente `01_insert.sql` dentro de la misma transacción.

Resultado:

| Operación | Registros insertados |
|---|---:|
| Área | 0 |
| Tipo | 0 |
| Parámetros | 0 |

Se comprobó idempotencia secuencial: la segunda ejecución no produjo registros duplicados.

No se realizó una prueba de concurrencia.

### 5.6 Ejecución del rollback

Se ejecutó `02_rollback.sql` dentro de la transacción controlada.

Resultado:

| Operación | Registros eliminados |
|---|---:|
| Parámetros | 9 |
| Tipo `EST_SOL_COT` | 1 |
| Área `COTIZACIONES` | 0 |

El rollback eliminó exclusivamente los registros creados durante la prueba y conservó el área compartida.

### 5.7 Verificación posterior al rollback

Se ejecutó nuevamente `03_verification.sql`.

Resultados:

| Elemento | Resultado |
|---|---|
| Área `COTIZACIONES` | 1 coincidencia exacta |
| Tipo `EST_SOL_COT` | 0 coincidencias |
| Parámetros asociados | 0 |
| Parámetros adicionales | Ninguno |
| Duplicados | Ninguno |

Los resultados `REVISAR` para el tipo y `TIPO_NO_EXISTE` para los parámetros fueron los esperados después de la reversión.

### 5.8 Confirmación de reversión transaccional

La prueba completa se ejecutó mediante un archivo SQL temporal que integró los scripts dentro de una única transacción.

Al finalizar se ejecutó `ROLLBACK` de PostgreSQL.

La salida confirmó:

- Primera inserción: 1 tipo y 9 parámetros.
- Segunda inserción: 0 registros nuevos.
- Rollback del catálogo: 9 parámetros y 1 tipo eliminados.
- Área compartida: conservada.
- Transacción de prueba: revertida sin persistir cambios.

Los identificadores generados durante la prueba no constituyen datos persistentes.

### 5.9 Alcance y limitaciones

La prueba valida el escenario de creación del catálogo desde cero, reutilizando un área preexistente.

Todavía no se ha probado:

- Reutilización de un tipo preexistente.
- Conservación de parámetros preexistentes sin marca de semilla.
- Protección ante dependencias reales durante el rollback.
- Ejecuciones concurrentes.
- Compatibilidad en ambientes institucionales.

Los nueve estados continúan pendientes de aprobación funcional.

## 6. Conclusión técnica

El paquete cuenta con los tres scripts SQL y su documentación.

La revisión estática y las pruebas transaccionales locales permitieron comprobar:

- Identificación y reutilización del área institucional existente.
- Creación del tipo y sus nueve parámetros.
- Idempotencia ante una segunda ejecución consecutiva.
- Verificación de códigos, nombres, orden, estado y marcas de procedencia.
- Eliminación selectiva de los registros creados durante la prueba.
- Conservación del área compartida.
- Reversión completa de los cambios de prueba mediante `ROLLBACK`.

Los resultados validan el escenario de creación del catálogo desde cero. No representan una certificación de compatibilidad con ambientes institucionales ni cubren todos los escenarios de reutilización y concurrencia.

## 7. Pendientes y restricciones

- Confirmar la aprobación funcional de los nueve estados.
- Contrastar códigos y descripciones con el catálogo institucional.
- Validar las transiciones y reglas de negocio de la Issue #34.
- Probar la reutilización de tipos y parámetros preexistentes sin marca de semilla.
- Validar el comportamiento del rollback cuando existan dependencias reales.
- Evaluar posibles condiciones de concurrencia.
- Validar los registros existentes y sus dependencias antes de cualquier ejecución en ambientes compartidos.
- No trasladar identificadores locales a otros ambientes.
- No ejecutar scripts en ambientes institucionales sin autorización y validación previa.

La validación local realizada no sustituye la aprobación funcional ni las pruebas de integración en los ambientes correspondientes.
