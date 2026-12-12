import 'package:flutter_test/flutter_test.dart';
import 'package:leakradar/models/breach.dart';

void main() {
  // Copia reducida de un elemento real de /api/v3/breaches.
  final sample = <String, dynamic>{
    'Name': 'Adobe',
    'Title': 'Adobe',
    'Domain': 'adobe.com',
    'BreachDate': '2013-10-04',
    'AddedDate': '2013-12-04T00:00:00Z',
    'PwnCount': 152445165,
    'Description':
        'In October 2013, 153 million <a href="https://x.com">Adobe</a> '
            'accounts were breached &quot;encrypted&quot;.',
    'LogoPath': 'https://logos.haveibeenpwned.com/Adobe.png',
    'DataClasses': ['Email addresses', 'Password hints', 'Passwords'],
    'IsVerified': true,
  };

  group('Breach.fromJson', () {
    test('convierte los campos del JSON de la API', () {
      final breach = Breach.fromJson(sample);

      expect(breach.name, 'Adobe');
      expect(breach.domain, 'adobe.com');
      expect(breach.pwnCount, 152445165);
      expect(breach.breachDate, DateTime(2013, 10, 4));
      expect(breach.dataClasses, hasLength(3));
      expect(breach.isVerified, isTrue);
      expect(breach.exposesPasswords, isTrue);
    });

    test('usa valores por defecto cuando faltan campos', () {
      final breach = Breach.fromJson({'Name': 'SinDatos'});

      expect(breach.title, 'SinDatos');
      expect(breach.domain, isEmpty);
      expect(breach.pwnCount, 0);
      expect(breach.breachDate, isNull);
      expect(breach.dataClasses, isEmpty);
      expect(breach.exposesPasswords, isFalse);
    });
  });

  test('toJson y fromJson conservan los datos', () {
    final original = Breach.fromJson(sample);
    final copy = Breach.fromJson(original.toJson());

    expect(copy.name, original.name);
    expect(copy.pwnCount, original.pwnCount);
    expect(copy.breachDate, original.breachDate);
    expect(copy.addedDate, original.addedDate);
    expect(copy.dataClasses, original.dataClasses);
  });

  test('plainDescription quita etiquetas HTML y entidades', () {
    final breach = Breach.fromJson(sample);

    expect(breach.plainDescription, isNot(contains('<a')));
    expect(breach.plainDescription, contains('"encrypted"'));
  });
}
