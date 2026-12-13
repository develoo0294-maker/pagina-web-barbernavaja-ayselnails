-- Fotos del admin: crea el bucket público "fotos" y deja que solo los administradores suban o borren.
-- Ejecuta este archivo una vez en Supabase: SQL Editor > New query > Run. Se puede volver a ejecutar sin problema.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, array['image/webp','image/jpeg','image/png'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = array['image/webp','image/jpeg','image/png'];

drop policy if exists "fotos lectura publica" on storage.objects;
drop policy if exists "fotos admin sube" on storage.objects;
drop policy if exists "fotos admin edita" on storage.objects;
drop policy if exists "fotos admin borra" on storage.objects;

create policy "fotos lectura publica" on storage.objects for select using (bucket_id = 'fotos');
create policy "fotos admin sube" on storage.objects for insert to authenticated with check (bucket_id = 'fotos' and public.es_admin());
create policy "fotos admin edita" on storage.objects for update to authenticated using (bucket_id = 'fotos' and public.es_admin()) with check (bucket_id = 'fotos' and public.es_admin());
create policy "fotos admin borra" on storage.objects for delete to authenticated using (bucket_id = 'fotos' and public.es_admin());
