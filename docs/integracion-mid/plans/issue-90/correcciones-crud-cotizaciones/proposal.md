# Proposal

## Why

El CRUD de cotizaciones (`cotizaciones_crud`) tiene cinco comportamientos que el contrato del MID no puede aceptar. `usuario_creacion_id` se puede cambiar por PUT, así que deja de ser un dato de auditoría confiable. Un PUT sin `activo` ni `usuario_modificacion_id` escribe valores cero en la base. La paginación inválida responde 200 con datos. Un filtro con un campo inexistente responde 500 con HTML. Los filtros no aceptan `|` como separador de valores ni como OR. Estos comportamientos se confirmaron en la verificación del 3 de diciembre (`commentarios/verificacion/verificacion_03-12-2026.md`) y se acordaron como cambios en el comentario de la misma fecha (`commentarios/comment_03-12-2026.md`).

## What Changes

- **`UsuarioCreacionId` inmutable cuando no es null.** Se quita de las columnas por defecto de `UpdateXById` en los 20 modelos que la incluyen. Si el registro almacenado tiene un valor no null, el PUT ignora el cambio y responde 200 con el registro sin modificar. Si el valor almacenado es null, el PUT puede asignarlo una sola vez. Las pruebas de mutabilidad introducidas en los commits `80cd4da`, `90648fb` y `bc88fad` se cambian para reflejar esta regla.
- **PUT sin `Activo` ni `UsuarioModificacionId`.** Si el cuerpo omite estos campos, el PUT toma sus valores del registro almacenado. No se exigen en el cuerpo y no se escriben valores cero. Se aplica a `validacion_ordenador` y a los demás recursos con columnas NOT NULL sin valor por defecto.
- **Paginación inválida responde 400.** `limit` debe ser entero no negativo, donde 0 significa sin límite, y `offset` entero no negativo. Sin parámetros, los valores por defecto (10 y 0) no cambian.
- **Filtro con campo inexistente responde 400 en JSON.** El nombre de campo de `query` se valida contra el modelo antes de consultar la base.
- **`|` separa valores en `__in`.** Por ejemplo, `Id__in:1|2`.
- **`|` como OR en `__contains` e `__icontains`.** Por ejemplo, `Titulo__icontains:verif|hola` devuelve los registros que contienen cualquiera de los dos textos.
- **Escape `\|`.** Un `|` literal dentro de un valor se escribe como `\|`.
- **Los cambios se aplican con scripts en `cotizaciones_crud:scripts/`.** Ningún cambio al código de los recursos se hace a mano. Cada script sigue el patrón de `cotizaciones_crud:scripts/corregir_sort`.

**BREAKING**: la paginación inválida pasa de 200 a 400. Los clientes que envían `limit`, `offset` o ambos con valores no válidos deben corregirse. `agora_mid` se revisa antes del despliegue.

El PUT que intenta cambiar `usuario_creacion_id` sobre un registro con valor no null pasa a responder 200 sin aplicar el cambio. Este cambio es silencioso: el cliente no recibe error. Se documenta en Swagger y en el contrato del MID.

## Capabilities

### New Capabilities

Ninguna. El cambio no crea capacidades nuevas.

### Modified Capabilities

Ninguna. Por indicación del usuario, este cambio no mantiene specs. El comportamiento contractual queda descrito en este proposal y en `design.md`. Si más adelante el equipo quiere specs, se crea un cambio aparte.

Este cambio no incluye `.openspec.yaml`, porque el repositorio no tiene raíz de OpenSpec (`openspec context` responde `no_openspec_root` en `cotizaciones_crud` y en `agora_documentacion`).

## Impact

- **Código generado por scripts:** `cotizaciones_crud:models/` (22 modelos: columnas de `UpdateXById`, bucle de filtros, archivo nuevo `filtros.go`), `cotizaciones_crud:controllers/` (20 controladores: paginación, PUT de auditoría, archivo nuevo `paginacion.go`), `cotizaciones_crud:tests/` (pruebas de mutabilidad).
- **Scripts nuevos:** `cotizaciones_crud:scripts/corregir_auditoria`, `corregir_paginacion` y `corregir_filtros`, con sus pruebas y fixtures.
- **APIs:** la paginación inválida cambia de 200 a 400 en los 20 recursos. El PUT de `usuario_creacion_id` cambia de dato escrito a ignorado, sin cambio de código de respuesta.
- **Base de datos:** ninguna migración. El cambio no altera el esquema.
- **Clientes:** `agora_mid` debe revisarse por paginación inválida y por envío de `UsuarioCreacionId` en el PUT.
- **Fuera de alcance:** búsqueda libre con OR entre campos del listado de solicitudes, filtro por tipo de bien o servicio y su endpoint `por-tipo`. Dependen de decisiones del equipo del CRUD.
