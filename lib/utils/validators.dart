// Reglas de los formularios, separadas de las pantallas para probarlas
// sin construir widgets.
class Validators {
  Validators._();

  static const minPasswordLength = 6;
  static const maxPasswordLength = 128;

  // Devuelve el mensaje de error o null si el valor es válido.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Escribe una contraseña para verificarla';
    }
    if (value.trim() != value) {
      return 'Quita los espacios al inicio o al final';
    }
    if (value.length < minPasswordLength) {
      return 'Debe tener al menos $minPasswordLength caracteres';
    }
    if (value.length > maxPasswordLength) {
      return 'No puede superar $maxPasswordLength caracteres';
    }
    return null;
  }
}
