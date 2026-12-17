import base64, json, sys, urllib.request, urllib.error
url = "http://localhost:8084/v1/solicitud/1/detalle/cargue-masivo"
for caso in sys.argv[1:]:
    with open(f"{caso}.xlsx", "rb") as f:
        cuerpo = {"base64data": base64.b64encode(f.read()).decode(), "enlace_plantilla": "https://ejemplo.invalid/prueba", "UsuarioCreacionId": 6635}
    req = urllib.request.Request(url, data=json.dumps(cuerpo).encode(), headers={"Content-Type": "application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            code, body = r.status, r.read().decode()
    except urllib.error.HTTPError as e:
        code, body = e.code, e.read().decode()
    print(f"== {caso} HTTP {code}")
    print(json.dumps(json.loads(body), ensure_ascii=False, indent=1)[:2500])
