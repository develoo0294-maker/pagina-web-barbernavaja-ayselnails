-- Reparar permisos: arregla el error "permission denied for table ..." en el admin.
-- Es seguro ejecutarlo varias veces. Supabase > SQL Editor > New query > pega todo > Run.

grant usage on schema public to anon, authenticated;

-- Catálogo (servicios, equipo, fotos, reseñas): todos leen; solo el admin escribe (lo controlan las políticas)
grant select on public.servicios, public.equipo, public.galeria, public.testimonios to anon, authenticated;
grant insert, update, delete on public.servicios, public.equipo, public.galeria, public.testimonios to authenticated;

-- Citas, clientes, cuentas
grant select, insert, update, delete on public.citas, public.clientes to authenticated;
grant insert on public.citas to anon;
grant select on public.admins to authenticated;
do $$ begin
  if to_regclass('public.perfiles') is not null then
    execute 'grant select, insert, update, delete on public.perfiles to authenticated';
  end if;
end $$;

-- Funciones que usa la página
grant execute on function public.es_admin() to anon, authenticated;
grant execute on function public.horas_ocupadas(date, int) to anon, authenticated;
grant execute on function public.cancelar_cita(bigint) to authenticated;

-- Políticas del catálogo (se recrean para asegurar que existan)
do $$ declare t text; begin
  foreach t in array array['servicios','equipo','galeria','testimonios'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "publico lee" on public.%I', t);
    execute format('drop policy if exists "admin todo" on public.%I', t);
    execute format('create policy "publico lee" on public.%I for select using (activo)', t);
    execute format('create policy "admin todo" on public.%I for all using (public.es_admin()) with check (public.es_admin())', t);
  end loop;
end $$;

-- Comprobación: debe mostrar "true" en las tres columnas
select has_table_privilege('authenticated','public.equipo','insert') as puede_insertar,
       has_table_privilege('authenticated','public.equipo','update') as puede_editar,
       has_table_privilege('anon','public.equipo','select') as publico_lee;
