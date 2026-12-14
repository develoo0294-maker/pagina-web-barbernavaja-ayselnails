-- Cada cliente que crea cuenta recibe su cartilla de sellos automáticamente
-- (0 sellos), y si el local ya lo tenía registrado por celular, se vincula.
-- Ejecutar en Supabase > SQL Editor. Es seguro repetirlo y no borra datos.

create or replace function public.crear_perfil() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  t text := new.raw_user_meta_data->>'telefono';
  n text := coalesce(new.raw_user_meta_data->>'nombre','Cliente');
begin
  insert into public.perfiles (user_id, nombre, telefono) values (new.id, n, t)
  on conflict do nothing;
  if t is not null then
    update public.clientes set user_id = new.id where telefono = t and user_id is null;
    if not found then
      insert into public.clientes (nombre, telefono, user_id) values (n, t, new.id)
      on conflict do nothing;
    end if;
  end if;
  return new;
end $$;

-- Cuentas que ya existían: vincular su cartilla (si ya la tenían) o crearla
update public.clientes c set user_id = p.user_id
from public.perfiles p
where c.telefono = p.telefono and c.user_id is null
  and not exists (select 1 from public.clientes x where x.user_id = p.user_id);

insert into public.clientes (nombre, telefono, user_id)
select p.nombre, p.telefono, p.user_id from public.perfiles p
where p.telefono is not null
  and not exists (select 1 from public.clientes c where c.user_id = p.user_id or c.telefono = p.telefono);

notify pgrst, 'reload schema';
