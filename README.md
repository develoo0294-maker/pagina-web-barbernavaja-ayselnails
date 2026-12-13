# Navaja Brava & Aysel Nails

Sitio web estático para el negocio. No requiere instalar dependencias ni compilar: GitHub Pages puede publicar directamente desde la raíz de `main`.

## Configuración antes de publicar

1. Crea un proyecto en Supabase y ejecuta [`supabase/schema.sql`](supabase/schema.sql) una sola vez desde **SQL Editor**. El archivo `schema.sql` de la raíz contiene la misma configuración para facilitar el acceso.
2. Copia la URL del proyecto y su clave pública `anon` (o `publishable`) en [`config.js`](config.js). No uses la clave `service_role` en el sitio.
3. En Supabase Authentication, crea el usuario del panel. Luego ejecuta el `INSERT` comentado al final del SQL con el correo de ese usuario para darle acceso de administrador.
4. En la configuración de Authentication del proyecto, añade el dominio publicado a la lista de URL permitidas. Si usas inicio de sesión por enlace, configura también la URL de redirección.
5. Reemplaza las fotos de ejemplo por imágenes reales si las tienes. Las rutas de imágenes del sitio deben ser relativas a la raíz del repositorio; el panel espera fotos adicionales en `assets/img/`.

La clave `anon` es pública y queda visible en el navegador. La seguridad de los datos depende de las políticas RLS del SQL; nunca publiques una clave `service_role`.

## Publicación en GitHub Pages

Sube todos los archivos y carpetas del repositorio a la rama `main`. En **Settings → Pages**, selecciona **Deploy from a branch**, la rama `main` y la carpeta `/ (root)`. El sitio quedará disponible en la URL que GitHub asigne. `index.html`, `config.js` y `assets/` deben permanecer en la raíz y conservar sus nombres.

El archivo [`_headers`](_headers) aplica cabeceras en proveedores que lo admiten, como Cloudflare Pages; GitHub Pages no procesa ese archivo.

## Rutas principales

- `index.html`: página pública, formulario de reservas y catálogo.
- `admin.html`: panel privado de administración.
- `config.js`: datos del negocio y configuración pública de Supabase.
- `supabase/schema.sql`: tablas, políticas de acceso y datos iniciales.
- `assets/`: logos y favicon usados por la página.
