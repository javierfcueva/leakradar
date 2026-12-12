import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/password_check.dart';
import 'api_client.dart';

// Pwned Passwords (range): se envía el prefijo del hash y la API responde
// con todos los sufijos que empiezan igual. La comparación se hace aquí.
class PasswordService {
  static const _baseUrl = 'https://api.pwnedpasswords.com/range/';
  static const _headers = {
    'User-Agent': 'LeakRadar-Flutter-App',
    // Rellena la respuesta para que su tamaño no revele el prefijo.
    'Add-Padding': 'true',
  };

  final http.Client _client;

  PasswordService({http.Client? client}) : _client = client ?? http.Client();

  Future<PasswordCheck> check(String password) async {
    final hash = PasswordHash.fromPassword(password);
    final response = await getOrThrow(
      _client,
      Uri.parse('$_baseUrl${hash.prefix}'),
      headers: _headers,
      timeout: const Duration(seconds: 15),
    );
    return PasswordCheck(
      hash: hash,
      timesPwned: countInRange(response.body, hash.suffix),
    );
  }

  // Cada línea tiene el formato SUFIJO:CONTEO; el relleno trae conteo 0.
  static int countInRange(String body, String suffix) {
    for (final line in const LineSplitter().convert(body)) {
      final parts = line.trim().split(':');
      if (parts.length == 2 && parts[0].toUpperCase() == suffix) {
        return int.tryParse(parts[1]) ?? 0;
      }
    }
    return 0;
  }
}
