import 'package:flutter_test/flutter_test.dart';
import 'package:leakradar/models/breach.dart';
import 'package:leakradar/utils/breach_filters.dart';

Breach _breach(String name, List<String> dataClasses) {
  return Breach(
    name: name,
    title: name,
    domain: '${name.toLowerCase()}.com',
    breachDate: null,
    addedDate: null,
    pwnCount: 1000,
    description: '',
    logoPath: '',
    dataClasses: dataClasses,
    isVerified: true,
  );
}

void main() {
  final alfa = _breach('Alfa', ['Passwords', 'Email addresses', 'Names']);
  final beta = _breach('Beta', ['Email addresses', 'Phone numbers']);
  final gamma = _breach('Gamma', ['Passwords', 'Email addresses']);
  final delta = _breach('Delta', ['Names']);
  final all = [alfa, beta, gamma, delta];

  group('BreachFilters.dataClassCounts', () {
    test('ordena de mayor a menor cantidad', () {
      final counts = BreachFilters.dataClassCounts(all);

      expect(counts.first.key, 'Email addresses');
      expect(counts.first.value, 3);
      expect(counts.map((e) => e.value), [3, 2, 2, 1]);
    });

    test('desempata por la etiqueta en español', () {
      final counts = BreachFilters.dataClassCounts(all);

      // "Contraseñas" va antes que "Nombres"; ambos suman 2 brechas.
      expect(counts.map((e) => e.key),
          ['Email addresses', 'Passwords', 'Names', 'Phone numbers']);
    });

    test('cuenta una sola vez un tipo repetido en la misma brecha', () {
      final counts = BreachFilters.dataClassCounts([
        _breach('Repetida', ['Names', 'Names']),
      ]);

      expect(counts.single.value, 1);
    });

    test('devuelve una lista vacía si no hay brechas', () {
      expect(BreachFilters.dataClassCounts([]), isEmpty);
    });
  });

  group('BreachFilters.byDataClass', () {
    test('con null devuelve todas las brechas', () {
      expect(BreachFilters.byDataClass(all, null), same(all));
    });

    test('con un tipo deja solo las que lo tienen, en el mismo orden', () {
      final result = BreachFilters.byDataClass(all, 'Passwords');

      expect(result, [alfa, gamma]);
    });

    test('con un tipo que nadie tiene devuelve una lista vacía', () {
      expect(BreachFilters.byDataClass(all, 'Credit cards'), isEmpty);
    });
  });
}
