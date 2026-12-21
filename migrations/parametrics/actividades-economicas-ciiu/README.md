# Actividades económicas (`CIIU`): Issue #91

## 1. Estado

| Ambiente | Situación |
|---|---|
| Pruebas | El catálogo existe desde el 2026-10-13: área `IT` y tipo `CIIU` (id 195) con 507 valores (ids 7431 a 7937), cargados con la versión del script de la Issue #26, sin la marca `[Semilla: issue #91]`. El cargue actual no cambia nada allí |
| Producción | Parámetros no tiene el tipo `CIIU`. Se crea en la migración |

Decisión del líder técnico (2026-12-17): **Parámetros `CIIU` es la fuente de V2**, la misma que usa Proveedores. No se duplica el catálogo. Core (`core.ciiu_subclase`, base `udistrital`) queda como origen de V1 para la migración.

## 2. Propósito

Catálogo de actividades económicas que la DIAN usa en el RUT. Lo referencian, sin llave foránea y en otras bases:

- Proveedores: `proveedores.actividad_economica_proveedor.actividad_economica_id`.
- Cotizaciones: `cotizaciones.solicitud_cotizacion_actividad_economica.actividad_economica_id`.

Basta una actividad en común para que un proveedor coincida con una solicitud.

## 3. Fuente

| Norma | Qué establece |
|---|---|
| [Resolución DIAN 139 de 2012](https://normograma.dian.gov.co/dian/compilacion/docs/resolucion_dian_0139_2012.htm) | CIIU Rev. 4 A.C. (2012). Incluía 7110, 8890, 6514, 1030 y 3210. No incluía 8340, 6602 ni 6717. Derogada desde el 2021-01-01 |
| [Resolución DIAN 114 de 2020](https://normograma.dian.gov.co/dian/compilacion/docs/resolucion_dian_0114_2020.htm) | Adopta la CIIU Rev. 4 A.C. (2020) del DANE (Resolución DANE 0549 de 2020) desde el 2021-01-01. Separa arquitectura (7111) e ingeniería (7112), abre la clase de guarderías (8891, junto a 8899) y reclasifica la capitalización (6514) |
| Resolución DIAN 1232 de 2022 | Divide 1030 en 1031, 1032 y 1033 (anotada en la compilación de la Resolución 114) |
| Resolución DIAN 86 de 2023 | Divide 3210 en 3211 y 3212 (anotada en la compilación de la Resolución 114) |

El catálogo tiene 507 códigos: 502 clases de la CIIU Rev. 4 A.C. vigente y 5 códigos propios de la DIAN para personas sin actividad económica (0010, 0020, 0081, 0082 y 0090).

## 4. Por qué Parámetros y no Core

| Hecho | Dato |
|---|---|
| Parámetros sigue la norma vigente | Incluye las divisiones de 2020, 2022 y 2023 |
| Core está desactualizado | Retiró 7110 y 6514 después de 2020, pero conserva 1030, 3210 y 8890 sin dividir |
| Coinciden casi por completo | 502 de 505 códigos de Core (pruebas). Los 3 que faltan están divididos en Parámetros |
| Cubre casi todo el uso de V1 | Producción, 2026-12-20: 97,5 % de 33.480 asociaciones de proveedores y 98,9 % de 8.363 de solicitudes |
| V2 ya lo usa | El MID valida `ActividadEconomicaId` contra Parámetros `CIIU`, en Proveedores y en Cotizaciones |

## 5. Equivalencias para la migración de V1

Decisión del líder técnico (2026-12-20). Solo aplica a la migración: no cambia datos de V1 ni este catálogo.

Origen en V1 (base `udistrital`): `agora.proveedor_actividad_ciiu.id_subclase` y `agora.objeto_cotizacion_actividad_ciiu.subclase`, texto de 4 caracteres sin llave foránea.

| Código en V1 | Proveedores | Solicitudes | En V2 | Por qué |
|---|---:|---:|---|---|
| Cualquiera de los 507 | 32.652 | 8.270 | El mismo código | Existe en el catálogo vigente |
| 7110 | 751 | 88 | 7111 y 7112 | La Resolución 114 de 2020 lo separó. V1 no guarda si era arquitectura o ingeniería; con los dos no se pierde ninguna coincidencia. En V1 se registra hasta 2022 |
| 3210 | 5 | 2 | 3211 y 3212 | Dividido por la Resolución 86 de 2023. Mismo criterio |
| 1030 | 1 | 0 | 1031, 1032 y 1033 | Dividido por la Resolución 1232 de 2022. Mismo criterio |
| 8890 | 14 | 0 | 8899 | La Resolución 114 de 2020 lo separó en 8891 (guarderías) y 8899 (otras actividades de asistencia social). Guarderías es una parte pequeña de 8890; asignarla a todos crearía coincidencias falsas. En V1, 8891 nunca se usa |
| 6514 | 1 | 0 | No se copia | Retirado en 2020, sin destino único |
| 8340, 6602, 6717 | 5 | 0 | No se copia | No existen en la norma de 2012 ni en la de 2020 |
| "00" y vacío | 51 | 3 | No se copia | No son códigos |
| Solicitud sin ninguna actividad | | 26 | Sin actividad | Ya está así en V1. Registro histórico |

Reglas complementarias:

- Si el proveedor ya tiene alguno de los códigos nuevos, solo se agregan los que faltan (15 proveedores tienen 7110 junto con 7111 o 7112).
- Los 57 proveedores y las 3 solicitudes de los casos que no se copian no tienen otra actividad. Se migran sin actividad, para no perder el registro; a los proveedores se les pide actualizarla.
- Las solicitudes sin actividad se migran como registro histórico. La actividad obligatoria aplica al crear una solicitud nueva.
- Los conteos son de producción al 2026-12-20. Se recalculan al migrar: V1 sigue registrando 8890 y proveedores sin actividad.
- Los ids de destino se resuelven por `codigo_abreviacion` dentro del tipo `CIIU`, nunca con ids fijos.

## 6. Scripts

| Archivo | Qué hace |
|---|---|
| `01_insert_actividades_economicas_ciiu.sql` | Crea el área `IT` si falta, el tipo `CIIU` y los valores que no existan, con la marca `[Semilla: issue #91]`. Valida la identidad del área y del tipo. Asigna los ids en el orden del catálogo. Una segunda ejecución no cambia nada |
| `02_rollback_actividades_economicas_ciiu.sql` | Elimina solo lo marcado. Se cancela si hay duplicados o dependencias en `parametros`. El tipo y el área solo se borran si tienen la marca y quedan vacíos |
| `03_verificacion_actividades_economicas_ciiu.sql` | Solo lectura: conteos (1 / 1 / 507), muestra de códigos, duplicados, conteo por sección, largo máximo de 150, identidad y procedencia |

## 7. Rollback y dependencias

El rollback no puede ver Proveedores ni Cotizaciones, que guardan estos ids sin llave foránea en otras bases. No ejecutarlo donde ya haya asociaciones. Antes, confirmar en solo lectura que estas consultas devuelven 0:

```sql
-- Base de Proveedores
SELECT COUNT(*) FROM proveedores.actividad_economica_proveedor
WHERE actividad_economica_id IN (<ids del tipo CIIU marcados [Semilla: issue #91]>);

-- Base de Cotizaciones
SELECT COUNT(*) FROM cotizaciones.solicitud_cotizacion_actividad_economica
WHERE actividad_economica_id IN (<ids del tipo CIIU marcados [Semilla: issue #91]>);
```

En pruebas el rollback no borra nada, porque ningún valor tiene la marca.

## 8. Pruebas

En una base local de PostgreSQL 17, con una copia de Parámetros sin el catálogo y otra con el catálogo de pruebas:

| Caso | Resultado |
|---|---|
| Sin tipo `CIIU`, con el área (como producción) | Crea el tipo y 507 valores marcados, con ids en el orden del catálogo |
| Sin tipo ni área | Crea área, tipo y 507 valores; el rollback borra los tres |
| Segunda ejecución | Sin cambios |
| Verificación | 1 / 1 / 507, 0 duplicados, identidad `OK`, 507 con la marca |
| Rollback con un parámetro hijo | Se cancela sin borrar nada |
| Rollback | Borra los 507 valores y el tipo; conserva el área compartida. La segunda vez no hay nada que revertir |
| Con el catálogo de pruebas (sin marca) | El cargue no inserta nada y el rollback no borra nada |

## 9. Pendiente

- Ejecutar los scripts en producción.
- Comprobar que el MID y el cliente de V2 muestran una solicitud sin actividad.
- Aplicar las equivalencias de la sección 5 en el script de migración de datos de V1, cuando se defina su issue.
