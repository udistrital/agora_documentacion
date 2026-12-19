## Por qué

El esquema de `database/agora_cotizaciones.sql` (commit `a65bd66`) cambió dos cosas que el API de `cotizaciones_crud` todavía no expone:

- `hist_mst_cotizacion` tiene un campo nuevo, `estado_id integer NOT NULL`. Sin él, el API no puede guardar ni actualizar el histórico de cotizaciones con el esquema actual.
- Existe la tabla `hist_mst_cotizacion_estado_hist`, que registra cada cambio de estado de una cotización (responsable, justificación y estado). No tiene modelo, controlador ni ruta.

La base de datos de desarrollo está vacía, así que no hay migración de datos. El servicio y la base corren en 8085 y 5432.

## Qué cambia

- Agregar `estado_id` a `HistMstCotizacion` como campo obligatorio. Es un catálogo externo validado por middleware, así que este API no valida sus valores ni declara llave foránea.
- Crear el modelo, el controlador y la ruta `/hist_mst_cotizacion_estado_hist` para la tabla nueva. Su llave foránea es `hist_mst_cotizacion_id`.
- Regenerar las pruebas automatizadas con los scripts de `scripts/` y regenerar `routers/commentsRouter.go` y swagger con `bee`.
- Verificar el comportamiento en vivo y dejar los resultados en `agora_documentacion/docs/integracion-mid/commentarios/verificacion/verificacion_19-12-2026-01.md`.

## Fuera de alcance

- Validar los valores de `estado_id` en este API.
- Migrar datos existentes.
- Cambiar la tabla `documento`. El commit solo reordena sus columnas, y `models/documento.go` ya tiene `Nombre`.
- Modificar código de otras entidades.
