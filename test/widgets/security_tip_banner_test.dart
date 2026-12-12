import 'package:flutter_test/flutter_test.dart';
import 'package:leakradar/widgets/security_tip_banner.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SecurityTipBanner muestra contenido, semantica y permite cerrar',
      (tester) async {
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SecurityTipBanner(
            title: 'Consejo de seguridad',
            message: 'Tu contraseña nunca sale del dispositivo.',
            onDismiss: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(find.text('Consejo de seguridad'), findsOneWidget);
    expect(
      find.text('Tu contraseña nunca sale del dispositivo.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.shield_outlined), findsOneWidget);

    final semantics = tester.getSemantics(find.byType(SecurityTipBanner));
    expect(
      semantics.label,
      contains('Consejo de seguridad. Tu contraseña nunca sale del dispositivo.'),
    );

    await tester.tap(find.byTooltip('Ocultar consejo'));
    await tester.pump();

    expect(dismissed, isTrue);
  });
}
