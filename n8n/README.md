# Avisos de citas por WhatsApp con n8n

El flujo `avisos-whatsapp.json` corre cada 10 minutos y hace dos cosas:
1. **Confirmación:** cuando el admin confirma una cita, envía un mensaje al celular del cliente (una sola vez).
2. **Recordatorio:** envía un mensaje a las citas confirmadas que empiezan en menos de 24 horas (una sola vez).

Solo se avisa de citas **confirmadas por el admin**; así nadie puede hacer que el sistema escriba a un número ajeno.

## Pasos
1. En n8n: Workflows > Import from file > `avisos-whatsapp.json`.
2. Abre el nodo **Config** y pega: URL de Supabase, la clave `service_role` (solo vive en n8n, nunca en la web), el token de WhatsApp Cloud API y el Phone Number ID.
3. En Meta (WhatsApp Business) crea y aprueba dos plantillas en español:
   - `confirmacion_cita`: "Hola {{1}}, tu cita en Navaja Brava y Aysel Nails está confirmada para el {{2}} a las {{3}} ({{4}}). ¡Te esperamos!"
   - `recordatorio_cita`: "Hola {{1}}, te recordamos tu cita del {{2}} a las {{3}} ({{4}}). Si no puedes venir, cancélala desde Mi cuenta o respóndenos por aquí."
4. Activa el workflow.

Si prefieres otro envío (Evolution API, WAHA), reemplaza los dos nodos "WhatsApp ..." por tu petición; el resto no cambia. Los mensajes por API no oficial pueden hacer que bloqueen el número.
