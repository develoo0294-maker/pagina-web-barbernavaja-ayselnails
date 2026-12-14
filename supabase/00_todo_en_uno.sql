-- =====================================================================
--  NAVAJA BRAVA & AYSEL NAILS  -  Base de datos completa en UN solo archivo
--  Inicializador completo para un proyecto nuevo. Ejecutar solo una vez.
--  NO lo vuelvas a ejecutar para reparar permisos o fotos: la Parte 1 borra datos.
--  Para reparar una base ya creada, usa supabase/02_fix_admin_writes.sql.
--  Supabase > SQL Editor > New query > pega TODO este archivo > Run
--
--  OJO: la PARTE 1 borra y vuelve a crear las tablas del sitio.
--  Se pierden: citas, cartillas de clientes, servicios, equipo, fotos
--  (los registros) y reseñas. NO se borran los usuarios de Authentication
--  ni los archivos ya subidos al bucket "fotos".
-- =====================================================================

-- ---------- PARTE 1: LIMPIAR LO ANTERIOR ----------
drop trigger if exists al_crear_usuario on auth.users;
drop policy if exists "fotos lectura publica" on storage.objects;
drop policy if exists "fotos admin sube"      on storage.objects;
drop policy if exists "fotos admin edita"     on storage.objects;
drop policy if exists "fotos admin borra"     on storage.objects;
drop table if exists public.perfiles, public.citas, public.clientes, public.servicios,
                     public.equipo, public.galeria, public.testimonios, public.admins cascade;
drop function if exists public.crear_perfil()        cascade;
drop function if exists public.cancelar_cita(bigint) cascade;
drop function if exists public.horas_ocupadas(date, int) cascade;
drop function if exists public.es_admin()            cascade;

-- ---------- PARTE 2: TABLAS ----------
create table public.admins (
  user_id uuid primary key references auth.users on delete cascade
);

create table public.servicios (
  id bigint generated always as identity primary key,
  categoria text not null check (categoria in ('barberia','nails')),
  nombre text not null,
  descripcion text,
  precio numeric,
  orden int default 0,
  activo boolean not null default true
);

create table public.equipo (
  id bigint generated always as identity primary key,
  nombre text not null,
  especialidad text,
  foto text,
  orden int default 0,
  activo boolean not null default true
);

create table public.galeria (
  id bigint generated always as identity primary key,
  imagen text not null,
  alt text,
  orden int default 0,
  activo boolean not null default true
);

create table public.testimonios (
  id bigint generated always as identity primary key,
  autor text,
  texto text not null,
  orden int default 0,
  activo boolean not null default true
);

create table public.perfiles (
  user_id uuid primary key references auth.users on delete cascade,
  nombre text not null,
  telefono text unique,
  creado timestamptz default now()
);

create table public.citas (
  id bigint generated always as identity primary key,
  nombre text not null,
  telefono text not null,
  servicio text not null,
  fecha date not null,
  hora text not null,
  mensaje text,
  estado text not null default 'pendiente' check (estado in ('pendiente','confirmada','cancelada')),
  creado timestamptz default now(),
  user_id uuid references auth.users on delete set null default auth.uid(),
  aviso_confirmacion boolean not null default false,
  aviso_recordatorio boolean not null default false
);

create table public.clientes (
  id bigint generated always as identity primary key,
  nombre text not null,
  telefono text unique not null,
  cumpleanos date,
  sellos int not null default 0,
  creado timestamptz default now(),
  user_id uuid unique references auth.users on delete set null
);

-- ---------- PARTE 3: FUNCIONES ----------
create function public.es_admin() returns boolean
language sql security definer stable set search_path = public as
$$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

-- Al crear una cuenta de cliente se crea su perfil con los datos que envía la página
create function public.crear_perfil() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfiles (user_id, nombre, telefono)
  values (new.id, coalesce(new.raw_user_meta_data->>'nombre','Cliente'), new.raw_user_meta_data->>'telefono')
  on conflict do nothing;
  return new;
end $$;
create trigger al_crear_usuario after insert on auth.users
  for each row execute function public.crear_perfil();

-- Horarios llenos de un día (sin mostrar datos de clientes)
create function public.horas_ocupadas(f date, cupo int default 1) returns setof text
language sql security definer stable set search_path = public as
$$ select hora from public.citas
   where fecha = f and estado in ('pendiente','confirmada')
   group by hora having count(*) >= cupo $$;

-- El cliente cancela solo sus propias citas futuras
create function public.cancelar_cita(cid bigint) returns void
language sql security definer set search_path = public as
$$ update public.citas set estado = 'cancelada'
   where id = cid and user_id = auth.uid()
     and estado in ('pendiente','confirmada') and fecha >= current_date $$;

-- ---------- PARTE 4: SEGURIDAD (quién ve y cambia qué) ----------
-- Catálogo: todos ven lo visible; el admin gestiona todo
do $$ declare t text; begin
  foreach t in array array['servicios','equipo','galeria','testimonios'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "publico lee" on public.%I for select using (activo)', t);
    execute format('create policy "admin todo" on public.%I for all using (public.es_admin()) with check (public.es_admin())', t);
  end loop;
end $$;

alter table public.admins enable row level security;
create policy "yo" on public.admins for select using (user_id = auth.uid());

alter table public.perfiles enable row level security;
create policy "cliente ve su perfil" on public.perfiles for select using (user_id = auth.uid());
create policy "admin perfiles" on public.perfiles for all using (public.es_admin()) with check (public.es_admin());

alter table public.citas enable row level security;
create policy "cliente crea su cita" on public.citas for insert to authenticated
  with check (user_id = auth.uid() and estado = 'pendiente');
create policy "cliente ve sus citas" on public.citas for select to authenticated using (user_id = auth.uid());
create policy "admin citas" on public.citas for all using (public.es_admin()) with check (public.es_admin());

alter table public.clientes enable row level security;
create policy "cliente ve su cartilla" on public.clientes for select to authenticated using (user_id = auth.uid());
create policy "admin clientes" on public.clientes for all using (public.es_admin()) with check (public.es_admin());

-- ---------- PARTE 5: PERMISOS DE LA API ----------
-- (Supabase ya no da estos permisos solo; sin ellos sale "permission denied for table ...")
grant usage on schema public to anon, authenticated, service_role;

grant select on public.servicios, public.equipo, public.galeria, public.testimonios to anon, authenticated;
grant insert, update, delete on public.servicios, public.equipo, public.galeria, public.testimonios to authenticated;
grant select, insert, update, delete on public.citas, public.clientes, public.perfiles to authenticated;
grant select on public.admins to authenticated;
-- Los INSERT con columnas identity también necesitan permiso sobre sus secuencias.
grant usage, select on sequence public.servicios_id_seq, public.equipo_id_seq,
  public.galeria_id_seq, public.testimonios_id_seq, public.citas_id_seq,
  public.clientes_id_seq to authenticated;

grant execute on function public.es_admin()                 to anon, authenticated;
grant execute on function public.horas_ocupadas(date, int) to anon, authenticated;
grant execute on function public.cancelar_cita(bigint)      to authenticated;

-- n8n usa la clave service_role: necesita acceso a las tablas
grant all on all tables    in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant all on all functions in schema public to service_role;

-- ---------- PARTE 6: ESPACIO DE FOTOS (Storage) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, array['image/webp','image/jpeg','image/png'])
on conflict (id) do update
  set public = true, file_size_limit = 5242880, allowed_mime_types = array['image/webp','image/jpeg','image/png'];

create policy "fotos lectura publica" on storage.objects for select using (bucket_id = 'fotos');
create policy "fotos admin sube"  on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and public.es_admin());
create policy "fotos admin edita" on storage.objects for update to authenticated
  using (bucket_id = 'fotos' and public.es_admin()) with check (bucket_id = 'fotos' and public.es_admin());
create policy "fotos admin borra" on storage.objects for delete to authenticated
  using (bucket_id = 'fotos' and public.es_admin());

-- ---------- PARTE 7: DATOS INICIALES (precios en blanco = "Consultar") ----------
insert into public.servicios (categoria, nombre, orden) values
 ('barberia','Corte clásico',1), ('barberia','Corte moderno',2), ('barberia','Diseño de barba',3),
 ('barberia','Corte de niños',4), ('barberia','Lavado',5), ('barberia','Mascarilla',6),
 ('barberia','Sesión de vaporización',7), ('barberia','Pigmentación',8), ('barberia','Servicio VIP',9),
 ('barberia','Tatuajes',10), ('barberia','Piercing',11),
 ('nails','Manicure gel y acrigel',1), ('nails','Pedicure gel',2), ('nails','Uñas acrílicas',3),
 ('nails','Manicure y pedicure',4), ('nails','Combinada (rusa y hardware)',5), ('nails','Baby boomer',6),
 ('nails','Ojo de gato',7), ('nails','Encapsuladas',8), ('nails','Esculpidas',9),
 ('nails','Reconstrucción de uñas',10);

insert into public.testimonios (autor, texto, orden) values
 ('Angela Torres','Excelente atención. Es un salón doble, de manicura y barbería.',1),
 ('Karla Keiko Torres Guerra','Excelente servicio, muy buen acabado. Recomendado.',2),
 ('Aracely Silva','Qué hermoso el lugar, lo recomiendo.',3);

-- Recupera los perfiles de las cuentas de clientes que ya existían
insert into public.perfiles (user_id, nombre, telefono)
select id, coalesce(raw_user_meta_data->>'nombre','Cliente'), raw_user_meta_data->>'telefono'
from auth.users on conflict do nothing;

-- ---------- PARTE 8: TU USUARIO ADMINISTRADOR ----------
-- >>> CAMBIA el correo por el que usas para entrar a /admin (entre las comillas) <<<
insert into public.admins (user_id)
select id from auth.users where lower(email) = lower('PON_AQUI_TU_CORREO@ejemplo.com')
on conflict do nothing;

-- Avisa a Supabase de que las tablas cambiaron (si no, la API puede no «verlas»)
notify pgrst, 'reload schema';

-- ---------- COMPROBACIÓN (debe salir: administradores 1, servicios 21, y los tres "true") ----------
select
  (select count(*) from public.admins)    as administradores,
  (select count(*) from public.servicios) as servicios,
  has_table_privilege('authenticated','public.equipo','insert') as admin_puede_escribir,
  has_table_privilege('anon','public.equipo','select')          as publico_puede_leer,
  exists (select 1 from storage.buckets where id = 'fotos' and public) as espacio_de_fotos;
