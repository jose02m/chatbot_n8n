Arquitectura del sistema

El sistema implementa un chatbot conversacional orquestado con n8n, que interactúa con el usuario a través de Telegram.
El workflow gestiona sesiones, autenticación por correo, selección de opciones de menú y ejecución de subflujos.

Los principales componentes del sistema son:

Telegram Bot → Canal de comunicación con el usuario.
Webhook n8n → Punto de entrada del chatbot.
Supabase → Base de datos para sesiones y auditoría.
OpenAI → Extracción de datos estructurados desde el mensaje del usuario.
Gmail → Envío del código de verificación.
Subflujos n8n → Ejecución de acciones según la opción seleccionada.
Fakestore API → Fuente de datos para productos.

---
ARQUITECTURA DEL CHATBOT

![alt text](mermaid-diagram.png)
---

Flujo conversacional del chatbot

El chatbot implementa una máquina de estados conversacional para controlar el flujo de interacción con el usuario.

Estados utilizados:

AWAITING_EMAIL
AWAITING_CODE
AWAITING_MENU
AWAITING_QUERY
LOCKED

1. Inicio de conversación

El usuario inicia la conversación a través de Telegram.
El mensaje es recibido por un Webhook en n8n, que consulta si el usuario ya tiene una sesión registrada en Supabase.

Si es un usuario nuevo:
- Se crea una sesión.
- Se solicita el correo electrónico.

2. Verificación por correo

Cuando el usuario envía su email:

- Se genera un código aleatorio de 4 dígitos.
- El código se guarda en Supabase.
- El código es enviado al usuario mediante Gmail.
- El chatbot queda en estado: AWAITING_CODE

3. Validación del código

El usuario envía el código recibido.
El sistema verifica:
	Si el código coincide → sesión verificada.
	Si el código no coincide → se registra auditoría y se solicita nuevamente.
Cuando la validación es exitosa se muestra el menú.

Dependiendo de la opción enviada por el usuario:

Opción 1 — Actualizar productos
Ejecuta el subflujo 1_Actualizar_Productos
Consume datos desde Fakestore API

Opción 2 — Informe de productos
Solicita una consulta al usuario
Ejecuta 2_Informe_Productos
Genera un reporte HTML
Envía el enlace por correo

Opción 3 — Terminar sesión
Ejecuta 3_Terminar_Sesion
Finaliza la sesión del usuario

5. Manejo de errores

Si el usuario envía una opción inválida:
El usuario es marcado como LOCKED
El chatbot responde: No puedo continuar.

6. Reactivación del usuario

Para desbloquear el flujo, el usuario debe enviar exactamente la palabra: Solfix-Airis
Si coincide: el sistema desbloquea al usuario
vuelve a mostrar el menú

Auditoría

Todas las acciones relevantes del chatbot se registran en la tabla:
audit_logs
Eventos registrados:
generación de código
verificación de código
selección de menú
opciones inválidas
desbloqueo del usuario

Esto permite mantener trazabilidad completa de la interacción del usuario.

Tecnologías utilizadas
n8n → Orquestación del chatbot
Telegram Bot API → Canal de interacción con el usuario
Supabase → Base de datos y almacenamiento de sesiones
OpenAI API → Extracción estructurada de datos del mensaje
Gmail API → Envío de códigos de verificación
Fakestore API → Fuente de datos de productos