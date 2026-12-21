# Núcleos básicos del conocimiento (`SNIES`): Issue #91

## 1. Estado

| Ambiente | Situación |
|---|---|
| Pruebas | El área `SNIES` existe desde el 2026-10-29 (Issue #50) con 8 áreas de conocimiento y 69 núcleos, sin marca de procedencia. El cargue de esta carpeta aún no se ha ejecutado allí |
| Producción | Parámetros no tiene el área `SNIES`. Se crea con los 55 núcleos en la migración |

Decisión del líder técnico (2026-12-18): **alinear el SNIES de Parámetros con los 55 núcleos básicos del conocimiento** en 8 áreas, que es la referencia que usa V1 (`core.snies_nucleo_basico`, base `udistrital`) y la oficial.

## 2. Propósito

Catálogo de núcleos básicos del conocimiento, agrupados por área. Lo referencian, sin llave foránea y en otras bases:

- Cotizaciones: `cotizaciones.solicitud_cotizacion_nucleo_basico.nucleo_basico_id` (profesión que exige una solicitud de servicios).
- Proveedores: `proveedores.titulo_proveedor_natural.nucleo_basico_conocimiento_snies_id` (núcleo de cada título del proveedor, obligatorio).

## 3. Fuente

| Fuente | Qué establece |
|---|---|
| [Glosario del Ministerio de Educación](https://www.mineducacion.gov.co/1621/article-136496.html) y [Glosario del SNIES](https://snies.mineducacion.gov.co/portal/DOCUMENTOS/Glosario/) | Definen el núcleo básico del conocimiento e indican que existen 55 |
| [Resolución ICFES 395 de 2018](https://normograma.com/documentospdf/icfes2024/compilacion/docs/resolucion_icfes_0395_2018.htm), anexo | Lista oficial de áreas y núcleos del SNIES: 55 núcleos en 8 áreas, con los nombres compuestos (por ejemplo "SOCIOLOGÍA, TRABAJO SOCIAL Y AFINES") y Música |

## 4. Por qué 55 núcleos y no los 69 actuales

| Hecho | Dato |
|---|---|
| Core es la referencia oficial | Sus 55 núcleos coinciden en código y nombre con el anexo del ICFES, salvo Educación (330 en Core, 313 en el ICFES) y una errata de Core en el 821 ("ADMNISTRATIVA") |
| El SNIES de pruebas no lo es | La Issue #50 partió 15 núcleos compuestos en 30 nombres que no son núcleos oficiales y omitió Música |
| Origen de los 69 | La Issue #50 citó el [Glosario del SNIES](https://snies.mineducacion.gov.co/portal/DOCUMENTOS/Glosario/), que dice "existen 55 núcleos básicos del conocimiento". Su tabla escribe varias áreas como texto corrido separado por comas, no incluye Música y separa "Optometría" de "Otros Programas de Ciencias de la Salud". Los 69 salen de partir ese texto por comas |
| Todo el uso de V1 tiene destino | En producción, todos los núcleos usados existen en Core |
| Core agrega dos valores que no son núcleos | 0 "NO APLICA" y 49207 "BACHILLER ACADÉMICO". No se cargan en Parámetros (ver sección 5) |

## 5. Equivalencias para la migración de V1

Decisión del líder técnico (2026-12-20). Solo aplica a la migración: no cambia datos de V1 ni este catálogo.

Origen en V1 (base `udistrital`): `agora.objeto_cotizacion_nucleo_basico.nucleo` (solicitudes, sin llave foránea) y `agora.informacion_persona_natural.id_nucleo_basico` (personas naturales, con llave foránea a Core).

| Caso en V1 (producción) | Registros | En V2 | Por qué |
|---|---:|---|---|
| Núcleo de los 55, en solicitudes | 600 asociaciones | El mismo núcleo en Parámetros | Coincide con la referencia oficial |
| Núcleo de los 55, en personas naturales | 15.075 | Título con el mismo núcleo | Coincide con la referencia oficial |
| 0 "NO APLICA", en solicitudes | 993 solicitudes | Sin núcleo | Significa "no exige profesión"; 991 son de servicios o mixtas. En V2 el tipo de necesidad distingue servicios de bienes, y el MF ya trata "NO_APLICA" como "no filtra por idoneidad" |
| 0 "NO APLICA", en personas naturales | 6.233 | Sin título profesional | No es un núcleo del SNIES. En V2 cada título exige núcleo |
| 49207 "BACHILLER ACADÉMICO" | 1.394 | Sin título profesional | El bachillerato no es educación superior y no está entre los 55 núcleos. 1.389 no tienen profesión escrita |
| Vacío, en personas naturales | 105 | Sin título profesional | No hay dato (todas de 2018) |

Reglas complementarias:

- El núcleo de destino se busca por nombre dentro del área; los núcleos creados por el cargue indican en la descripción el id de Core al que equivalen. Educación es el 330 de Core.
- Costo de "NO APLICA": se confunde con 29 solicitudes de servicios o mixtas que en V1 no tienen núcleo.
- Costo de "BACHILLER ACADÉMICO": se pierde esa marca, que no sirve para buscar proveedores.
- Los conteos son de producción al 2026-12-20. Se recalculan al migrar: V1 sigue registrando 0 y 49207.
- Nunca se usan ids fijos de Parámetros.

## 6. Scripts

| Archivo | Qué hace |
|---|---|
| `insert_snies.sql` | Valida la identidad del área y de las 8 áreas de conocimiento, y que ningún código esperado exista con otro nombre. Conserva los 39 núcleos que coinciden, crea los 15 compuestos y Música con la marca `[Semilla: issue #91]` y la equivalencia con Core, e inactiva sin borrar los 30 nombres partidos, marcándolos `[Inactivado: issue #91]`. Donde no existe el área (producción) crea solo los 55. Una segunda ejecución no cambia nada |
| `rollback_snies.sql` | Valida duplicados y dependencias en `parametros`. Reactiva lo inactivado, borra solo lo marcado y elimina el tipo y el área solo si tienen la marca y quedan vacíos |
| `check_snies.sql` | Solo lectura: conteos, los 55 esperados, activos fuera de la referencia, repetidos, identidad de las 8 áreas, procedencia y largos |

## 7. Rollback y dependencias

El rollback no puede ver Cotizaciones ni Proveedores, que guardan estos ids sin llave foránea en otras bases. No ejecutarlo donde ya haya asociaciones con los núcleos creados. Antes, confirmar en solo lectura que estas consultas devuelven 0:

```sql
-- Base de Cotizaciones
SELECT COUNT(*) FROM cotizaciones.solicitud_cotizacion_nucleo_basico
WHERE nucleo_basico_id IN (<ids marcados [Semilla: issue #91]>);

-- Base de Proveedores
SELECT COUNT(*) FROM proveedores.titulo_proveedor_natural
WHERE nucleo_basico_conocimiento_snies_id IN (<ids marcados [Semilla: issue #91]>);
```

El cargue en pruebas inactiva los 30 nombres partidos. Al 2026-12-17, la Issue #105 reporta 0 filas en `solicitud_cotizacion_nucleo_basico`, y el MF de Cotizaciones muestra solo núcleos activos.

## 8. Pruebas

En una base local de PostgreSQL 17, con una copia del esquema de pruebas:

| Caso | Resultado |
|---|---|
| Sin SNIES (como producción) | Crea el área, 8 áreas de conocimiento y 55 núcleos marcados, con ids en orden; verificación 55 y 8 `OK` |
| Segunda ejecución | Sin cambios |
| Rollback con un núcleo hijo | Se cancela sin borrar nada |
| Rollback | Borra los 55 núcleos, las 8 áreas de conocimiento y el área. La segunda vez no hay nada que revertir |
| Con el SNIES de pruebas (69 sin marca) | Crea 16 e inactiva 30: quedan 55 activos (39 sin marca y 16 marcados); verificación 55 y 8 `OK` |
| Rollback sobre el caso anterior | Reactiva 30 y borra 16; los núcleos quedan iguales al original |
| Código esperado con otro nombre | El cargue se cancela |

## 9. Pendiente

- Ejecutar los scripts en pruebas (de 69 a 55 núcleos activos) y en producción.
- Aplicar las equivalencias de la sección 5 en el script de migración de datos de V1, cuando se defina su issue.
