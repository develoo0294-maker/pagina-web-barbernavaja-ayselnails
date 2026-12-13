# Navaja Brava & Aysel Nails

Sitio web estático para reservas, catálogo de servicios y administración. Se publica desde la raíz del repositorio en Cloudflare Workers/Pages.

## Configuración de Supabase

1. En SQL Editor, ejecuta `supabase/schema.sql`, `supabase/02_cuentas_y_avisos.sql` y `supabase/03_servicios_reales.sql`, en ese orden. La última migración reemplaza los servicios actuales por los del catálogo del sitio y deja los precios vacíos para configurarlos desde `admin.html`.
2. `config.js` contiene la URL y la clave pública (`publishable`) del proyecto. Esa clave puede estar en el navegador; nunca pongas una clave `service_role` o `secret` en ese archivo.
3. En Supabase Authentication, crea el usuario administrador. Añade su UUID a `public.admins` desde SQL Editor para habilitar el panel `/admin.html`.
4. Las cuentas de clientes usan un correo sintético derivado del celular. Desactiva la confirmación por correo en Authentication o los clientes no podrán completar el registro con ese correo ficticio.
5. Configura los dominios publicados en Authentication → URL Configuration.

## Avisos por WhatsApp con n8n (opcional)

Importa `n8n/avisos-whatsapp.json` en n8n. En el nodo `Config`, verifica la URL de Supabase y completa la clave `service_role`, el token de WhatsApp Cloud API y el Phone Number ID. Mantén esos secretos únicamente dentro de n8n. Crea y aprueba las plantillas `confirmacion_cita` y `recordatorio_cita` indicadas en `n8n/README.md`, y luego activa el flujo.

El flujo revisa cada 10 minutos las citas confirmadas y envía una confirmación y un recordatorio dentro de las 24 horas previas, una sola vez por cita.

## Archivos principales

- `index.html`: sitio público, formulario de citas y cuenta de cliente.
- `admin.html`: panel para administrar citas, servicios, equipo, galería, testimonios y fidelidad.
- `config.js`: datos del negocio y configuración pública de Supabase.
- `supabase/schema.sql`: tablas, políticas RLS, permisos y función de disponibilidad.
- `supabase/02_cuentas_y_avisos.sql`: migración de cuentas de clientes y avisos.
- `supabase/03_servicios_reales.sql`: carga el catálogo actual de servicios y deja los precios por configurar.
- `assets/`: logos y favicon.

Las claves privadas no deben subirse a GitHub. Las imágenes añadidas por el administrador deben guardarse en `assets/img/` y referenciarse con una ruta relativa.
