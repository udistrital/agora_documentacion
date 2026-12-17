# Registro de verificación en navegador: mostrar columna y valor en los errores del cargue (MF), 17 de diciembre de 2026

Este registro cubre la tarea 4.2 de `plans/issue-110/mostrar-columna-valor-rechazo-mf/tasks.md`. La ejecuta el responsable en el navegador. Resultado: validado.

## Entorno

- `gestion_cotizaciones_mf` en el puerto 4204, con el cambio aplicado (rama `feature/issue-110/cargue-masivo`).
- `cotizaciones_mid` en el puerto 8084, con el cambio `mostrar-columna-valor-rechazo-cargue` aplicado. Su verificación en vivo está en `verificacion_17-12-2026-02.md`.
- Plantillas: `verificacion_17-12-2026-02/caso_A.xlsx` y `caso_B.xlsx`, generadas por `gen.py`.

## Pasos

1. Abrir el paso 3 de una solicitud en Borrador y elegir el cargue masivo.
2. Subir `caso_A.xlsx`. Comprobar el balance y la tabla de rechazos.
3. Subir `caso_B.xlsx`. Comprobar el motivo de nombre largo.
4. Revisar en pantalla que el conteo de filas inválidas no cuenta errores.

## Resultados esperados

| Paso | Esperado en pantalla |
|---|---|
| 2 | Estado "Cargue con observaciones". Dos filas en el balance, una aceptada y una rechazada. La tabla muestra dos líneas para la fila 4: "Columna C" con "Bienes y servicios" y "Columna F" con "QUILO". El chip dice "1 filas inválidas". |
| 3 | La fila 3 muestra "Columna B" y un guion en Valor, con el motivo "nombre de más de 300 caracteres". |

## Resultados observados

Validado por el responsable en el navegador, con los resultados esperados de la tabla anterior.
