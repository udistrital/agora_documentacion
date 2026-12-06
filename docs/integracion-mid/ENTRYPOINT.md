# Punto de entrada: documentación de la issue #83

Este archivo describe cómo retomar la issue #83 en una sesión nueva. No describe el estado del trabajo. La carpeta `docs/integracion-mid` cambia con frecuencia, así que el estado se obtiene de los documentos actuales y de lo que confirme el usuario.

## 1. Regla principal

Antes de actuar, ubicar la versión vigente de la información. No tomar como verdad un documento solo porque aparece en este archivo. Si no está claro qué documento o decisión aplica, preguntar al usuario.

## 2. Descubrir documentos

1. Listar los documentos de la carpeta `docs/integracion-mid`, con `glob` sobre `**/*.md` y `**/*.dbml`. Excluir `esquemas/`, salvo `esquemas/agora_cotizaciones.dbml`, que es el único esquema usado en esta issue.
2. Comparar el resultado con la sección 4 de este archivo.
3. Si hay documentos nuevos, leerlos y preguntar al usuario si deben incorporarse al registro y en qué lugar del orden de lectura. Si hay documentos que ya no existen, preguntar si se eliminan del registro.
4. Al terminar, actualizar la sección 4 con la fecha de la revisión.

No asumir que un documento nuevo reemplaza a otro. Preguntar cuál tiene prioridad cuando dos documentos se contradigan.

## 3. Comprobaciones al inicio

Verificar lo siguiente y reportar al usuario lo que no coincida con lo esperado:

- **Ramas de referencia de los repositorios.** Los repositorios y ramas documentados en `README.md` son referencia. Confirmar con el usuario si siguen vigentes. Usar solo comandos de lectura (`git status`, `git branch --show-current`, `git log`).
- **Decisiones y preguntas abiertas.** Confirmar con el usuario si hubo reuniones o decisiones nuevas que no estén en la carpeta.
- **Estado en GitHub.** Las issues relacionadas (#83 y las que citen los documentos) pueden haber cambiado. No dar por publicado un comentario que no se haya verificado.
- **Servicios locales.** Si el trabajo requiere probar contra el entorno, confirmar primero que está disponible. El CRUD de cotizaciones respondió en `localhost:8085` en la verificación del 3 de diciembre. `commentarios/comment_02-12-2026.md` y versiones anteriores de este documento mencionan `localhost:8080`; ese valor no se comprobó el 3 de diciembre. La base es el contenedor `cotizaciones_db` (PostgreSQL 18), confirmado con `docker ps` el 3 de diciembre.

## 4. Registro de documentos conocidos

Lista de la última revisión (5 de diciembre de 2026). El registro incluye `plans/` y los comentarios `comment_*.md` por fecha. Verificar contra el resultado de `glob` en cada sesión.

| Documento | Propósito |
|---|---|
| `README.md` | Índice, decisiones de planeación y hallazgos verificados |
| `ENTRYPOINT.md` | Este archivo |
| `plan.md` | Plan de implementación del MID |
| `commentarios/comment_*.md` | Comentarios de avance por fecha y referencias a comentarios externos. No se modifican los comentarios externos |
| `commentarios/verificacion/` | Registros de verificación en vivo, por fecha |
| `cotizaciones/plan-endpoints-mid.md` | Inventario de operaciones y contratos candidatos |
| `cotizaciones/modelo-y-alcance.md` | Modelo del CRUD, brechas y comportamiento verificado |
| `historia_1/payloads.md` | Payloads y reglas de la historia 1 |
| `historia_1/spec_study.md` | Estudio de especificaciones de `agora_mid` y comportamiento del CRUD (sección 9) |
| `registro-proveedores/avances-y-lecciones.md` | Patrones del registro de proveedores usados como referencia |
| `esquemas/agora_cotizaciones.dbml` | Modelo del CRUD de cotizaciones |
| `plans/` | Planes que se van a ejecutar. Cada plan tiene su carpeta; no se listan en este registro |

## 5. Reglas que aplican siempre

- **Git.** Solo comandos de lectura. Cualquier operación que cambie el estado de Git (commit, checkout, merge, reset, push, stash y similares) se propone con el comando exacto. Requiere dos confirmaciones explícitas y separadas del usuario. Ver el steering `git-safety.md`.
- **Metodología de desarrollo.** Antes de planear o generar código, leer en la sesión la skill que indica el steering `tdd-oriented.md`, y aplicar sus principios. Si esa skill no está disponible, detenerse y decirlo. En los artefactos de planificación y en el código no se nombra la metodología. La única excepción es el marcador de prueba roja que define ese steering.
- **Alcance.** Acordar el alcance con el usuario antes de crear artefactos nuevos. Para cambios de OpenSpec, usar las skills `openspec-propose`, `openspec-explore` y `openspec-apply-change` disponibles en `.kiro/skills/`.
- **Documentación.** Escribir en español. Las referencias de código usan `repositorio:ruta`. No se usan rutas locales en los documentos de la issue.
- **Comentarios.** Los documentos de `commentarios/` (`comment_*`) reflejan comentarios externos y no se modifican. Si su contenido queda desactualizado, registrar la corrección en los demás documentos de la issue, no en el comentario.
- **Datos.** El entorno local es descartable. Cualquier registro modificado durante una prueba se restaura y se anota.
- **Preguntas.** Cuando la información sea ambigua, obsoleta o contradictoria, preguntar al usuario antes de tomar una decisión.
