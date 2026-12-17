# Punto de entrada: documentación de la integración MID de Cotizaciones

Este archivo describe cómo retomar la documentación de la integración MID de Cotizaciones en una sesión nueva. No describe el estado del trabajo. La carpeta `docs/integracion-mid` cambia con frecuencia, así que el estado se obtiene de los documentos actuales y de lo que confirme el usuario.

## 1. Regla principal

Antes de actuar, ubicar la versión vigente de la información. No tomar como verdad un documento solo porque aparece en este archivo. Si no está claro qué documento o decisión aplica, preguntar al usuario.

## 2. Descubrir documentos

1. Listar los documentos de la carpeta `docs/integracion-mid`, con `glob` sobre `**/*.md` y `**/*.dbml`. Excluir `esquemas/`, salvo `esquemas/agora_cotizaciones.dbml`, que es el único esquema usado en esta issue. Excluir también `plans/` y `commentarios/`: no se registran (ver sección 4).
2. Comparar el resultado con la sección 4 de este archivo.
3. Si hay documentos nuevos, leerlos y preguntar al usuario si deben incorporarse al registro y en qué lugar del orden de lectura. Si hay documentos que ya no existen, preguntar si se eliminan del registro.
No asumir que un documento nuevo reemplaza a otro. Preguntar cuál tiene prioridad cuando dos documentos se contradigan.

## 3. Comprobaciones al inicio

Verificar lo siguiente y reportar al usuario lo que no coincida con lo esperado:

- **Ramas de referencia de los repositorios.** Los repositorios y ramas documentados en `README.md` son referencia. Confirmar con el usuario si siguen vigentes. Usar solo comandos de lectura (`git status`, `git branch --show-current`, `git log`).
- **Decisiones y preguntas abiertas.** Confirmar con el usuario si hubo reuniones o decisiones nuevas que no estén en la carpeta.
- **Estado en GitHub.** Las issues relacionadas (las que citen los documentos y las que el usuario indique) pueden haber cambiado. No dar por publicado un comentario que no se haya verificado.
- **Ramas de referencia (17 de diciembre).** `gestion_cotizaciones_mf`: `feature/issue-110/cargue-masivo` incluye los commits del cargue masivo y el merge de `feature/issue-105/integracion-consulta-solicitud-cotizacion` (`4ac57ba`). `cotizaciones_mid`: `feature/issue-110/cargue-masivo` tiene `.env.example` modificado sin confirmar (`BORRADOR_COT`). La rama `feature/issue-105/consulta-solicitud-cotizacion` del MID no está integrada.
- **Servicios locales (17 de diciembre).** El MID en 8084 se reinició con `COTIZACIONES_CODIGO_ESTADO_BORRADOR=BORRADOR_COT` y responde 200 para la versión 277.
- **Servicios locales.** Si el trabajo requiere probar contra el entorno, confirmar primero que está disponible. Puertos vigentes, verificados el 11 de diciembre de 2026 con `ss` y peticiones HTTP:

  | Servicio | Puerto | Verificación del 11 de diciembre |
  |---|---|---|
  | Base `cotizaciones_db` (contenedor, PostgreSQL 18.6) | 5432 | Consulta SQL responde |
  | `cotizaciones_crud` | 8085 | `GET /v1/hist_mst_solicitud_cotizacion/` responde 200 |
  | `cotizaciones_mid` | 8084 | `GET /v1/solicitud/999999/detalle` responde 404 |
  | `gestion_cotizaciones_mf` | 4204 | Responde 200 |
  | `agora_root_mf` | 4200 | Responde 200 |

  El `.env.example` de `cotizaciones_mid` todavía define el CRUD en `8082`. El puerto vigente del CRUD es `8085`. Esa corrección sigue pendiente.

## 4. Registro de documentos conocidos

Lista de la última revisión (11 de diciembre de 2026). Las carpetas `commentarios/` y `commentarios/verificacion/` existen y contienen comentarios de avance y registros de verificación por fecha. Este registro no lleva cuenta de sus archivos ni los lee por defecto: se abren solo cuando la tarea lo requiera, por fecha o por referencia desde el README o la issue. `plans/` tampoco se registra. Verificar el resto contra el resultado de `glob` en cada sesión.

| Documento | Propósito |
|---|---|
| `README.md` | Índice, decisiones de planeación y hallazgos verificados |
| `ENTRYPOINT.md` | Este archivo |
| `plan.md` | Plan de implementación del MID |
| `commentarios/` | Comentarios de avance por fecha y registros de verificación en vivo (carpeta `verificacion/`). No se modifican los comentarios externos |
| `cotizaciones/plan-endpoints-mid.md` | Inventario de operaciones y contratos candidatos |
| `cotizaciones/modelo-y-alcance.md` | Modelo del CRUD, brechas y comportamiento verificado |
| `historia_1/payloads.md` | Payloads y reglas de la historia 1 |
| `historia_1/spec_study.md` | Estudio de especificaciones de `agora_mid` y comportamiento del CRUD (sección 9) |
| `registro-proveedores/avances-y-lecciones.md` | Patrones del registro de proveedores usados como referencia |
| `esquemas/agora_cotizaciones.dbml` | Modelo del CRUD de cotizaciones |

## 5. Reglas que aplican siempre

- **Git.** Solo comandos de lectura. Cualquier operación que cambie el estado de Git (commit, checkout, merge, reset, push, stash y similares) se propone con el comando exacto. Requiere dos confirmaciones explícitas y separadas del usuario. Ver el steering `git-safety.md`.
- **Metodología de desarrollo.** Antes de planear o generar código, leer en la sesión la skill que indica el steering `tdd-oriented.md`, y aplicar sus principios. Si esa skill no está disponible, detenerse y decirlo. En los artefactos de planificación y en el código no se nombra la metodología. La única excepción es el marcador de prueba roja que define ese steering.
- **Alcance.** Acordar el alcance con el usuario antes de crear artefactos nuevos. Para cambios de OpenSpec, usar las skills `openspec-propose`, `openspec-explore` y `openspec-apply-change` disponibles en `.kiro/skills/`.
- **Documentación.** Escribir en español. Las referencias de código usan `repositorio:ruta`. No se usan rutas locales en los documentos de la issue.
- **Comentarios.** Los documentos de `commentarios/` (`comment_*`) reflejan comentarios externos y no se modifican. Si su contenido queda desactualizado, registrar la corrección en los demás documentos de la issue, no en el comentario.
- **Datos.** El entorno local es descartable. Cualquier registro modificado durante una prueba se restaura y se anota.
- **Preguntas.** Cuando la información sea ambigua, obsoleta o contradictoria, preguntar al usuario antes de tomar una decisión.
