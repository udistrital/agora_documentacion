# Proposal

> **Referencia.** La fuente de verdad del cambio en el MID es el change de OpenSpec `cotizaciones_mid:openspec/changes/auditoria-usuario-items-solicitud/`. Este documento describe la parte del MF.

## Why

Las escrituras de ítems no registran el usuario que hizo el cambio. El cuerpo de alta y edición del MID no lo recibe, y las columnas `usuario_creacion_id` y `usuario_modificacion_id` de ítems y relaciones quedan vacías. El comentario `commentarios/comment_11-12-2026-03.md` deja este pendiente abierto.

La decisión del 2 de diciembre dice que el MF envía `terceroId`. El comentario del 11 de diciembre reconoce la contradicción con la implementación existente, que envía `persona_id` del almacenamiento local. Este cambio toma la implementación existente.

Los botones deshabilitados del paso 3 se ven igual que los habilitados. La regla `.boton-recto:disabled` cambia solo el color del texto, y el botón "Agregar ítem" usa un fondo que no cambia.

## What Changes

- **Usuario en las escrituras de ítems.** El alta envía `UsuarioCreacionId` y la edición envía `UsuarioModificacionId`, con el valor de `persona_id`. El valor se obtiene con `UserService.getPersonaId()`, en `gestion_cotizaciones_mf:src/app/core/services/user.service.ts`.
- **Bloqueo sin usuario.** Si `persona_id` no existe o no es positivo, la escritura no llama al MID y muestra un aviso.
- **Estilo de botones deshabilitados.** Los `.boton-recto` y `.boton-recto--vino` deshabilitados, y los `.boton-icono` (editar y eliminar de la tabla) deshabilitados, muestran un gris claro de fondo, borde y texto. Los colores son tokens nuevos (`--agora-deshabilitado-*`) definidos en `shared/styles/_tokens.scss`. Los hover de `.boton-icono` y de `.boton-icono--peligro` no se aplican a los botones deshabilitados.

## Fuera de alcance

- La baja de ítems y la inactivación de relaciones siguen sin usuario, porque el `DELETE` del CRUD no lo recibe.
- Cambios en el CRUD y en el MID más allá de lo que describe su change.
- Ajustar `README.md` o el comentario del 2 de diciembre. Ese registro se corrige aparte, según el ENTRYPOINT.

## Dependencia de despliegue

El MID debe desplegarse antes que el MF. El MID actual rechaza campos desconocidos con `400`, así que un MF nuevo fallaría contra el MID anterior.
