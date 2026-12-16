"""Genera las plantillas de verificación del cargue masivo de ítems y casos.json.

Estructura de la plantilla (una sola hoja):
- Título en la fila 1 y encabezado en la fila 2, salvo que el caso indique otra fila.
- Columnas: Tipo, Nombre, Descripción, Unidad, Cantidad.
- Tipo: Bien o Servicio (TIP_NEC_COT de Parámetros).
- Unidad: valor de U_COMERCIO de Parámetros. Los valores usados aquí existen
  en el catálogo de pruebas consultado el 16 de diciembre de 2026.

Uso: python3 generar_plantillas.py
"""
import json
import pathlib

from openpyxl import Workbook

DIR = pathlib.Path(__file__).resolve().parent
COLUMNAS = ["Tipo", "Nombre", "Descripción", "Unidad", "Cantidad"]
DESC_15 = "ABCDEFGHIJKLMNO"   # 15 caracteres
DESC_14 = "ABCDEFGHIJKLMN"    # 14 caracteres

MOTIVO_CATALOGO = "valor no encontrado en el catálogo"
MOTIVO_NOMBRE = "nombre obligatorio"
MOTIVO_NOMBRE_LARGO = "nombre de más de 300 caracteres"
MOTIVO_DESC = "descripción de al menos 15 caracteres"
MOTIVO_CANTIDAD = "cantidad no válida"
MOTIVO_TIPO = "tipo no permitido para un ítem"


def construir(nombre_archivo, titulo, header_row, filas, columnas=COLUMNAS):
    """filas: lista de listas con valores, o None para una fila vacía."""
    wb = Workbook()
    ws = wb.active
    ws.title = "Items"
    ws.cell(row=1, column=1, value=titulo)
    for j, col in enumerate(columnas, start=1):
        ws.cell(row=header_row, column=j, value=col)
    for i, valores in enumerate(filas):
        if valores is None:
            continue
        for j, val in enumerate(valores, start=1):
            if val is not None:
                ws.cell(row=header_row + 1 + i, column=j, value=val)
    wb.save(DIR / nombre_archivo)


def f(tipo, nombre, desc, unidad, cantidad):
    return [tipo, nombre, desc, unidad, cantidad]


def bien(i, unidad, cantidad, desc=DESC_15):
    return f("Bien", f"Bien de prueba {i}", desc, unidad, cantidad)


def servicio(i, unidad, cantidad, desc=DESC_15):
    return f("Servicio", f"Servicio de prueba {i}", desc, unidad, cantidad)


CASOS = []


def caso(nombre, descripcion, filas, esperado, header_row=2, columnas=COLUMNAS):
    CASOS.append({"archivo": nombre, "descripcion": descripcion, **esperado})
    construir(nombre, "Carga de ítems de solicitud", header_row, filas, columnas)


def rechazo(idx, motivo):
    return {"Idx": idx, "Error": motivo}


# 01. Lote válido con bienes y servicios: 201.
caso(
    "test_01_valido_completo.xlsx",
    "Dos bienes y dos servicios válidos. Servicios con unidades de tiempo.",
    [
        bien(1, "UNIDAD", 10),
        bien(2, "CAJA", 5),
        servicio(1, "HORA DE SERVICIO", 40),
        servicio(2, "MES DE SERVICIO", 3),
    ],
    {"http": 201, "creados": [3, 4, 5, 6], "rechazados": []},
)

# 02. Unidades fuera de catálogo: 206.
caso(
    "test_02_unidad_fuera_catalogo.xlsx",
    "Unidades que no existen en U_COMERCIO: QUILO en un bien y METRO en un servicio.",
    [
        bien(1, "UNIDAD", 1),
        bien(2, "QUILO", 1),
        servicio(1, "METRO", 1),
    ],
    {
        "http": 206,
        "creados": [3],
        "rechazados": [rechazo(4, MOTIVO_CATALOGO), rechazo(5, MOTIVO_CATALOGO)],
    },
)

# 03. Normalización de tipo y unidad: 201.
caso(
    "test_03_normalizacion.xlsx",
    "Tipo en minúsculas y mayúsculas; unidades con espacios extra y sin tildes.",
    [
        f("bien", "Bien normalizado 1", DESC_15, "UNIDAD", 1),
        f("Bien", "Bien normalizado 2", DESC_15, "Caja ", 1),
        f("Servicio", "Servicio normalizado 1", DESC_15, "Hora  de Servicio", 1),
        f("SERVICIO", "Servicio normalizado 2", DESC_15, "dia de servicio", 1),
    ],
    {"http": 201, "creados": [3, 4, 5, 6], "rechazados": []},
)

# 04. Nombre y descripción: 206.
caso(
    "test_04_nombre_y_descripcion.xlsx",
    "Nombre vacío, descripción de 14 caracteres, descripción de 15, nombre fuera de catálogo, nombre con solo espacios y nombre de 301 caracteres.",
    [
        f("Bien", None, DESC_15, "UNIDAD", 1),          # fila 3: nombre vacío
        f("Bien", "Bien corto", DESC_14, "UNIDAD", 1),  # fila 4: descripción de 14
        f("Bien", "Bien justo", DESC_15, "UNIDAD", 1),  # fila 5: válida en el límite
        f("Servicio", "Monitor 27 IPS", DESC_15, "HORA DE SERVICIO", 1),  # fila 6: válida fuera de catálogo
        f("Servicio", "   ", DESC_15, "HORA DE SERVICIO", 1),            # fila 7: solo espacios
        f("Servicio", "N" * 301, DESC_15, "HORA DE SERVICIO", 1),         # fila 8: 301 caracteres
    ],
    {
        "http": 206,
        "creados": [5, 6],
        "rechazados": [
            rechazo(3, MOTIVO_NOMBRE),
            rechazo(4, MOTIVO_DESC),
            rechazo(7, MOTIVO_NOMBRE),
            rechazo(8, MOTIVO_NOMBRE_LARGO),
        ],
    },
)

# 05. Cantidades válidas en distintos formatos: 201.
caso(
    "test_05_cantidad_formatos_validos.xlsx",
    "Formatos de cantidad aceptados: espacios, coma decimal, punto de tres dígitos, redondeo, numérico, decimal numérico y 12 dígitos enteros.",
    [
        bien(1, "UNIDAD", "100 000"),    # 100000
        bien(2, "UNIDAD", "10 0000"),    # 100000
        bien(3, "UNIDAD", "454,00"),     # 454
        bien(4, "UNIDAD", "100,000"),    # 100
        bien(5, "UNIDAD", "454,005"),    # 454.01
        bien(6, "UNIDAD", 454),          # numérico
        servicio(1, "HORA DE SERVICIO", 456465.45),        # numérico con decimales
        servicio(2, "HORA DE SERVICIO", "123456789012"),   # 12 dígitos enteros
    ],
    {"http": 201, "creados": list(range(3, 11)), "rechazados": []},
)

# 06. Cantidades inválidas: 206 con todas las filas rechazadas.
caso(
    "test_06_cantidad_invalida.xlsx",
    "Dos separadores decimales, letras, redondeo a cero, cero, negativo, 13 dígitos enteros, celda vacía y tres separadores.",
    [
        bien(1, "UNIDAD", "1.234,50"),
        bien(2, "UNIDAD", "diez"),
        bien(3, "UNIDAD", "0,001"),
        bien(4, "UNIDAD", "0"),
        bien(5, "UNIDAD", "-5"),
        bien(6, "UNIDAD", "1234567890123"),
        bien(7, "UNIDAD", None),
        servicio(1, "HORA DE SERVICIO", "12,3,4"),
    ],
    {
        "http": 206,
        "creados": [],
        "rechazados": [rechazo(i, MOTIVO_CANTIDAD) for i in range(3, 11)],
    },
)

# 07. Tipo fuera de Bien y Servicio: 206.
caso(
    "test_07_tipo_no_permitido.xlsx",
    "Tipo 'Bienes y servicios' y tipo 'Producto' rechazados; un bien válido.",
    [
        f("Bienes y servicios", "Mixto", DESC_15, "UNIDAD", 1),
        f("Producto", "Producto no válido", DESC_15, "UNIDAD", 1),
        f("Bien", "Bien válido", DESC_15, "UNIDAD", 1),
    ],
    {
        "http": 206,
        "creados": [5],
        "rechazados": [rechazo(3, MOTIVO_TIPO), rechazo(4, MOTIVO_TIPO)],
    },
)

# 08. Falta la columna Unidad: 400.
caso(
    "test_08_falta_columna_unidad.xlsx",
    "El encabezado no tiene la columna Unidad.",
    [["Bien", "Bien de prueba 1", DESC_15, "UNIDAD"]],
    {"http": 400, "creados": [], "rechazados": [], "error": "columnas faltantes: Unidad"},
    columnas=["Tipo", "Nombre", "Descripción", "Cantidad"],
)

# 09. Encabezado sin filas de datos: 400.
caso(
    "test_09_sin_filas_de_datos.xlsx",
    "Encabezado sin ninguna fila de datos.",
    [],
    {"http": 400, "creados": [], "rechazados": []},
)

# 10. Archivo que no es xlsx: 400.
caso(
    "test_10_no_es_xlsx.xlsx",
    "Texto plano con extensión xlsx. Se escribe como bytes, no como libro.",
    [],
    {"http": 400, "creados": [], "rechazados": []},
)
(DIR / "test_10_no_es_xlsx.xlsx").write_bytes(
    b"Tipo,Nombre,Descripcion,Unidad,Cantidad\nBien,texto,UNIDAD,1\n"
)

# 11. Encabezado en la fila 3, fila vacía entre datos: 201.
caso(
    "test_11_filas_vacias_y_encabezado_en_fila_3.xlsx",
    "Encabezado en la fila 3, fila vacía antes del primer dato y entre datos.",
    [
        bien(1, "UNIDAD", 1),
        None,
        servicio(1, "HORA DE SERVICIO", 2),
    ],
    {"http": 201, "creados": [4, 6], "rechazados": []},
    header_row=3,
)

# 12. Lote de 50 filas válidas para medir tiempo (tarea 10.3): 201.
filas_50 = [bien(i, "UNIDAD", i) for i in range(1, 26)] + [
    servicio(i, "HORA DE SERVICIO", i) for i in range(1, 26)
]
caso(
    "test_12_lote_50_filas.xlsx",
    "50 filas válidas (25 bienes y 25 servicios) para medir el tiempo del lote.",
    filas_50,
    {"http": 201, "creados": list(range(3, 53)), "rechazados": []},
)

(DIR / "casos.json").write_text(
    json.dumps(CASOS, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
)
print(f"Generados {len(CASOS)} casos en {DIR}")
