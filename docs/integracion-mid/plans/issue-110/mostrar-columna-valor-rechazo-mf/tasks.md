# Tasks: mostrar columna y valor en los errores del cargue (MF)

Cada grupo escribe primero sus pruebas y las ve fallar por la razón esperada. Después implementa. Los cambios se publican junto con `cotizaciones_mid:openspec/changes/mostrar-columna-valor-rechazo-cargue/`.

## 1. Modelo y mapeo de rechazos

- [x] 1.1 Escribir pruebas del mapeo de `Erróneos` a filas de la tabla: una entrada con `Columna` "D" y `Valor` "QUILO"; una entrada con `Valor` `null`; una entrada con `Valor` ""; una respuesta sin `Columna` ni `Valor`. Verificar que fallan.
- [x] 1.2 Extraer el mapeo de `mostrarResultado` a una función pura, agregar `Columna: string` y `Valor: string | null` a `FilaRechazadaCargue`, y verificar que las pruebas de 1.1 pasan.

## 2. Balance

- [x] 2.1 Escribir pruebas del balance: una fila con dos errores y una fila válida dan `rechazados` 1, `aceptados` 1 y `total` 2; un lote sin filas aceptadas da estado "fallido". Verificar que la primera falla.
- [x] 2.2 Calcular `rechazados` como `Idx` distintos de `Erróneos` y verificar que las pruebas de 2.1 pasan.

## 3. Tabla de rechazos

- [x] 3.1 Escribir pruebas de la tabla: "Columna D" y el valor entre comillas; valor "" muestra "(vacío)"; valor `null` no muestra el valor; el encabezado "N filas inválidas" cuenta filas distintas; la lista no emite advertencia de claves repetidas. Verificar que fallan.
- [x] 3.2 Actualizar `paso-items.component.html` con la columna, el valor y la clave `$index`, y verificar que las pruebas de 3.1 pasan.

## 4. Verificación

- [x] 4.1 Ejecutar la suite completa del MF y el build de desarrollo, y verificar que todo pasa, no solo los archivos del cambio.
- [x] 4.2 Verificar en el navegador contra el MID con el cambio aplicado: una plantilla con dos errores en una fila, un valor de más de 50 caracteres y un nombre de más de 300 caracteres. Comprobar la columna, el valor y el conteo de filas en pantalla. Anotar la solicitud y los registros usados, según la regla de datos.
