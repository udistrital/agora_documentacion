# Registro de proveedores en Ágora MID: avances y patrones reutilizables

Revisión de issues y comentarios de implementación, con corte al
30 de noviembre de 2026. Estos hallazgos sirven como patrón para Cotizaciones;
no implican que los endpoints de proveedores sean los contratos del dominio
Cotizaciones.

## Estado real según comentarios recientes

### Resumen cronológico de issues

| Issue | Qué aporta al plan | Estado/evidencia a la fecha de corte |
|---|---|---|
| [#23 — MID de registro de personas](https://github.com/udistrital/agora_documentacion/issues/23) | Antecedente del servicio anterior de registro. | Cerrada; consultar solo como historial, no como contrato actual. |
| [#29 — Contrato de estructuras](https://github.com/udistrital/agora_documentacion/issues/29) | Acuerdo inicial entre cliente y MID. | Cerrada; los specs actuales de `agora_mid` son más recientes. |
| [#65 — CRUD de proveedores dentro de `agora_mid`](https://github.com/udistrital/agora_documentacion/issues/65) | Propiedad de campos, reglas de escritura, reintentos y errores parciales. | Abierta; comentarios técnicos amplían los checkboxes. |
| [#66 — Integración E2E aislada](https://github.com/udistrital/agora_documentacion/issues/66) | Matriz de pruebas y entorno reproducible con CRUDs y bases locales. | Abierta; el último avance todavía reporta casos E2E por completar. |
| [#75 — Integración con formularios](https://github.com/udistrital/agora_documentacion/issues/75) | Lectura, guardado parcial, actualización y recuperación en el MF. | Abierta; comentarios aclaran la ruta real y el origen de los datos. |
| [#79 — Endpoints de registro/actualización](https://github.com/udistrital/agora_documentacion/issues/79) | Secuencia natural/jurídica, cuenta bancaria y consulta agregada. | Abierta; los últimos comentarios reportan hitos implementados y probados. |
| [#81 — Validaciones y persistencia del CRUD](https://github.com/udistrital/agora_documentacion/issues/81) | Semántica de campos opcionales, IDs, auditoría y pruebas. | Abierta; el último comentario cambia el comportamiento de `UsuarioCreacionId`. |
| [#85 — Caracterización e integración MF](https://github.com/udistrital/agora_documentacion/issues/85) | Trabajo posterior que conecta caracterización natural/jurídica con formularios. | Abierta; comentario reciente identifica formatos históricos de `Dato`. |

### [#79 — Registro y actualización en MID](https://github.com/udistrital/agora_documentacion/issues/79)

La issue continúa abierta. Su implementación está en el PR #7 de `agora_mid`
(rama `feature/issue-79/implementacion-endpoints-registro-proveedores`), abierto
a la fecha de corte. Aunque sus subtareas están marcadas, los criterios
de aceptación no aparecen cerrados; por tanto, distinguir avance reportado de
integración aprobada.

- La especificación
  `agora_mid:openspec/specs/registro-proveedor-natural/spec.md`
  describe `POST /v1/proveedores/natural`, búsqueda de identificación,
  propagación de IDs, validación de errores de lectura y respuesta 200/201
  según si se creó algún registro.
- El comentario de [dominio jurídico](https://github.com/udistrital/agora_documentacion/issues/79#issuecomment-7231035817)
  reporta `POST /v1/proveedores/juridica/caracterizacion` y dos variantes de
  PUT, por tercero y por proveedor.
- El comentario más reciente, [dominio 3 y consulta agregada](https://github.com/udistrital/agora_documentacion/issues/79#issuecomment-7265442872),
  reporta `POST /v1/proveedores/cuenta-bancaria`,
  `PUT /v1/proveedores/cuenta-bancaria/{terceroId}` y
  `POST /v1/proveedores/consulta`, además de baja lógica y consulta del estado
  agregado. Declara pruebas E2E para ese avance.
- Ese mismo comentario relaciona cuenta bancaria, contacto de propósito
  `PAGOS` e información complementaria del tercero. El MID no crea el tercero
  ni el proveedor en este dominio; esos IDs vienen de dominios anteriores.

#### Secuencias y contratos reportados

1. **Natural:** `POST /v1/proveedores/natural`. El spec dice que consulta
   identificación activa por número (como string), tipo de documento y activo.
   Si la lectura falla, detiene el flujo sin escrituras. Si no existe,
   crea tercero y después identificación; si existe, actualiza conservando ID
   y campos no enviados; finalmente reutiliza o crea el proveedor.
2. **Jurídica:** `POST /v1/proveedores/juridica/caracterizacion` y actualizaciones
   por `terceroId` o `proveedorId`; caracterización del representante y de la
   empresa, manteniendo el tercero/NIT en el dominio 1.
3. **Cuenta bancaria (dominio 3):** `POST /v1/proveedores/cuenta-bancaria` y
   `PUT /v1/proveedores/cuenta-bancaria/{terceroId}`; usa IDs de dominios
   anteriores y actualiza cuenta, contacto `PAGOS` e información
   complementaria.
4. **Consulta agregada:** `POST /v1/proveedores/consulta`; el comentario de
   #79 la describe por `TerceroId` o documento e incluye avance estructural
   (`Faltantes`, `Detalle`).

En el flujo descrito por el spec, HTTP 201 significa que la cadena creó al
menos un registro; HTTP 200 que todos existían aunque se actualicen. El error
después de una escritura no se disfraza de éxito y la escritura confirmada no
se repite automáticamente. Aplicar esa regla a Cotizaciones requiere
aprobación explícita: puede no ser el contrato correcto para todas las
operaciones.

**Ruta verificada:** el MID usa el plural `/v1/proveedores/...`. El router de la
rama `feature/issue-79/implementacion-endpoints-registro-proveedores` de `agora_mid`
registra `/v1/proveedores/consulta` y no registra la forma singular. El cliente del MF
llamaba la singular (`POST /v1/proveedor/consulta`) en `develop` y en `feature/issue-67`.
El commit `5cfece0` de `feature/issue-67` la cambió al plural, y ya no queda la forma
singular en `src`. También hay una diferencia de contrato: #75 consulta por
ID de proveedor (`{"id": 1}`) y #79 consulta por `TerceroId` o documento. Son
operaciones distintas aunque compartan nombre; no reutilizar el cliente de #75 sin
revisar su cuerpo.

### [#85 — Caracterización e integración con el MF](https://github.com/udistrital/agora_documentacion/issues/85)

Issue nueva y abierta, con pruebas e integración natural/jurídica pendientes.
El comentario más reciente del 30 de noviembre
([formatos históricos de `info_complementaria_tercero`](https://github.com/udistrital/agora_documentacion/issues/85#issuecomment-7287335136))
detecta que el campo `Dato` tiene formas históricas distintas por grupo
(`{"dato":...}`, `{"value":...}` y escalares). El MID debe normalizar el
contrato de su API sin romper la serialización que esperan consumidores
existentes de `terceros_crud`.

### [#75 — Integración de los formularios con el MID](https://github.com/udistrital/agora_documentacion/issues/75)

La issue sigue abierta. Su comentario de flujo
([consulta y persistencia PN/PJ](https://github.com/udistrital/agora_documentacion/issues/75#issuecomment-7099744718))
documenta consulta por ID del proveedor, `POST /v1/proveedores/consulta` (el MF la llamaba
en singular hasta el commit `5cfece0`; ver la sección de ruta verificada más arriba),
recuperación del payload desde el servidor y no confiar en `localStorage` como
fuente de persistencia. El cuerpo marca muchas subtareas como hechas, pero los
escenarios y criterios de aceptación siguen pendientes; confirmar PR y pruebas.

### [#66 — Integración E2E aislada](https://github.com/udistrital/agora_documentacion/issues/66)

El comentario del 26 de noviembre
([avance E2E](https://github.com/udistrital/agora_documentacion/issues/66#issuecomment-7188264421))
dice que el entorno Docker aislado y los PUT/PATCH parciales estaban preparados,
pero aún estaban pendientes el registro y actualización integrales mediante
MID, verificación de persistencia/lectura posterior, errores, idempotencia y
evidencias. Es un ejemplo concreto de por qué las subtareas marcadas no bastan.
La issue prescribe payloads sintéticos y comprobación directa en las bases
locales. El entorno descrito contiene cinco servicios: dos PostgreSQL
separados (gestión y terceros), `gestion_personas_crud`, `terceros_crud` y
`agora_mid`; el test debe impedir que las escrituras salgan de ese montaje.

### [#65 y #81 — Reglas del CRUD de proveedores](https://github.com/udistrital/agora_documentacion/issues/65)

- #65 define prevalidación de campos, ownership de datos, relaciones y
  protección ante escrituras parciales; su comentario
  [206/502/504](https://github.com/udistrital/agora_documentacion/issues/65#issuecomment-6865147103)
  describe una taxonomía para error de escritura parcial frente a fallos en
  lectura/prevalidación.
- La actualización del 30 de noviembre en
  [#81](https://github.com/udistrital/agora_documentacion/issues/81#issuecomment-7292340657)
  permite modificar `UsuarioCreacionId` por PUT y reporta `go test ./...`
  exitoso. No asumir que ese campo es inmutable en Cotizaciones: decidirlo
  explícitamente con #78 y el contrato del MID.

### Cambios recientes en `agora_mid` (2 de diciembre)

- `0cd5ef3` (proveedores). Las altas envían `UsuarioCreacionId` y `UsuarioModificacionId`
  con el tercero que ejecuta la escritura. Los PUT solo envían `UsuarioModificacionId`.
  Si no hay tercero (`terceroID` igual a 0), los campos de auditoría se omiten. El cambio no
  elimina la necesidad de un tercero: solo afecta a la auditoría de proveedores. No aplica a
  Cotizaciones, donde `responsable_tercero_id` y `ordenador_gasto_id` siguen exigiendo un tercero
  existente.
- `a7f205a` (proveedores). La consulta acepta búsqueda por `ProveedorId`. La spec
  `openspec/specs/consulta-proveedor/spec.md` describe ese modo.

## Patrón técnico de orquestación ya documentado

Los specs
`agora_mid:openspec/specs/registro-proveedor-natural/spec.md` y
`agora_mid:openspec/specs/gestion-proveedores-crud-cliente/spec.md`
son más útiles que reutilizar solo el nombre de una ruta:

- Cada CRUD tiene host/configuración independiente y su cliente HTTP recibe
  `context.Context`, payload de entrada y target de salida.
- El cliente separa `GetAll`, `GetOne`, `Post` y `Put`; una respuesta no
  decodificable se trata como fallo aunque el HTTP remoto sea 2xx.
- La capa de negocio interpreta la respuesta de lectura y decide la siguiente
  operación; no le corresponde al controlador secuenciar CRUDs.
- Se identifican las etapas en logs con errores públicos neutros, sin filtrar
  host, credenciales, payload ni datos personales.
- El contrato natural conserva número de identificación como string para no
  perder ceros iniciales, diferencia `Id` de identificación de `TerceroId.Id`
  y no usa IDs cero/no confirmados.

## Lecciones transferibles a los endpoints de Cotizaciones

1. **Preflight fail-closed:** una consulta fallida no significa ausencia y no
   debe iniciar una cadena de creación.
2. **Identidad e IDs:** resolver por la clave acordada, propagar IDs efectivos,
   conservar ceros iniciales en documentos y distinguir IDs de entidades
   relacionadas.
3. **Reconciliación:** definir comportamiento para “todos existen”, “todos
   nuevos”, operación mixta y reintento; devolver IDs reales creados,
   reutilizados o actualizados.
4. **Fallo parcial:** una escritura anterior exitosa no convierte el flujo en
   éxito ni se repite automáticamente. Documentar cómo reanudar y cómo evitar
   duplicados sin prometer transacciones distribuidas. Revisado el 1 de diciembre:
   ninguna spec de `agora_mid` define reintentos automáticos (ni `terceros`, ni
   proveedores). Solo hay reintento idempotente cuando la escritura tiene clave natural
   (`Numero + TipoDocumentoId` en identificación). Creación de borradores de
   cotización no tiene esa clave; ver `historia_1/spec_study.md`, sección 2.
5. **Campo omitido/null/vacío:** definirlo en cada DTO de actualización; no
   inferir semántica de la interfaz. Proveedores ya copia el registro leído con
   `clonarPayload` antes del PUT (caracterizaciones natural y jurídica). Cotizaciones
   necesita el mismo paso, porque su PUT reemplaza el registro completo (verificado el
   2 de diciembre).
6. **Observabilidad/privacidad:** identificar la etapa fallida en logs sin
   devolver hosts internos, credenciales ni datos personales.
7. **E2E verificable:** comprobar respuesta del MID y filas/relaciones
   persistidas; probar errores de dependencia, acceso cruzado, reintento y
   lectura posterior en una base aislada.

## Documentos a consultar

- `agora_mid:openspec/specs/registro-proveedor-natural/spec.md`
- `agora_mid:openspec/specs/gestion-proveedores-crud-cliente/spec.md`
- `agora_mid:docs/contratos/gestion_proveedores_crud/swagger.yml`
- `agora_mid:swagger/swagger.yml`
- Issues [#65](https://github.com/udistrital/agora_documentacion/issues/65),
  [#66](https://github.com/udistrital/agora_documentacion/issues/66),
  [#75](https://github.com/udistrital/agora_documentacion/issues/75),
  [#79](https://github.com/udistrital/agora_documentacion/issues/79),
  [#81](https://github.com/udistrital/agora_documentacion/issues/81) y
  [#85](https://github.com/udistrital/agora_documentacion/issues/85).
