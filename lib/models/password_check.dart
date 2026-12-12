import 'dart:convert';

import 'package:crypto/crypto.dart';

// SHA-1 de una contraseña separado según el modelo de k-anonimato:
// solo el prefijo de 5 caracteres se envía a la API.
class PasswordHash {
  final String prefix;
  final String suffix;

  const PasswordHash(this.prefix, this.suffix);

  factory PasswordHash.fromPassword(String password) {
    final hex = sha1.convert(utf8.encode(password)).toString().toUpperCase();
    return PasswordHash(hex.substring(0, 5), hex.substring(5));
  }
}

class PasswordCheck {
  final PasswordHash hash;
  final int timesPwned;

  const PasswordCheck({required this.hash, required this.timesPwned});

  bool get isPwned => timesPwned > 0;
}
