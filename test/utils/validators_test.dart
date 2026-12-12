import 'package:flutter_test/flutter_test.dart';
import 'package:leakradar/utils/validators.dart';

void main() {
  group('Validators.password', () {
    test('rechaza una contraseña vacía o nula', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });

    test('rechaza espacios al inicio o al final', () {
      expect(Validators.password(' secreto123'), contains('espacios'));
      expect(Validators.password('secreto123 '), contains('espacios'));
    });

    test('rechaza contraseñas muy cortas o muy largas', () {
      expect(Validators.password('abc'), contains('al menos'));
      expect(Validators.password('a' * 129), contains('superar'));
    });

    test('acepta una contraseña válida', () {
      expect(Validators.password('secreto123'), isNull);
    });
  });
}
