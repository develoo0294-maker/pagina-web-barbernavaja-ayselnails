-- Corrige permisos de secuencias para INSERT en tablas con columnas IDENTITY.
-- No borra ni modifica datos existentes. Las políticas RLS siguen controlando
-- qué registros puede insertar o modificar cada usuario.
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
