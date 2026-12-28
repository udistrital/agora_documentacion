# Tipo documental del oferente (`DOCS_OFER_COTI_V2`) - Issue #122

> **Pendiente de aprobación del equipo.** No crear todavía. El código, el nombre, la descripción y el tamaño pueden cambiar. La propuesta está en el [comentario de la Issue #122](https://github.com/udistrital/agora_documentacion/issues/122#issuecomment-8136077477).

Registro de `documento.tipo_documento` en `documentos_crud`, no de Parámetros. Es distinto de `DOCS_COTI_V2` (208), como se definió en la Issue #120.

`docs_ofer_coti_v2.json` es el cuerpo para `POST /tipo_documento` de `documentos_crud`. El servicio asigna el id y las fechas. No se ha enviado a ningún ambiente.

Antes de crearlo:

- Consultar que el código no exista: el servicio no revisa duplicados.
- El `Workspace` y el dominio (18) son los de `DOCS_COTI_V2` en desarrollo. Para producción hay que confirmarlos.
