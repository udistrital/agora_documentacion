# Verificación 23-12-2026-01: listado de versiones de solicitud en CRUD (#107)

Verificación de los grupos 1 y 2 del plan
`plans/issue-107/listado-versiones-solicitud-crud/` en la rama
`feature/issue-107/listar-solicitud-priorizando-modificacion` de
`cotizaciones_crud`.

## Alcance y entorno

- Se probaron las consultas del listado contra PostgreSQL local (`cotizaciones_db`),
  usando la configuración local `.env`; no se registran credenciales.
- Se ejecutaron pruebas unitarias con base falsa y pruebas de integración con
  base de datos real.
- Los fixtures de integración se borran al finalizar cada prueba. La ejecución
  completa terminó sin errores de limpieza.
- No se midió rendimiento con `EXPLAIN (ANALYZE, BUFFERS)`; esa actividad
  permanece en el grupo 4 del plan.

## Consultas verificadas

- Modo `prioritaria`: selecciona `MODIFICANDO_SOL_COT` antes que la versión
  actual, `EN_REVISION_ORD_COT` antes que la versión actual cuando no hay una
  modificación, y usa `RegistroActual=true` como fallback.
- Integridad: devuelve conflicto cuando hay varias versiones activas entre los
  estados prioritarios, incluso si el conflicto queda fuera de la página
  solicitada; también detecta duplicados dentro del mismo estado.
- Modo `estados`: devuelve todas las versiones activas que coinciden, permite
  varias por maestro y no añade fallback a la versión actual.
- Orden y paginación: `Id desc`, `Total` calculado antes de paginar, páginas
  sucesivas y páginas vacías conservan el total correcto.
- Visibilidad y filtros: solicitante por creador del maestro; encargado por
  `OrdenadorGastoId` de la versión pertinente; vigencia, unidad, clasificación
  y búsqueda se aplican en el orden definido para cada modo.
- Parametrización: los valores, incluidos los estados y el texto de búsqueda,
  viajan como parámetros SQL; los modos y visibilidades son listas cerradas.
- DTO: las filas devueltas incluyen los campos requeridos por el listado y las
  fechas se serializan en `YYYY-MM-DD`.

## Pruebas ejecutadas

Con las variables `COTIZACIONES_CRUD_PG*` cargadas desde la configuración local:

```text
go test -count=1 ./...
```

Resultado: todos los paquetes pasan, incluidas las pruebas de integración
contra PostgreSQL.

Pruebas del endpoint y de las consultas del listado:

```text
go test -count=1 ./tests/integracion -run '^TestListadoVersiones' -v
```

Resultado: todas las pruebas de listado pasan. Se añadió
`TestListadoVersionesModoEstadosAplicaFiltrosPorVersion` para comprobar en
PostgreSQL la visibilidad y los filtros por versión también en modo `estados`.

También pasó:

```text
go test -count=1 ./tests/unitarias/modelos ./tests/unitarias/controladores
git diff --check
```

Durante la inicialización de los tests apareció el aviso de que
`conf/app.conf` no estaba presente en el directorio de tests; no afectó la
ejecución y todos los paquetes finalizaron con código de salida cero.

## Estado

Los grupos 1 y 2 del plan CRUD quedan verificados. Los grupos 3, 4 y 5 no se
declaran completados por esta verificación.
