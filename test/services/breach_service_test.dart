import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:leakradar/services/api_client.dart';
import 'package:leakradar/services/breach_service.dart';

void main() {
  test('descarga las brechas y las ordena de la más reciente a la más antigua',
      () async {
    final client = MockClient((request) async {
      expect(request.headers['User-Agent'], isNotEmpty);
      return http.Response(
        jsonEncode([
          {'Name': 'Vieja', 'AddedDate': '2015-01-01T00:00:00Z'},
          {'Name': 'Nueva', 'AddedDate': '2025-01-01T00:00:00Z'},
        ]),
        200,
      );
    });

    final breaches = await BreachService(client: client).fetchBreaches();

    expect(breaches.map((b) => b.name), ['Nueva', 'Vieja']);
  });

  test('lanza ApiException si el servidor responde con error', () {
    final client = MockClient((_) async => http.Response('caído', 503));

    expect(
      BreachService(client: client).fetchBreaches(),
      throwsA(isA<ApiException>()
          .having((e) => e.message, 'message', contains('503'))),
    );
  });

  test('lanza ApiException si la respuesta no es JSON válido', () {
    final client = MockClient((_) async => http.Response('<html>', 200));

    expect(
      BreachService(client: client).fetchBreaches(),
      throwsA(isA<ApiException>()),
    );
  });

  test('convierte la falta de red en un mensaje para el usuario', () {
    final client =
        MockClient((_) async => throw const SocketException('sin red'));

    expect(
      BreachService(client: client).fetchBreaches(),
      throwsA(isA<ApiException>()
          .having((e) => e.message, 'message', 'Sin conexión a internet.')),
    );
  });

  test('avisa cuando la API limita las consultas (429)', () {
    final client = MockClient((_) async => http.Response('', 429));

    expect(
      BreachService(client: client).fetchBreaches(),
      throwsA(isA<ApiException>()
          .having((e) => e.message, 'message', contains('Demasiadas'))),
    );
  });
}
