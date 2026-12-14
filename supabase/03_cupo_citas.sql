-- Evita dobles reservas y fechas pasadas DESDE la base de datos (no borra nada).
-- Ejecutar en Supabase > SQL Editor. Es seguro repetirlo.
-- OJO: el cupo (2) debe coincidir con "cupoPorHora" de config.js.
create or replace function public.validar_cita() returns trigger
language plpgsql security definer set search_path = public as $$
declare cupo int := 2;
begin
  if new.fecha < (now() at time zone 'America/Lima')::date then
    raise exception 'La fecha no puede ser anterior a hoy';
  end if;
  if new.estado in ('pendiente','confirmada') then
    perform pg_advisory_xact_lock(hashtext(new.fecha::text || ' ' || new.hora));
    if (select count(*) from public.citas
        where fecha = new.fecha and hora = new.hora
          and estado in ('pendiente','confirmada')) >= cupo then
      raise exception 'Horario lleno';
    end if;
  end if;
  return new;
end $$;

drop trigger if exists citas_validar on public.citas;
create trigger citas_validar before insert on public.citas
  for each row execute function public.validar_cita();
