import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:leakradar/models/password_check.dart';
import 'package:leakradar/services/password_service.dart';

void main() {
  // SHA-1 de "password": 5BAA61E4C9B93F3F0682250B6CF8331B7EE68FD8
  const prefix = '5BAA6';
  const suffix = '1E4C9B93F3F0682250B6CF8331B7EE68FD8';

  test('PasswordHash separa el SHA-1 en prefijo de 5 y sufijo de 35', () {
    final hash = PasswordHash.fromPassword('password');

    expect(hash.prefix, prefix);
    expect(hash.suffix, suffix);
    expect(hash.suffix, hasLength(35));
  });

  test('countInRange encuentra el conteo del sufijo', () {
    const body = '0018A45C4D1DEF81644B54AB7F969B88D65:1\r\n'
        '$suffix:52256179\r\n'
        '011053FD0102E94D6AE2F8B83D76FAF94F6:0';

    expect(PasswordService.countInRange(body, suffix), 52256179);
    expect(PasswordService.countInRange(body, 'NOEXISTE'), 0);
  });

  test('solo envía el prefijo del hash, nunca la contraseña', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response('$suffix:3', 200);
    });

    final result = await PasswordService(client: client).check('password');

    expect(result.timesPwned, 3);
    expect(result.isPwned, isTrue);
    // Se revisan ruta y consulta: el dominio contiene la palabra "password".
    expect(sent.url.path, '/range/$prefix');
    expect(sent.url.query, isEmpty);
    expect(sent.headers['Add-Padding'], 'true');
  });

  test('una contraseña que no aparece devuelve cero', () async {
    final client = MockClient(
        (_) async => http.Response('0018A45C4D1DEF81644B54AB7F969B88D65:1', 200));

    final result = await PasswordService(client: client).check('password');

    expect(result.timesPwned, 0);
    expect(result.isPwned, isFalse);
  });
}
