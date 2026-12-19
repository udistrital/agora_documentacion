# Comparación de catálogos de unidades

Fuentes:

- `U_COMERCIO.txt`: 63 valores del catálogo `U_COMERCIO` del API Parámetros (host de pruebas, todos activos). Es el catálogo que valida la unidad en el cargue masivo de ítems (`cotizaciones_mid`, `cargue_masivo_catalogos.go`).
- `U_PLANTILLA.txt`: 43 valores de la hoja 3 "parámetros unidad" de `archivo_items_plantilla (1).xlsx`, sin el prefijo numérico.

## Resultado

Solo coincide un valor: `UNIDAD`. Ningún otro nombre coincide, ni exacto ni al normalizar tildes y mayúsculas.

| Catálogo | Valores | En común | Solo en el catálogo |
|---|---|---|---|
| `U_COMERCIO` | 63 | 1 (`UNIDAD`) | 62 |
| `U_PLANTILLA` | 43 | 1 (`UNIDAD`) | 42 |

## Naturaleza de cada lista

- `U_COMERCIO` mezcla empaques y presentaciones (`CAJA`, `PAQUETE`, `BOTELLA`, `LATA`, `ROLLO`), unidades de conteo (`PAR`, `DOCENA`, `KIT`) y servicios o trámites (`CONSULTA`, `VISITA`, `LICENCIA`, `MES DE SERVICIO`, `HORA DE SERVICIO`).
- `U_PLANTILLA` es una lista de unidades de medida física: longitud, área, volumen, masa, capacidad y tiempo, con sus múltiplos y submúltiplos (`METRO`, `KILOGRAMO`, `LITRO`, `HECTÓMETRO CÚBICO`, etc.). Incluye `NO APLICA`.

## Valores de la plantilla sin equivalente en U_COMERCIO

Un ítem cuya unidad sea uno de estos valores no pasa la validación del cargue masivo:

- Tiempo: `SEGUNDOS`, `MINUTOS`, `HORAS`, `DIAS`, `MESES`, `AÑOS`.
- Masa: `GRAMO`, `KILOGRAMO`, `CENTIGRAMO`, `DECIGRAMO`, `DECAGRAMO`, `HECTOGRAMO`, `MILIGRAMO`.
- Longitud: `METRO`, `KILOMETRO`, `CENTIMETRO`, `MILÍMETRO`, `DECÍMETRO`, `DECÁMETRO`, `HECTÓMETRO`.
- Área y volumen: `METRO CUADRADO`, `METRO CÚBICO`, y sus múltiplos y submúltiplos.
- Capacidad: `LITRO`, `MILILITRO`, `CENTILITRO`, `DECILITRO`, `DECALITRO`, `HECTOLITRO`, `KILOLITRO`.
- Otro: `NO APLICA`.

## Valores de U_COMERCIO sin equivalente en la plantilla

La plantilla no ofrece opciones para empaques (`CAJA`, `PAQUETE`, `BOLSA`, `BULTO`, `SACO`, `ROLLO`, `BOBINA`, `ENVASE`, `BOTELLA`, `LATA`, `FRASCO`), unidades de conteo (`PAR`, `DOCENA`, `MEDIA DOCENA`, `JUEGO`, `KIT`, `LOTE`) ni servicios (`SERVICIO`, `HORA DE SERVICIO`, `DÍA DE SERVICIO`, `MES DE SERVICIO`, `JORNADA`, `VISITA`, `SESIÓN`, `CONSULTA`, `CONTRATO`, `LICENCIA`, `SUSCRIPCIÓN`, `MEMBRESÍA`, entre otros).

## Conclusiones

1. Los dos catálogos no son equivalentes. Una plantilla llenada con la hoja 3 produce unidades que `U_COMERCIO` no reconoce. El cargue responde con `Unidad de medida no encontrada en U_COMERCIO`, según `openspec/changes/archive/2026-12-16-cargue-masivo-items-solicitud/design.md` de `cotizaciones_mid`.
2. Los nombres de `MES DE SERVICIO` y `DÍA DE SERVICIO` en `U_COMERCIO` representan una cantidad de servicio, no la unidad de tiempo `MESES` o `DIAS` de la plantilla. Un mapeo automático por nombre sería incorrecto.
3. `U_COMERCIO` es el catálogo que aplica el sistema. Si la plantilla debe cubrir las unidades reales de cotización, la hoja 3 debe reemplazarse por los valores de `U_COMERCIO`, o debe definirse una tabla de correspondencia explícita entre ambas listas.
4. Ambas listas tienen nombres sin duplicados, así que el problema no está en la calidad de los datos sino en que los catálogos cubren conceptos distintos.
