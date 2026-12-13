-- Reemplaza los servicios de ejemplo por los del banner. Precios en blanco: ponlos desde admin.html.
delete from servicios;
insert into servicios(categoria,nombre,descripcion,precio,orden) values
('barberia','Corte clásico',null,null,1),('barberia','Corte moderno',null,null,2),('barberia','Diseño de barba',null,null,3),('barberia','Corte de niños',null,null,4),('barberia','Lavado',null,null,5),('barberia','Mascarilla',null,null,6),('barberia','Sesión de vaporización',null,null,7),('barberia','Pigmentación',null,null,8),('barberia','Servicio VIP',null,null,9),
('nails','Manicure gel y acrigel',null,null,1),('nails','Pedicure gel',null,null,2),('nails','Uñas acrílicas',null,null,3),('nails','Manicure y pedicure',null,null,4),('nails','Combinada (rusa y hardware)',null,null,5),('nails','Baby boomer',null,null,6),('nails','Ojo de gato',null,null,7),('nails','Encapsuladas',null,null,8),('nails','Esculpidas',null,null,9),('nails','Reconstrucción de uñas',null,null,10);
