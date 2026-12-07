# Proposal

## Why

El CRUD de cotizaciones (`cotizaciones_crud`) corrigió cinco comportamientos que el contrato del MID no admite. Esos cambios se aplicaron con scripts reproducibles en `cotizaciones_crud:scripts/`. El CRUD de personas (`gestion_personas_crud`) tiene los mismos patrones en sus 12 recursos y sigue con los comportamientos originales: el PUT cambia `usuario_creacion_id` cuando ya tiene valor, la paginación inválida responde 200, un filtro con campo inexistente hace panic y responde 500 con HTML, y los filtros no reconocen `|`.

Este cambio trae los scripts de cotizaciones a personas y los ejecuta sobre su código. Así personas queda con el mismo comportamiento de auditoría, paginación y filtros que cotizaciones.

## What Changes

- **Scripts traídos desde `cotizaciones_crud:scripts/`:** `corregir_auditoria`, `corregir_paginacion` y `corregir_filtros`, con sus fixtures y pruebas. Los tres scripts se copian sin cambios de comportamiento. Solo se ajustan las referencias a rutas y nombres del repositorio de personas.
- **Generador de pruebas actualizado:** `gestion_personas_crud:scripts/generar_pruebas` recibe los generadores de auditoría, paginación y filtros que ya usa cotizaciones (`auditoria.go`, `paginacion.go`, `filtros.go`), y los helpers y la plantilla de `capas.go` y `main.go` que esos generadores necesitan.
- **Prerrequisito de filtros:** `gestion_personas_crud:models/errores_filtro.go` con `ErrFiltroInvalido`, igual que en cotizaciones. El script `corregir_filtros` lo requiere.
- **Auditoría del PUT:** `usuario_creacion_id` deja de enviarse en el UPDATE cuando el registro ya tiene valor. `activo` y `usuario_modificacion_id` conservan su valor almacenado cuando el cuerpo no los envía. Se aplica a los 12 modelos con `UsuarioCreacionId`.
- **Paginación inválida responde 400:** `limit` y `offset` no enteros o negativos responden 400 en JSON. `limit=0` significa sin límite. Sin parámetros, los valores por defecto (10 y 0) no cambian. Se aplica a los 12 controladores con `GetAll`.
- **Filtros:** un campo inexistente responde 400 en JSON. `|` separa valores en `__in`, y funciona como OR en `__contains` e `__icontains`. `\|` escribe un `|` literal.

**BREAKING:** la paginación inválida pasa de 200 a 400, y un PUT que intenta cambiar `usuario_creacion_id` sobre un registro con valor responde 200 sin aplicar el cambio. El alcance es solo el CRUD de personas. No se verifica ni se ajusta ningún cliente.

## Capabilities

### New Capabilities

Ninguna. El cambio no crea capacidades nuevas.

### Modified Capabilities

Ninguna. Por indicación del usuario, este cambio no modifica specs. El comportamiento contractual queda descrito en este proposal y en `design.md`.

Este cambio no crea `openspec/` dentro de `gestion_personas_crud`. El repositorio no tiene raíz de OpenSpec, y el usuario eligió planear fuera del repositorio de código, igual que el plan de cotizaciones.

## Impact

- **Código generado por scripts:** `gestion_personas_crud:models/` (12 modelos, bucle de filtros, archivo nuevo `filtros.go`, archivo nuevo `errores_filtro.go`), `gestion_personas_crud:controllers/` (12 controladores: paginación, PUT de auditoría, archivo nuevo `paginacion.go`, documentación de `@Param query`), `gestion_personas_crud:tests/` (pruebas generadas).
- **Scripts nuevos en personas:** `gestion_personas_crud:scripts/corregir_auditoria`, `corregir_paginacion` y `corregir_filtros`. `scripts/generar_pruebas` se actualiza.
- **APIs:** la paginación inválida cambia de 200 a 400 en los 12 recursos. El PUT de `usuario_creacion_id` deja de cambiarlo, sin cambio de código de respuesta.
- **Base de datos:** ninguna migración. El esquema `proveedores` de la base `postgres` en `agora_db` (`localhost:5432`) no cambia. Tiene 12 tablas.
- **Fuera de alcance:** el script `usuario_creacion` ya aplicado, `corregir_sort`, `validar_id`, `validar_obligatorios`, `errores_persistencia` y `migrar_opcionales` no cambian. La rama de personas (`feature/issue-90/sync-cotizaciones`, en `ebbe71b`) se conserva con el revert de `Documento`, como decidió el usuario.
