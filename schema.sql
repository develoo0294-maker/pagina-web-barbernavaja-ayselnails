-- Ejecuta este archivo en Supabase: SQL Editor > New query > Run.
create table servicios(id bigint generated always as identity primary key, categoria text not null check (categoria in ('barberia','nails')), nombre text not null, descripcion text, precio numeric, orden int default 0, activo boolean default true);
create table equipo(id bigint generated always as identity primary key, nombre text not null, especialidad text, foto text, orden int default 0, activo boolean default true);
create table galeria(id bigint generated always as identity primary key, imagen text not null, alt text, orden int default 0, activo boolean default true);
create table testimonios(id bigint generated always as identity primary key, autor text, texto text not null, orden int default 0, activo boolean default true);
create table citas(id bigint generated always as identity primary key, nombre text not null, telefono text not null, servicio text not null, fecha date not null, hora text not null, mensaje text, estado text not null default 'pendiente' check (estado in ('pendiente','confirmada','cancelada')), creado timestamptz default now());
create table clientes(id bigint generated always as identity primary key, nombre text not null, telefono text unique not null, cumpleanos date, sellos int not null default 0, creado timestamptz default now());
create table admins(user_id uuid primary key references auth.users on delete cascade);

create function es_admin() returns boolean language sql security definer stable set search_path=public as
$$ select exists(select 1 from public.admins where user_id = auth.uid()) $$;

-- Catálogo: lectura pública solo de lo activo; el admin lo gestiona todo
do $$ declare t text; begin
 foreach t in array array['servicios','equipo','galeria','testimonios'] loop
  execute format('alter table %I enable row level security', t);
  execute format('create policy "publico lee" on %I for select using (activo)', t);
  execute format('create policy "admin todo" on %I for all using (es_admin()) with check (es_admin())', t);
 end loop; end $$;

-- Citas: cualquiera puede crear una (pendiente); solo el admin las ve y gestiona
alter table citas enable row level security;
create policy "publico crea cita" on citas for insert to anon, authenticated with check (estado = 'pendiente');
create policy "admin citas" on citas for all using (es_admin()) with check (es_admin());

-- Fidelidad: solo el admin
alter table clientes enable row level security;
create policy "admin clientes" on clientes for all using (es_admin()) with check (es_admin());

-- Admins: cada uno ve su propio registro
alter table admins enable row level security;
create policy "yo" on admins for select using (user_id = auth.uid());

-- Permisos de API; RLS sigue limitando qué filas puede ver o modificar cada rol.
grant select on public.servicios, public.equipo, public.galeria, public.testimonios to anon, authenticated;
grant insert, update, delete on public.servicios, public.equipo, public.galeria, public.testimonios to authenticated;
grant select, insert, update, delete on public.citas, public.clientes to authenticated;
grant insert on public.citas to anon;
grant select on public.admins to authenticated;

-- Horarios llenos de un día (sin exponer datos de clientes)
create function horas_ocupadas(f date, cupo int default 1) returns setof text language sql security definer stable set search_path=public as
$$ select hora from citas where fecha = f and estado in ('pendiente','confirmada') group by hora having count(*) >= cupo $$;
grant execute on function horas_ocupadas(date, int) to anon, authenticated;

-- Datos de ejemplo (edítalos luego desde admin.html)
insert into servicios(categoria,nombre,descripcion,precio,orden) values
('barberia','Corte clásico','Tijera y máquina, acabado limpio.',35,1),('barberia','Degradado (fade)','Bajo, medio o alto, con difuminado preciso.',40,2),
('barberia','Arreglo de barba','Perfilado y definición del contorno.',25,3),('barberia','Afeitado con toalla caliente','Ritual completo con navaja.',40,4),
('barberia','Corte + barba','El combo más pedido.',60,5),('barberia','Diseño de cejas','Limpieza y forma natural.',15,6),
('nails','Manicure','Limpieza, forma y esmaltado.',30,1),('nails','Pedicure','Cuidado completo de pies.',40,2),('nails','Uñas acrílicas','Extensión y diseño a tu gusto.',90,3),
('nails','Gel','Brillo y resistencia por semanas.',70,4),('nails','Esmaltado semipermanente','Color duradero sin dañar.',45,5),
('nails','Nail art','Diseños a mano, desde sutiles hasta atrevidos.',15,6),('nails','Retiro de uñas','Retiro seguro de acrílico, gel o semipermanente.',20,7);
insert into testimonios(autor,texto,orden) values
('Angela Torres','Excelente atención. Es un salón doble, de manicura y barbería.',1),('Karla Keiko Torres Guerra','Excelente servicio, muy buen acabado. Recomendado.',2),('Aracely Silva','Qué hermoso el lugar, lo recomiendo.',3);

-- Después de crear tu usuario en Authentication > Users, hazlo administrador (cambia el correo):
-- insert into admins(user_id) select id from auth.users where email = 'tu@correo.com';
