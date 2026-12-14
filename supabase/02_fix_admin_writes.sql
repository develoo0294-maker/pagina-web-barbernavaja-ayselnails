-- Reparación segura para una base ya creada.
-- No borra tablas, citas, servicios, clientes ni usuarios.
-- Ejecutar en Supabase > SQL Editor con un usuario administrador del proyecto.

-- Permisos de escritura para el panel; RLS sigue limitando las operaciones al admin.
grant usage on schema public to authenticated;
grant select, insert, update, delete
  on public.servicios, public.equipo, public.galeria, public.testimonios
  to authenticated;
grant select, insert, update, delete
  on public.citas, public.clientes, public.perfiles to authenticated;
grant select on public.admins to authenticated;
grant usage, select on sequence
  public.servicios_id_seq,
  public.equipo_id_seq,
  public.galeria_id_seq,
  public.testimonios_id_seq,
  public.citas_id_seq,
  public.clientes_id_seq
  to authenticated;
grant execute on function public.es_admin() to authenticated;
grant execute on function public.horas_ocupadas(date, int) to anon, authenticated;
grant execute on function public.cancelar_cita(bigint) to authenticated;

-- Crea o repara el bucket de imágenes sin borrar los archivos que ya tenga.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, array['image/webp','image/jpeg','image/png'])
on conflict (id) do update
  set name = 'fotos', public = true, file_size_limit = 5242880,
      allowed_mime_types = array['image/webp','image/jpeg','image/png'];

-- Las políticas pueden recrearse sin tocar los objetos almacenados.
drop policy if exists "fotos lectura publica" on storage.objects;
drop policy if exists "fotos admin sube" on storage.objects;
drop policy if exists "fotos admin edita" on storage.objects;
drop policy if exists "fotos admin borra" on storage.objects;
create policy "fotos lectura publica" on storage.objects
  for select using (bucket_id = 'fotos');
create policy "fotos admin sube" on storage.objects
  for insert to authenticated with check (bucket_id = 'fotos' and public.es_admin());
create policy "fotos admin edita" on storage.objects
  for update to authenticated using (bucket_id = 'fotos' and public.es_admin())
  with check (bucket_id = 'fotos' and public.es_admin());
create policy "fotos admin borra" on storage.objects
  for delete to authenticated using (bucket_id = 'fotos' and public.es_admin());

notify pgrst, 'reload schema';

-- Resultado esperado: administradores >= 1 y fotos_bucket = true.
-- Si administradores = 0, hay que registrar el correo correcto de Authentication > Users
-- en public.admins. Para hacerlo sin borrar datos, reemplaza el correo y ejecuta:
-- insert into public.admins (user_id)
-- select id from auth.users where lower(email) = lower('TU_CORREO_DE_ADMIN')
-- on conflict do nothing;
-- No vuelvas a ejecutar el SQL completo para corregir permisos o el bucket.
select (select count(*) from public.admins) as administradores,
       exists (select 1 from storage.buckets where id = 'fotos' and public) as fotos_bucket,
       has_table_privilege('authenticated', 'public.equipo', 'update') as admin_puede_actualizar,
       has_sequence_privilege('authenticated', 'public.equipo_id_seq', 'usage') as admin_puede_insertar;
