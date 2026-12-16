# Límite de tiempo de la llamada al serverless de cargue (issue 110)

Este documento explica por qué el cargue masivo de ítems debe terminar en 29 segundos y no en 60. El MID necesita el resultado de cada lote para registrarlo en el CRUD, así que el límite afecta la correctitud del registro.

## Qué se llama y cómo

El MID llama a `CARGUE_MASIVO_SERVERLESS_MID`, que es la URL de una API REST de API Gateway. SAM crea esa API en `cargue_archivo_mid_serverless:template.yaml`, recurso `ServerlessRestApi`. La petición pasa por API Gateway antes de llegar a la función Lambda.

## Por qué 29 s y no 60 s

Los dos números miden cosas distintas:

- **60 s** es el timeout de la función Lambda: cuánto puede ejecutarse el código. Está en `cargue_archivo_mid_serverless:template.yaml`, propiedad `Timeout`.
- **29 s** es el timeout de integración de API Gateway: cuánto espera la puerta de entrada una respuesta del backend antes de responder al cliente. El valor por defecto es 29 s, según la documentación de la consola de AWS (`docs.aws.amazon.com/help-panel/.../apigateway/latest/console/rest-timeout.html`).

Si el serverless tarda 45 s, API Gateway ya cortó la conexión a los 29 s y respondió 504 al MID. El MID no recibe el cuerpo de la respuesta, así que no conoce las filas aceptadas ni las rechazadas, y no puede registrar el resultado en el CRUD. El límite efectivo para registrar un resultado es 29 s, aunque la función tenga 60 s.

## Qué pasa después del corte

La función Lambda no se detiene cuando API Gateway corta la conexión. Sigue escribiendo filas en el CRUD. AWS re:Post documenta este comportamiento en sus respuestas de la comunidad ("Lambda continues to run after ApiGateway request timed out"). No encontré esta afirmación en una página oficial de AWS, así que la tomo como comportamiento confirmado por la comunidad.

## Por qué no se sube el timeout

AWS permite subir el timeout de integración por encima de 29 s en APIs REST regionales y privadas. La documentación de re:Post indica que exige aumentar la cuota de la cuenta, cambiar el método, redeplegar el stage y ajustar el timeout de la función. Eso es un cambio de infraestructura del serverless, que queda fuera de alcance. No verifiqué si la API del serverless es regional o edge.

## Presupuesto del MID

- La llamada HTTP del MID al serverless se configura con un tiempo máximo de 25 s. Ese margen de 4 s deja espacio para que la respuesta llegue antes del corte de API Gateway.
- La lectura de catálogos de Parámetros y el registro en el CRUD ocurren antes y después de esa llamada. No entran en la ventana de 29 s.
- El tiempo de una fila se mide con el endpoint de fila del MID, y el tope de filas se fija con esa medición (tarea 8.4 del change `cargue-masivo-items-solicitud`).

## Riesgo si se excede el límite

Quedan filas creadas sin registro de cargue. Si el usuario vuelve a subir el archivo, se duplican ítems. Mitigación: el MF muestra "resultado desconocido", no reintenta automáticamente y pide revisar la solicitud antes de volver a cargar.

## Descripciones largas

El límite de tiempo no depende del tamaño de las descripciones. En el CRUD, `hist_det_solicitud_cotizacion.descripcion` es `text` sin tope (`cotizaciones_crud:database/agora_cotizaciones.dbml`). El campo `nombre` es `varchar(300)`, así que un nombre de más de 300 caracteres lo rechaza el CRUD fila por fila. Ese caso entra en el flujo de error por fila.

## Fuentes

- Documentación de la consola de AWS API Gateway, timeout de integración por defecto de 29 segundos.
- AWS re:Post, "Resolve Endpoint request timed out 504 errors when API Gateway invokes a Lambda function for long-running operations".
- AWS re:Post, "Lambda continues to run after ApiGateway request timed out" (comunidad, no oficial).
- `cargue_archivo_mid_serverless:template.yaml` (`Timeout`, `ServerlessRestApi`).
