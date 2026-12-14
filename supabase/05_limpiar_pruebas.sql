-- Limpia los datos de prueba que se ven mal en la página (foto rota en "Nuestros trabajos" y "Nombre" en "Quién te atiende").
-- Ejecuta una vez en Supabase: SQL Editor > New query > Run.
delete from galeria where imagen like 'assets/img/%';
delete from equipo where lower(trim(nombre)) in ('nombre','nuevo integrante','nombre apellido');
