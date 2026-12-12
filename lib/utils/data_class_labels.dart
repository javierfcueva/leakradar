// La API entrega los tipos de datos en inglés.
class DataClassLabels {
  DataClassLabels._();

  static const _labels = {
    'Account balances': 'Saldos de cuenta',
    'Ages': 'Edades',
    'Auth tokens': 'Tokens de autenticación',
    'Avatars': 'Avatares',
    'Bank account numbers': 'Cuentas bancarias',
    'Browser user agent details': 'Datos del navegador',
    'Credit cards': 'Tarjetas de crédito',
    'Dates of birth': 'Fechas de nacimiento',
    'Device information': 'Información del dispositivo',
    'Education levels': 'Nivel educativo',
    'Email addresses': 'Correos electrónicos',
    'Employers': 'Empleadores',
    'Forum posts': 'Publicaciones en foros',
    'Genders': 'Géneros',
    'Geographic locations': 'Ubicaciones geográficas',
    'Government issued IDs': 'Documentos de identidad',
    'Historical passwords': 'Contraseñas antiguas',
    'IP addresses': 'Direcciones IP',
    'Job titles': 'Cargos laborales',
    'Marital statuses': 'Estado civil',
    'Names': 'Nombres',
    'Nationalities': 'Nacionalidades',
    'Partial credit card data': 'Datos parciales de tarjetas',
    'Password hints': 'Pistas de contraseña',
    'Passwords': 'Contraseñas',
    'Payment histories': 'Historial de pagos',
    'Phone numbers': 'Teléfonos',
    'Physical addresses': 'Direcciones físicas',
    'Private messages': 'Mensajes privados',
    'Purchases': 'Compras',
    'Salutations': 'Tratamientos (Sr., Sra.)',
    'Security questions and answers': 'Preguntas de seguridad',
    'Social media profiles': 'Perfiles de redes sociales',
    'Spoken languages': 'Idiomas',
    'Time zones': 'Zonas horarias',
    'Usernames': 'Nombres de usuario',
    'Website activity': 'Actividad en el sitio',
  };

  static String of(String dataClass) => _labels[dataClass] ?? dataClass;
}
