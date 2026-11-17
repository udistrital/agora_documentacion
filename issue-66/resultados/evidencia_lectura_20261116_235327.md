# Evidencia de ejecución automatizada — Issue #66

**Ejecución:** 20261116_235327
**Fecha:** 16 de noviembre de 2026
**Servicio:** agora_mid
**URL:** http://localhost:18080

## Resultados

| Prueba | HTTP esperado | HTTP obtenido | Resultado |
|---|---:|---:|---|
| MID_HEALTH | 200 | 200 | APROBADO |
| CON-04 — Consulta de listado vacío | 200 | 200 | APROBADO |
| CON-03 — Consulta de proveedor inexistente | 404 | 404 | APROBADO |

## Respuestas verificadas

- MID_HEALTH: `{"status":"ok"}`
- CON-04: `Success: true`, `Data: []`, `Total: 0`.
- CON-03: `Success: false`, `Status: 404`, `Data: null`.

## Evidencias HTTP

`resultados/http/20261116_235327/`

## Resumen

`resultados/resumen_lectura_20261116_235327.tsv`

## Alcance y limitaciones

Las consultas de listado vacío y proveedor inexistente quedaron aprobadas. La disponibilidad del MID también fue verificada.

Esta ejecución no demuestra creación, actualización, lectura posterior a escritura ni persistencia en PostgreSQL. Esos escenarios siguen pendientes de resolver las incompatibilidades de contrato entre MID y CRUD.
