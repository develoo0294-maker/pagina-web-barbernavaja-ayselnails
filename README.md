# Navaja Brava & Aysel Nails

Sitio web estático para reservas, catálogo de servicios y administración. Se publica desde la raíz del repositorio en Cloudflare Workers/Pages.

## Configuración de Supabase (paso a paso)

1. En Supabase > Authentication > Users, crea tu usuario administrador (Add user, con la casilla de confirmar el correo marcada). Anota el correo.
2. Abre `supabase/00_todo_en_uno.sql`, busca `PON_AQUI_TU_CORREO@ejemplo.com` (Parte 8) y cámbialo por ese correo.
3. `00_todo_en_uno.sql` es un inicializador para ejecutar una sola vez. Si ya había tablas, las elimina y las crea de nuevo. **No lo vuelvas a ejecutar para arreglar permisos o fotos**: puedes perder citas y cambios.
4. El último resultado debe mostrar `administradores 1`, `servicios 21` y los tres `true`. Si `administradores` sale 0, el correo no coincide: corrige la Parte 8 y ejecútala sola.
5. Authentication > Sign In / Providers: desactiva "Confirm email" (las cuentas de clientes usan un correo ficticio derivado del celular).
6. Authentication > URL Configuration: pon la dirección publicada de la página en Site URL.
7. `config.js` ya tiene la URL y la clave pública (`publishable`) de tu proyecto. Nunca pongas una clave `service_role` o `secret` ahí.

## Avisos por WhatsApp con n8n (opcional)

Importa `n8n/avisos-whatsapp.json` en n8n. En el nodo `Config`, verifica la URL de Supabase y completa la clave `service_role`, el token de WhatsApp Cloud API y el Phone Number ID. Mantén esos secretos únicamente dentro de n8n. Crea y aprueba las plantillas `confirmacion_cita` y `recordatorio_cita` indicadas en `n8n/README.md`, y luego activa el flujo.

El flujo revisa cada 10 minutos las citas confirmadas y envía una confirmación y un recordatorio dentro de las 24 horas previas, una sola vez por cita.

## Archivos principales

- `index.html`: sitio público, formulario de citas y cuenta de cliente.
- `admin.html`: panel para administrar citas, servicios, equipo, galería, testimonios y fidelidad.
- `diagnostico.html`: página para revisar la conexión con Supabase paso a paso (`/diagnostico.html`).
- `config.js`: datos del negocio y configuración pública de Supabase.
- `supabase/00_todo_en_uno.sql`: inicializador de la base (tablas, seguridad, permisos, espacio de fotos y datos iniciales). Ejecutar una sola vez.
- `supabase/02_fix_admin_writes.sql`: reparación segura de permisos de escritura y Storage para una base existente; no elimina datos.
- `assets/`: logos y favicon.

Las claves privadas no deben subirse a GitHub. Las fotos de la galería y del equipo se suben desde `admin.html` (botones "Agregar fotos" y "Subir foto"): se reducen, se pasan a webp y se guardan en el bucket público `fotos` de Supabase. Los logos y el favicon siguen en `assets/`.
