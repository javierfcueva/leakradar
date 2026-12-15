import 'package:flutter_test/flutter_test.dart';

import 'package:leakradar/models/breach.dart';
import 'package:leakradar/services/breach_share_service.dart';

void main() {
  const service = BreachShareService();

  const breach = Breach(
    name: 'Adobe',
    title: 'Adobe',
    domain: 'adobe.com',
    breachDate: null,
    addedDate: null,
    pwnCount: 152445165,
    description: '',
    logoPath: '',
    dataClasses: ['Email addresses', 'Passwords'],
    isVerified: true,
  );

  group('BreachShareService.buildMessage', () {
    test('incluye título, dominio, fecha, cuentas y fuente', () {
      final message = service.buildMessage(breach);

      expect(message, contains('Brecha de datos: Adobe'));
      expect(message, contains('Dominio: adobe.com'));
      expect(message, contains('Fecha: Sin fecha'));
      expect(message, contains('Cuentas afectadas: 152.445.165'));
      expect(message, contains('Fuente: haveibeenpwned.com'));
    });

    test('traduce las clases de datos al español', () {
      final message = service.buildMessage(breach);

      expect(
        message,
        contains('Datos expuestos: Correos electrónicos, Contraseñas'),
      );
    });

    test('omite datos expuestos cuando no hay clases y usa dominio fallback',
        () {
      const sinDatos = Breach(
        name: 'X',
        title: 'X',
        domain: '',
        breachDate: null,
        addedDate: null,
        pwnCount: 10,
        description: '',
        logoPath: '',
        dataClasses: [],
        isVerified: false,
      );

      final message = service.buildMessage(sinDatos);

      expect(message, isNot(contains('Datos expuestos')));
      expect(message, contains('Dominio: Sin dominio'));
    });
  });
}
