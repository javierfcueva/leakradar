import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

// GET compartido por los servicios: convierte fallos de red y códigos de
// error en ApiException con un mensaje para el usuario.
Future<http.Response> getOrThrow(
  http.Client client,
  Uri uri, {
  Map<String, String>? headers,
  Duration timeout = const Duration(seconds: 20),
}) async {
  final http.Response response;
  try {
    response = await client.get(uri, headers: headers).timeout(timeout);
  } on SocketException {
    throw const ApiException('Sin conexión a internet.');
  } on TimeoutException {
    throw const ApiException('El servidor tardó demasiado en responder.');
  } on http.ClientException {
    throw const ApiException('No se pudo conectar con el servidor.');
  }

  if (response.statusCode == 429) {
    throw const ApiException('Demasiadas consultas. Espera unos segundos.');
  }
  if (response.statusCode != 200) {
    throw ApiException('Error del servidor (${response.statusCode}).');
  }
  return response;
}
