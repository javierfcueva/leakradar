import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:leakradar/screens/password_check_screen.dart';
import 'package:leakradar/services/password_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildScreen(MockClient client) {
    return MaterialApp(
      home: PasswordCheckScreen(service: PasswordService(client: client)),
    );
  }

  testWidgets('muestra el error de validación y no consulta la API',
      (tester) async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('', 200);
    });

    await tester.pumpWidget(buildScreen(client));
    await tester.tap(find.text('Verificar'));
    await tester.pump();

    expect(find.text('Escribe una contraseña para verificarla'), findsOneWidget);
    expect(calls, 0);
  });

  testWidgets('muestra el conteo y el prefijo enviado', (tester) async {
    // Sufijo del SHA-1 de "password" con un conteo simulado.
    final client = MockClient((_) async =>
        http.Response('1E4C9B93F3F0682250B6CF8331B7EE68FD8:42', 200));

    await tester.pumpWidget(buildScreen(client));
    await tester.enterText(find.byType(TextFormField), 'password');
    await tester.tap(find.text('Verificar'));
    await tester.pumpAndSettle();

    expect(find.text('Contraseña comprometida'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.textContaining('5BAA6', findRichText: true), findsOneWidget);
  });

  testWidgets('muestra el error de red con opción de reintentar',
      (tester) async {
    final client =
        MockClient((_) async => throw const SocketException('sin red'));

    await tester.pumpWidget(buildScreen(client));
    await tester.enterText(find.byType(TextFormField), 'password');
    await tester.tap(find.text('Verificar'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo verificar'), findsOneWidget);
    expect(find.text('Sin conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
