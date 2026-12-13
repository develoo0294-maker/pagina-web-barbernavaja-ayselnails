/* Configuración del sitio. La clave "anon" es pública: la seguridad la dan las políticas RLS de Supabase.
   NUNCA pongas aquí la clave "service_role". */
window.APP_CONFIG = {
  supabaseUrl: "https://bwrsaunwurkgghjtqxqh.supabase.co",
  supabaseAnonKey: "sb_publishable_26i63TcaUBzMD0PC-kn6Jg_VVpKrl7Q",
  cuentaDominio: "cuentas.navajabrava.pe", // dominio ficticio para las cuentas por celular; no se envían correos
  sellosMeta: 4,        // sellos para completar la cartilla
  cupoPorHora: 2,       // citas simultáneas por horario (cuántos profesionales atienden a la vez)
  negocio: {
    nombre: "Navaja Brava y Aysel Nails",
    direccion: "Av. La Playa Mz.D - Lt.24, Ventanilla 07061",
    horario: "Todos los días, 9:00 a. m. – 10:00 p. m.",
    telefono: "927 737 081",
    whatsapp: "51927737081",   // solo dígitos, con código de país
    instagram: "",             // vacío = se oculta el ícono
    facebook: "",
    resenasUrl: "https://share.google/GwZCin1LYTElHbeYx",
    agendaUrl: "",             // FUTURO: enlace de la agenda en línea; si lo pones, los botones "Reservar" van allí
    promoFin: "2026-12-15",    // la promo "ven con un amigo" se oculta sola después de esta fecha
    moneda: "S/",
    horaInicio: 9, horaFin: 22 // primera cita 9:00; última 21:30
  }
};
