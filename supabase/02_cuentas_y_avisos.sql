-- Ejecuta DESPUÉS de schema.sql. Cuentas de cliente (celular + contraseña) y datos para los avisos de n8n.
create table perfiles(user_id uuid primary key references auth.users on delete cascade, nombre text not null, telefono text unique, creado timestamptz default now());
alter table perfiles enable row level security;
create policy "cliente ve su perfil" on perfiles for select using (user_id = auth.uid());
create policy "admin perfiles" on perfiles for all using (es_admin()) with check (es_admin());

-- Al crear una cuenta se crea su perfil con los datos que envía la página
create function crear_perfil() returns trigger language plpgsql security definer set search_path=public as $$
begin
  insert into perfiles(user_id,nombre,telefono)
  values(new.id, coalesce(new.raw_user_meta_data->>'nombre','Cliente'), new.raw_user_meta_data->>'telefono') on conflict do nothing;
  return new;
end $$;
create trigger al_crear_usuario after insert on auth.users for each row execute function crear_perfil();

-- Las citas pertenecen a una cuenta y registran si n8n ya avisó
alter table citas add column user_id uuid references auth.users on delete set null default auth.uid(),
  add column aviso_confirmacion boolean not null default false, add column aviso_recordatorio boolean not null default false;
drop policy "publico crea cita" on citas;
create policy "cliente crea su cita" on citas for insert to authenticated with check (user_id = auth.uid() and estado = 'pendiente');
create policy "cliente ve sus citas" on citas for select to authenticated using (user_id = auth.uid());
create function cancelar_cita(cid bigint) returns void language sql security definer set search_path=public as
$$ update citas set estado='cancelada' where id=cid and user_id=auth.uid() and estado in ('pendiente','confirmada') and fecha >= current_date $$;
grant execute on function cancelar_cita(bigint) to authenticated;

-- La cartilla de sellos la vincula el admin a la cuenta del cliente (así nadie ve datos ajenos)
alter table clientes add column user_id uuid unique references auth.users on delete set null;
create policy "cliente ve su cartilla" on clientes for select to authenticated using (user_id = auth.uid());
