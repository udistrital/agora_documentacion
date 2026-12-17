# Registro de verificación en vivo: mostrar columna y valor en los errores del cargue, 17 de diciembre de 2026

Este registro cubre la verificación en vivo del cambio `mostrar-columna-valor-rechazo-cargue` del MID. Se hizo en dos momentos. La primera ejecución cubrió los grupos 1 a 3. La segunda repitió los cuatro casos con los grupos 1 a 5 implementados, con el MID en recarga en caliente.

## Entorno

- `cotizaciones_mid` en el puerto 8084, con recarga en caliente.
- `cotizaciones_crud` en el puerto 8085. La base de datos se había descartado, así que la versión 277 ya no existía. La prueba usó la versión 1, con estado `BORRADOR_COT` (estado 8194, confirmado en Parámetros).
- Usuario de carga: 6635, igual que en la verificación del 16 de diciembre.

## Segunda ejecución: grupos 1 a 5

| Caso | Contenido del archivo | HTTP | Resultado observado |
|---|---|---|---|
| A | Encabezado en las columnas C a G. Fila 3 válida. Fila 4 con `Tipo` "Bienes y servicios" y `Unidad` "QUILO" | 206 | Fila 3 creada. Fila 4 con dos entradas: `Columna` "C", `Valor` "Bienes y servicios", "tipo no permitido para un ítem"; y `Columna` "F", `Valor` "QUILO", "valor no encontrado en el catálogo". Ambas con `Idx` 4 |
| B | Fila 3 con `Nombre` de 301 caracteres | 206 | Fila 3 rechazada con `Columna` "B", `Valor` `null`, "nombre de más de 300 caracteres" |
| C | Fila 4 con `Unidad` de 80 caracteres | 206 | Fila 4 rechazada con `Columna` "F", `Valor` con 50 caracteres seguidos de "…", "valor no encontrado en el catálogo" |
| D | Fila 4 con `Cantidad` -5 numérica y fila 5 con `Cantidad` vacía | 206 | Fila 4: `Columna` "G", `Valor` "-5". Fila 5: `Columna` "G", `Valor` "". Ambas "cantidad no válida" |

Registro en `cargue_masivo` de cada caso:

| Caso | `TotalRegistros` | `Aceptados` | `Rechazados` |
|---|---|---|---|
| A | 2 | 1 | 1 |
| B | 2 | 1 | 1 |
| C | 2 | 1 | 1 |
| D | 3 | 1 | 2 |

`Rechazados` cuenta filas. El caso A tiene una fila rechazada con dos errores, y se registra 1.

## Primera ejecución: grupos 1 a 3

Los cuatro casos respondieron 206 con los motivos esperados, pero sin `Columna` ni `Valor`. El registro del caso A guardó `Rechazados` 2, porque contaba entradas de `Erróneos`. Ese defecto quedó corregido en la segunda ejecución.

## Estado

Tarea 6.2 completa.

## Payloads devueltos (segunda ejecución)

Respuesta completa de `POST /v1/solicitud/1/detalle/cargue-masivo` para cada caso. Los identificadores de ítem son los de la base de prueba y no se reutilizan.

### Caso A

```json
{
  "Success": false,
  "Status": "206",
  "Message": "Cargue procesado con filas rechazadas",
  "Data": {
    "Correctos": [
      {
        "Idx": 3,
        "DetSolicitudCotizacionId": 10,
        "HistDetSolicitudCotizacionId": 10
      }
    ],
    "Erróneos": [
      {
        "Idx": 4,
        "Columna": "C",
        "Valor": "Bienes y servicios",
        "Error": "tipo no permitido para un ítem"
      },
      {
        "Idx": 4,
        "Columna": "F",
        "Valor": "QUILO",
        "Error": "valor no encontrado en el catálogo"
      }
    ]
  },
  "MetaData": {}
}
```

### Caso B

```json
{
  "Success": false,
  "Status": "206",
  "Message": "Cargue procesado con filas rechazadas",
  "Data": {
    "Correctos": [
      {
        "Idx": 2,
        "DetSolicitudCotizacionId": 11,
        "HistDetSolicitudCotizacionId": 11
      }
    ],
    "Erróneos": [
      {
        "Idx": 3,
        "Columna": "B",
        "Valor": null,
        "Error": "nombre de más de 300 caracteres"
      }
    ]
  },
  "MetaData": {}
}
```

### Caso C

```json
{
  "Success": false,
  "Status": "206",
  "Message": "Cargue procesado con filas rechazadas",
  "Data": {
    "Correctos": [
      {
        "Idx": 3,
        "DetSolicitudCotizacionId": 12,
        "HistDetSolicitudCotizacionId": 12
      }
    ],
    "Erróneos": [
      {
        "Idx": 4,
        "Columna": "F",
        "Valor": "UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU…",
        "Error": "valor no encontrado en el catálogo"
      }
    ]
  },
  "MetaData": {}
}
```

### Caso D

```json
{
  "Success": false,
  "Status": "206",
  "Message": "Cargue procesado con filas rechazadas",
  "Data": {
    "Correctos": [
      {
        "Idx": 3,
        "DetSolicitudCotizacionId": 13,
        "HistDetSolicitudCotizacionId": 13
      }
    ],
    "Erróneos": [
      {
        "Idx": 4,
        "Columna": "G",
        "Valor": "-5",
        "Error": "cantidad no válida"
      },
      {
        "Idx": 5,
        "Columna": "G",
        "Valor": "",
        "Error": "cantidad no válida"
      }
    ]
  },
  "MetaData": {}
}
```
