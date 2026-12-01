# Estudio de especificaciones de agora_mid para la historia 1

Fecha de corte: 1 de diciembre de 2026. Alcance: solo planeación. No se modificó código ni specs de `agora_mid`.

Las rutas sin prefijo de repositorio son relativas a `agora_mid` (rama de referencia `feature/issue-79/implementacion-endpoints-registro-proveedores`). Ver la convención de referencias en `README.md`.

## 1. Método y lectura

- **Procedencia verificada en git (1 de diciembre):** el árbol está en `feature/issue-79/implementacion-endpoints-registro-proveedores`, que es la rama de referencia que indica el plan. Cinco de las specs leídas solo existen en esa rama (`caracterizacion-*`, `consulta-proveedor`, `cuenta-bancaria-proveedor`, `registro-proveedor-juridica`). Las specs `gestion-proveedores-crud-cliente` y `terceros-crud-cliente` son idénticas a `develop`. `registro-proveedor-natural` no coincide con `develop` (616 líneas agregadas y 150 eliminadas), así que la versión leída no está integrada.
- **Descripción de las specs vigentes** (`openspec/specs/`, 8 archivos): propósito, alcance y excluidos de cada una.
- **Descripción de los cambios activos** que aún no están archivados (`openspec/changes/implementar-registro-natural-dominio-1/` y `implementar-registro-juridico-dominio-1/`): proposal.
- **Búsqueda por palabras clave** en todo `agora_mid`: reintento, retry, backoff, idempotencia, timeout, reconciliación, y nombres de host de configuración.
- **Lectura completa** de dos specs, porque son las más cercanas a la historia 1:
  - `registro-proveedor-natural`: escritura en cascada, envelope, códigos HTTP y reglas de identidad.
  - `gestion-proveedores-crud-cliente`: plantilla del cliente HTTP al CRUD.
- **Lectura parcial** de `consulta-proveedor`: solo los requisitos de búsqueda y de avisos, porque sirve de modelo para listar y consultar detalle.
- **No leídas completas:** `caracterizacion-proveedor-natural`, `caracterizacion-proveedor-juridica`, `registro-proveedor-juridica`, `cuenta-bancaria-proveedor` y `terceros-crud-cliente`. Su descripción basta para decidir si cambian. Las reglas de escritura que la historia 1 necesita ya están en `registro-proveedor-natural`.

## 2. Política de reintento

**Respuesta corta:** no existe política de reintento automático en `agora_mid`. El MID no repite escrituras y el cliente HTTP hace una sola petición por invocación. La seguridad ante reintentos depende de que la escritura sea idempotente, y solo algunas lo son.

Evidencia:

| Fuente | Qué dice |
|---|---|
| `openspec/changes/archive/2026-11-19-agregar-servicio-terceros-crud/design.md`, línea 34 | "Reintentos, backoff, cache o circuit breaker" aparece como no objetivo. |
| `openspec/changes/archive/2026-11-23-refactorizar-peticiones-terceros-crud/design.md`, línea 40 | Mismo no objetivo. |
| `openspec/changes/archive/2026-11-23-registrar-proveedor-natural/design.md`, línea 186 | "No se reintenta automáticamente, se registra la etapa y se devuelve el error". |
| `openspec/specs/registro-proveedor-natural/spec.md`, sección de errores | "No repetir automáticamente una escritura confirmada". Un fallo tras una escritura exitosa responde `206`. |
| `openspec/specs/gestion-proveedores-crud-cliente/spec.md` | "Una sola petición por invocación, también cuando falle la decodificación de la respuesta". |
| `clients/http_client.go`, línea 38 | Cliente con `Timeout: 30 * time.Second`. La variable `HTTP_CLIENT_TIMEOUT` se retiró en el refactor del 23/11. |
| `services/write_resolver.go`, `config/relaciones.go` | El motor resuelve primero si el registro existe por clave natural (`numero + tipo_documento_id` en `datos_identificacion`) antes de crear. Por eso un reintento tras éxito parcial reutiliza el registro. |
| `openspec/specs/cuenta-bancaria-proveedor/spec.md`, línea 33 | "Segundo envío idéntico no crea ni actualiza". La idempotencia es por diseño del endpoint. |

Lo que esto implica para cotizaciones:

- **Actualizar borrador (PUT por id):** es idempotente. Repetir el mismo PUT deja el mismo estado.
- **Crear borrador (POST):** no es idempotente. `mst_solicitud_cotizacion` solo tiene `id`. `numero_solicitud`, `vigencia` y `consecutivo` viven en `hist_mst_solicitud_cotizacion` y son nullable en el DBML. No hay clave natural para detectar un borrador ya creado. Si el MF reintenta un POST que sí creó filas, se duplica el borrador.

Opciones para decidir con el equipo:

| Opción | Descripción | Costo |
|---|---|---|
| A. Clave de idempotencia | El MF genera un UUID por borrador y el MID busca por esa clave antes de crear. | Requiere una columna que el modelo no tiene. Es un cambio en el CRUD, que hoy no tiene cambios previstos. |
| B. Preflight de lectura | Antes de reintentar un POST, el MF (o el MID) lista los borradores del creador y busca uno reciente sin id conocido. | Sin cambios en el CRUD. Depende de la fuente de identidad (duda 8), que sigue abierta. Es más frágil. |
| C. Sin reintento automático | El MF muestra el error y el usuario decide. Un fallo a mitad de la cadena puede dejar filas huérfanas. | Ninguno en el código, pero exige una política de limpieza o de reanudación. |

Recomendación para discutir: B como mínimo, con el listado como preflight. Evaluar A con el equipo del CRUD si el listado no basta. La decisión queda abierta.

## 3. Inventario de specs

| Spec | Alcance | Endpoints o uso | Relación con historia 1 | Lectura |
|---|---|---|---|---|
| `registro-proveedor-natural` | Dominio 1 (`tercero` e identificación) | `POST /v1/proveedores/natural`, `PUT /v1/proveedores/natural/{terceroId}` | **Alta.** Es el patrón de escritura: envelope `utils_oas` v2, códigos 200/201/206, `Resultado.Creados/Reutilizados/Actualizados`, rama de identidad y ausencia de reintento. | Completa |
| `registro-proveedor-juridica` | Dominio 1 jurídico | `POST/PUT /v1/proveedores/juridica` | Baja. Replica al natural. | Descripción |
| `caracterizacion-proveedor-natural` | Dominio 2 | `POST` y `PUT` de caracterización | Baja. Muestra el PUT parcial y "crear o reutilizar" con `ProveedorWriteService`, que la historia 1 no usa. | Descripción |
| `caracterizacion-proveedor-juridica` | Dominio 2 jurídico | `POST` y `PUT` de caracterización | Baja. | Descripción |
| `cuenta-bancaria-proveedor` | Dominio 3 | `POST` y `PUT /v1/proveedores/cuenta-bancaria` | Nula. Escribe en `info_complementaria_tercero`, algo que la historia 1 no debe hacer. | Descripción |
| `consulta-proveedor` | Lectura agregada de proveedor | `POST /v1/proveedores/consulta` | **Media.** Modelo para la consulta de detalle: modo de búsqueda, `Fields`, 404 para inexistente y avisos `ambiguous_match`. | Parcial (requisitos) |
| `gestion-proveedores-crud-cliente` | Cliente HTTP del CRUD de proveedores | Interno | **Alta.** Es la plantilla directa del cliente del CRUD de cotizaciones. | Completa |
| `terceros-crud-cliente` | Cliente HTTP del CRUD de terceros | Interno | **Media.** La historia 1 lo necesita para validar que el responsable y el ordenador existen (solo lectura). | Descripción |

Cambios activos que aún no se archivan:

| Cambio | Qué toca | Riesgo para la historia 1 |
|---|---|---|
| `implementar-registro-natural-dominio-1` | `main.go`, `routers/router.go`, `utils/response.go`, `config.Load`, `clients`, `config`, `helper`, `responses` | Ambos cambios tocan los mismos archivos compartidos. Hay que fijar el orden de integración. Su motor de escritura es código portado desde `base_engine` (ver sección 6). |
| `implementar-registro-juridico-dominio-1` | `services/tercero_write.go`, `controllers/proveedor_natural.go`, `main.go`, `routers/router.go` | Igual que el anterior. |

No hay spec para el cliente de parámetros, aunque el código ya tiene `services/parametros.go` y `services/catalogos_validacion.go`. Tampoco hay spec para la configuración de hosts.

## 4. Afectación de specs existentes por la historia 1

| Spec o artefacto | ¿Cambia? | Motivo | Acción |
|---|---|---|---|
| `registro-proveedor-natural` | No | El contrato de proveedores no cambia. | Ninguna en la historia 1. Opcional: extraer el envelope de `utils_oas` v2 a una spec compartida para no duplicarlo en cada dominio. Esto no es necesario para empezar. |
| `registro-proveedor-juridica` | No | Igual. | Ninguna. |
| `caracterizacion-*` | No | Igual. | Ninguna. |
| `cuenta-bancaria-proveedor` | No | Igual. | Ninguna. |
| `consulta-proveedor` | No | La historia 1 solo toma el patrón de lectura. | Ninguna. |
| `gestion-proveedores-crud-cliente` | No | La historia 1 no escribe en proveedores. | Ninguna. |
| `terceros-crud-cliente` | No | La historia 1 solo lee terceros. | Verificar que `GetOne` y `GetAll` cubren la validación de existencia del responsable y del ordenador. |
| Configuración de hosts (`config/config.go`, `.env.example`, sin spec) | **Sí** | La historia 1 necesita `CotizacionesCrudHost` (variable `COTIZACIONES_CRUD_SERVICE`). Hoy no existe. | Agregar la clave y documentarla en la spec del cliente nuevo. |
| Clave de parámetros (`config/config.go`) | Verificar | `config.go` lee `parametros_crud_url` o `paramtroscrudhost`. La propuesta del cambio natural usa `ParamtrosCrudHost`. Eso parece una errata. | Confirmar el nombre canónico antes de escribir el cliente de parámetros. |

## 5. Specs que deben crearse

Cada capacidad nueva se escribe dentro de un cambio OpenSpec (`openspec/changes/<nombre>/specs/<capacidad>/spec.md`), y se archiva al terminar, siguiendo el procedimiento del plan (sección 5 de `plan.md`).

| Capacidad nueva | Contenido | Tomada de | Estado |
|---|---|---|---|
| `cotizaciones-crud-cliente` | Cliente HTTP para los recursos del CRUD de cotizaciones: `GetAll`, `GetOne`, `Post` y `Put`, con `context.Context`, host `CotizacionesCrudHost`, traducción de resultados (200–226, 204, rechazo, no decodificable, sin respuesta) y errores públicos neutros. | `gestion-proveedores-crud-cliente` | Lista para escribir. Sin bloqueo. |
| `parametros-crud-cliente` | Lectura de catálogos para enriquecer campos: estado, tipo de necesidad, forma de pago, medio de pago, tipo de contrato, CIIU y SNIES. Documenta lo que ya existe en `services/parametros.go`. | `terceros-crud-cliente` y el código existente | Lista para escribir. Confirmar la clave de configuración (sección 4). |
| `solicitud-cotizacion-borrador` | `POST` para crear y `PUT` para actualizar un borrador. Incluye: regla de omisión (campo omitido no cambia, `null` borra, `""` reemplaza), bloques A a F del payload, validación de existencia de responsable y ordenador por lectura, enriquecimiento con parámetros, respuesta enriquecida en POST y PUT, códigos 200/201/206/400/404/502/504, y ausencia de reintento automático. | `registro-proveedor-natural` (escritura y envelope) | Bloqueada por las decisiones de la sección 6. |
| `consulta-solicitud-cotizacion` | `GET` de listado con filtros (vigencia, unidad ejecutora, estado, tipo, búsqueda libre), paginación base 0, y `GET` de detalle con ítems, contratación y pago, segmentación, documentos e historial. Detalle inexistente responde 404 con envelope. | `consulta-proveedor` | Bloqueada por visibilidad (duda 9) y por la convención de ruta de lectura. |

Puntos que cada spec debe contener, por escenario WHEN/THEN:

- **`cotizaciones-crud-cliente`:** host ausente responde 500 sin petición; petición llega solo al host de cotizaciones; `Put` usa `PUT`, no `PATCH`; payload no serializable no hace petición; respuesta no decodificable se trata como fallo.
- **`parametros-crud-cliente`:** la búsqueda por `CodigoAbreviacion` con `Activo:true`; un catálogo que no responde es fallo y no ausencia; el enriquecimiento no crea parámetros.
- **`solicitud-cotizacion-borrador`:** POST válido crea y responde 201; PUT sobre borrador inexistente responde 404; campo omitido no se modifica; `""` reemplaza; `null` borra; responsable u ordenador inexistente no escribe; fallo parcial responde 206 con lo materializado; la respuesta de PUT tiene el objeto enriquecido.
- **`consulta-solicitud-cotizacion`:** paginación base 0; filtros vacíos equivalen a "todos"; detalle inexistente responde 404; datos de otras dependencias no aparecen si el rol no lo permite (pendiente).

Orden sugerido de cambios OpenSpec:

1. `cotizaciones-cliente-crud`: `cotizaciones-crud-cliente` y `parametros-crud-cliente`. Son la base de todo lo demás.
2. `crear-actualizar-borrador-cotizacion`: `solicitud-cotizacion-borrador`.
3. `consultar-solicitud-cotizacion`: `consulta-solicitud-cotizacion`.

Cada cambio sigue el procedimiento del plan: proposal, specs, design (con la decisión de idempotencia y el manejo de fallos), tasks con escenarios, verificación con `go build`, `go test` y `go vet`, archivo y actualización de `openspec/specs/`.

## 6. Bloqueos antes de escribir los specs de escritura

| Tema | Bloquea | Estado |
|---|---|---|
| Cronología de `forma_pago`: plan completo al inicio o pagos a medida | DTO de pagos en `solicitud-cotizacion-borrador`. Si los pagos llegan después, la creación no los incluye. | Abierto (decisión 1). |
| Idempotencia del POST (opciones A, B o C de la sección 2) | Diseño del manejo de fallos y de reintentos. | Abierto. |
| Fuente de la identidad del usuario (duda 8) | Auditoría (`usuario_creacion_id`), preflight de la opción B y la autorización de consultas. | Abierto (decisión 8). |
| Visibilidad del listado (duda 9) | Spec `consulta-solicitud-cotizacion`. | Abierto (decisión 8). |
| Tipos de `plan_accion`, `numero_necesidad` y `criterio_seleccion` (dudas 2, 4 y 5) | DTO de la necesidad. | Abierto (decisión 4). |
| Código del estado de borrador en `parametros` | Regla de que solo se editan borradores. Hoy no está documentado. | Pendiente de confirmar con el dueño de `parametros`. |
| Base del motor de escritura | El código de `clients`, `config`, `helper`, `responses` y el motor (`helper/write_engine.go`) está en la rama de referencia desde el commit `0daf1f1`. No está en `develop`. Se portó desde `base_engine/master`, según el proposal del cambio natural. La copia de la rama de referencia difiere de la de `base_engine/master` (30 líneas distintas en `write_engine.go`). El plan descartó `base_engine/*`. | Decidir si el motor portado se mantiene en la rama de referencia. Si se descarta, la historia 1 escribe su cliente sin el motor. |
| Verbo de actualización | `helper/write_engine.go` documenta `WriteVerbUpdate` como PATCH. El spec de proveedores exige PUT y prohíbe PATCH. | La historia 1 usa PUT. Confirmar cómo lo implementa el motor. |
| Convención de ruta de lectura | El listado puede ser `GET` con filtros en la query o `POST` como `consulta-proveedor`. | Decidir con el equipo de contratos. |

## 7. Discrepancias detectadas

- **Regla de omisión en PUT.** El spec de proveedores dice que los campos no enviados se conservan. La historia 1 introduce `null` que borra y `""` que reemplaza. Son reglas distintas. El spec de cotizaciones debe declarar la suya y no heredar la de proveedores sin aclararlo.
- **Errata en la clave de parámetros.** `ParamtrosCrudHost` aparece en la propuesta del cambio natural. `config.go` acepta `paramtroscrudhost`, y el spec de caracterización usa `PARAMETROS_CRUD_SERVICE`. Confirmar el nombre canónico.
- **Errata en `DigitoVerificacion`.** El spec de proveedores pide corregir `DigitoVerficacion` en `config/terceros/objetos_datos_identificacion.yaml`. Esa corrección sigue pendiente en el código base que se use.
- **Detalle inexistente.** `payloads.md` dice que la respuesta es "nula". La convención de `consulta-proveedor` es un 404 con envelope. Se recomienda el 404.
- **Procedencia del motor.** El spec de `registro-proveedor-natural` y el proposal del cambio natural dicen que el motor se reutiliza desde `base_engine`. En la rama de referencia, ese código ya está copiado. El plan descartó `base_engine/*` como fuente. Hay una tensión que decidir: si el motor copiado se conserva, la rama de referencia depende indirectamente del trabajo descartado.

## 8. Próximos pasos propuestos (solo planeación)

1. Decidir si el motor de escritura copiado desde `base_engine` se conserva en la rama de referencia, y confirmar el nombre de la clave de parámetros.
2. Resolver las decisiones de la sección 6, empezando por la cronología de `forma_pago` y la idempotencia.
3. Registrar en #83 el repositorio destino y la rama de referencia, como pide el plan.
4. Escribir el cambio `cotizaciones-cliente-crud` (proposal, specs, design, tasks), que no tiene bloqueos.
