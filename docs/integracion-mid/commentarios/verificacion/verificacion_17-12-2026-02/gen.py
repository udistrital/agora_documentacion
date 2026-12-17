import openpyxl
DESC = "Descripción válida de prueba"  # 27 caracteres, cumple el mínimo de 15
def libro(nombre, filas, encabezado_col="C", fila_enc=2):
    wb = openpyxl.Workbook(); ws = wb.active
    ws["A1"] = "Carga de ítems de solicitud"
    cols = ["Tipo", "Nombre", "Descripción", "Unidad", "Cantidad"]
    base = ord(encabezado_col)
    for i, c in enumerate(cols):
        ws[f"{chr(base+i)}{fila_enc}"] = c
    r = fila_enc + 1
    for f in filas:
        for i, v in enumerate(f):
            ws[f"{chr(base+i)}{r}"] = v
        r += 1
    wb.save(nombre)
validas = ("Bien", "Bien válido", DESC, "UNIDAD", "2")
# A: letras C-G, fila 3 válida, fila 4 con Tipo mixto y Unidad inexistente.
libro("caso_A.xlsx", [validas, ("Bienes y servicios", "Fila doble", DESC, "QUILO", "5")])
# B: nombre de 301 caracteres.
libro("caso_B.xlsx", [validas, ("Bien", "N" * 301, DESC, "UNIDAD", "2")], "A", 1)
# C: unidad de 80 caracteres sin catálogo.
libro("caso_C.xlsx", [validas, ("Bien", "Bien largo", DESC, "U" * 80, "2")])
# D: cantidad numérica -5 y cantidad vacía.
libro("caso_D.xlsx", [validas, ("Bien", "Cant negativa", DESC, "UNIDAD", -5), ("Bien", "Cant vacía", DESC, "UNIDAD", None)])
print("ok")
