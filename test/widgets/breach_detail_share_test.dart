import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:leakradar/models/breach.dart';
import 'package:leakradar/screens/breach_detail_screen.dart';
import 'package:leakradar/services/breach_share_service.dart';
import 'package:leakradar/services/watchlist_service.dart';

/// Falso para no abrir el diálogo nativo del sistema durante la prueba.
class _FakeShareService extends BreachShareService {
  final List<String> shared = [];
  bool fail = false;

  @override
  Future<void> share(Breach breach) async {
    if (fail) {
      throw Exception('fallo simulado');
    }
    shared.add(buildMessage(breach));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const breach = Breach(
    name: 'Adobe',
    title: 'Adobe',
    domain: 'adobe.com',
    breachDate: null,
    addedDate: null,
    pwnCount: 152445165,
    description: '',
    logoPath: '',
    dataClasses: ['Email addresses'],
    isVerified: true,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    WatchlistService.instance.items.value = [];
  });

  Widget buildScreen(BreachShareService service) {
    return MaterialApp(
      home: BreachDetailScreen(breach: breach, shareService: service),
    );
  }

  testWidgets('el botón compartir envía el mensaje de la brecha',
      (tester) async {
    final fake = _FakeShareService();

    await tester.pumpWidget(buildScreen(fake));
    await tester.tap(find.byTooltip('Compartir brecha'));
    await tester.pump();

    expect(fake.shared, hasLength(1));
    expect(fake.shared.first, contains('Brecha de datos: Adobe'));
    expect(fake.shared.first, contains('Cuentas afectadas: 152.445.165'));
  });

  testWidgets('muestra un aviso cuando compartir falla', (tester) async {
    final fake = _FakeShareService()..fail = true;

    await tester.pumpWidget(buildScreen(fake));
    await tester.tap(find.byTooltip('Compartir brecha'));
    await tester.pump();

    expect(find.text('No se pudo compartir la brecha.'), findsOneWidget);
  });
}
