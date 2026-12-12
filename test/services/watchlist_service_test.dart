import 'package:flutter_test/flutter_test.dart';
import 'package:leakradar/models/breach.dart';
import 'package:leakradar/services/watchlist_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final breach = Breach.fromJson({
    'Name': 'Adobe',
    'Title': 'Adobe',
    'PwnCount': 152445165,
    'BreachDate': '2013-10-04',
  });
  final service = WatchlistService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await service.load();
  });

  test('toggle agrega y quita una brecha', () async {
    expect(await service.toggle(breach), isTrue);
    expect(service.contains('Adobe'), isTrue);

    expect(await service.toggle(breach), isFalse);
    expect(service.contains('Adobe'), isFalse);
  });

  test('la lista se recupera al volver a cargar', () async {
    await service.toggle(breach);
    service.items.value = [];

    await service.load();

    expect(service.items.value, hasLength(1));
    expect(service.items.value.first.pwnCount, 152445165);
  });

  test('descarta registros dañados sin fallar', () async {
    SharedPreferences.setMockInitialValues({
      'watchlist_breaches': ['{no es json', '{"Name":"Valida"}'],
    });

    await service.load();

    expect(service.items.value.map((b) => b.name), ['Valida']);
  });
}
