#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ISSUE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BASE_URL="${BASE_URL:-http://localhost:18080}"
RUN_ID="$(date '+%Y%m%d_%H%M%S')"
OUT="$ISSUE_DIR/resultados"
HTTP_DIR="$OUT/http/$RUN_ID"

mkdir -p "$HTTP_DIR"
SUMMARY="$OUT/resumen_lectura_$RUN_ID.tsv"

printf 'escenario\tesperado\tobtenido\tresultado\n' > "$SUMMARY"

run_case() {
  local name="$1"
  local method="$2"
  local path="$3"
  local expected="$4"
  local data="${5:-}"
  local status="000"

  if [[ -n "$data" ]]; then
    status="$(curl -sS -X "$method" \
      -H 'Content-Type: application/json' \
      -D "$HTTP_DIR/$name.headers" \
      -o "$HTTP_DIR/$name.json" \
      -w '%{http_code}' \
      "$BASE_URL$path" \
      --data "$data" 2>"$HTTP_DIR/$name.error")" || status="000"
  else
    status="$(curl -sS -X "$method" \
      -D "$HTTP_DIR/$name.headers" \
      -o "$HTTP_DIR/$name.json" \
      -w '%{http_code}' \
      "$BASE_URL$path" 2>"$HTTP_DIR/$name.error")" || status="000"
  fi

  local result="FALLIDO"
  [[ "$status" == "$expected" ]] && result="APROBADO"

  printf '%s\t%s\t%s\t%s\n' \
    "$name" "$expected" "$status" "$result" >> "$SUMMARY"

  printf '%-30s esperado=%s obtenido=%s %s\n' \
    "$name" "$expected" "$status" "$result"
}

echo "Ejecución: $RUN_ID"
echo "MID: $BASE_URL"
echo "Evidencias: $HTTP_DIR"
echo

run_case "MID_HEALTH" GET "/" 200
run_case "LISTA_PROVEEDORES" POST "/v1/proveedor/consulta/lista" 200 '{}'
run_case "PROVEEDOR_INEXISTENTE" POST "/v1/proveedor/consulta" 404 '{"id":999999}'

echo
echo "Resumen: $SUMMARY"
echo "Las pruebas de escritura y actualización no se ejecutan en esta suite."
