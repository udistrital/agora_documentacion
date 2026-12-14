# Design

> **Referencia.** Fuente de verdad: `cotizaciones_mid:openspec/changes/auditoria-usuario-items-solicitud/design.md`.

## Contexto

- El MF obtiene `persona_id` desde `localStorage`, lo descifra y lo convierte en número en `UserService.getPersonaId()`. Las operaciones de solicitud usan la misma fuente (`asistente-solicitud.component.ts`, `solicitud-cotizacion-mid.model.ts`).
- El mapper de ítems (`models/items-mid.mapper.ts`) es un módulo puro. No tiene acceso a `UserService`.
- El servicio de ítems (`services/solicitud-items-mid.service.ts`) envía el cuerpo tal como lo arma el mapper.
- El paso 3 (`paso-3-items/paso-items.component.ts`) es quien llama al servicio.

## Decisiones

**1. El mapper recibe el usuario como parámetro.** Así sigue siendo puro y se prueba sin mocks. Alternativa: que el mapper lea `UserService`. Se descarta porque mezclaría una lectura de almacenamiento con la conversión de datos.

**2. El paso 3 obtiene el usuario antes de cada escritura.** Lo obtiene con `getPersonaId()`. Si la promesa rechaza, el paso no llama al servicio y muestra un aviso. Alternativa: guardar el valor al entrar al paso. Se descarta porque el valor podría quedar desactualizado en una sesión larga, y la lectura es barata.

**3. Validación del usuario en el mapper.** Un valor ausente, cero o negativo produce un error de validación antes de cualquier llamada HTTP, igual que los demás campos.

**4. Estilo en los mixins compartidos y en los componentes con botones deshabilitados.** La regla `:disabled` de `.boton-recto` vive en los mixins `paso-asistente` y `detalle-solicitud`. Los componentes que no incluyen esos mixins no reciben la regla, y ninguno la necesitó. Alternativa: centralizar todo en un solo archivo. Se descarta por ahora porque no es necesario para esta corrección.

**5. Tokens nuevos para el gris.** `--agora-resalte-neutro` (`#efe9e9`) era casi blanco sobre la superficie del botón, y el cambio no se veía. Se definen tres tokens (`--agora-deshabilitado-superficie` `#e9e9e9`, `--agora-deshabilitado-borde` `#cdcdcd`, `--agora-deshabilitado-texto` `#9a9a9a`). No se cambian `--agora-texto-deshabilitado` ni los demás tokens, porque otras pantallas los usan.

**6. Botones de editar y eliminar de la tabla.** Son `.boton-icono`, no `.boton-recto`. Reciben la regla `:disabled` donde un botón de ese tipo se deshabilita (paso 3 y paso de documentos). El hover de `.boton-icono--peligro` se excluye con `:not(:disabled)`. En los componentes donde ningún botón de ese tipo se deshabilita, no se agregó nada.

## Archivos afectados

| Archivo | Cambio |
|---|---|
| `models/items-mid.mapper.ts` | Agrega el usuario al alta y a la edición, y lo valida |
| `services/solicitud-items-mid.service.ts` | Recibe el usuario y lo pasa al mapper |
| `paso-3-items/paso-items.component.ts` | Obtiene `persona_id` antes de escribir y bloquea sin usuario |
| `shared/styles/_tokens.scss` | Agrega los tres tokens `--agora-deshabilitado-*` |
| `shared/styles/_paso-asistente.scss` | Actualiza `.boton-recto:disabled` y agrega `.boton-recto--vino:disabled` |
| `shared/styles/_detalle-solicitud.scss` | Agrega `.boton-recto:disabled` y `.boton-recto--vino:disabled` |
| `proveedor/pages/mi-cotizacion/mi-cotizacion-proveedor.component.scss` | Quita la regla local `.boton-recto:disabled` con `opacity: 0.55`, que anulaba el estilo compartido |
| `proveedor/pages/resultado/resultado-proveedor.component.scss` | Quita la regla local con `opacity: 0.55` |
| `solicitante/pages/asistente-solicitud/paso-3-items/paso-items.component.scss` | Agrega `.boton-icono:disabled` y excluye los hover deshabilitados |
| `solicitante/pages/asistente-solicitud/paso-6-documentos/paso-documentos.component.scss` | Agrega `.boton-icono:disabled` y excluye el hover de `--peligro` |

Sin cambios, con motivo:
- `paso-necesidad`: incluye `paso-asistente.styles`, así que recibe la regla compartida.
- `observaciones-proveedor`: no tiene botones deshabilitados. Se revirtieron las reglas que se habían agregado.
- `paso-proveedores`, `fila-anexo` y `paso-contratacion`: ninguno de sus `.boton-icono` se deshabilita. Se revirtieron los cambios.
- `_material-formulario.scss`: su variante `mat-mdc-outlined-button.boton-recto` no aparece en ningún template.

Las reglas usan `--agora-deshabilitado-superficie` para el fondo, `--agora-deshabilitado-borde` para el borde y `--agora-deshabilitado-texto` para el texto, con `cursor: not-allowed`.

## Riesgos

- **[Cambio visual amplio]** La regla afecta a todos los botones deshabilitados de las pantallas listadas. → Revisar cada pantalla con un botón deshabilitado antes de cerrar el cambio.
- **[Clase de estado existente]** `paso-documentos` tiene `boton-icono--bloqueado`, con opacidad 0.4. Ese botón ahora también recibe el fondo gris de `.boton-icono:disabled`. → Revisar esa pantalla en la verificación visual.
- **[Usuario ausente]** Sin `persona_id`, las escrituras de ítems quedan bloqueadas. → El aviso indica que la sesión debe renovarse. El caso se prueba.
- **[Orden de despliegue]** Un MF nuevo contra un MID anterior recibe `400`. → Desplegar primero el MID.

## Orden de despliegue

1. Desplegar el MID del change de OpenSpec.
2. Desplegar el MF.
3. Si hay que revertir, revertir primero el MF, y luego el MID.
