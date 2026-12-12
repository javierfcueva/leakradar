import 'package:share_plus/share_plus.dart';

import '../models/breach.dart';
import '../utils/data_class_labels.dart';
import '../utils/formatters.dart';

/// Servicio que comparte una brecha como texto mediante el diálogo
/// nativo del sistema (share sheet).
///
/// El mensaje se construye con [buildMessage] para poder probarlo sin
/// abrir el diálogo, y [share] delega en `share_plus`.
class BreachShareService {
  const BreachShareService();

  /// Arma el mensaje legible en español que se comparte.
  String buildMessage(Breach breach) {
    final buffer = StringBuffer()
      ..writeln('Brecha de datos: ${breach.title}')
      ..writeln('Dominio: ${breach.domain.isEmpty ? 'Sin dominio' : breach.domain}')
      ..writeln('Fecha: ${Formatters.date(breach.breachDate)}')
      ..writeln('Cuentas afectadas: ${Formatters.count(breach.pwnCount)}');
    if (breach.dataClasses.isNotEmpty) {
      final labels = breach.dataClasses.map(DataClassLabels.of).join(', ');
      buffer.writeln('Datos expuestos: $labels');
    }
    buffer.writeln('Fuente: haveibeenpwned.com');
    return buffer.toString().trim();
  }

  /// Abre el diálogo nativo con el mensaje de la brecha.
  Future<void> share(Breach breach) async {
    await SharePlus.instance.share(
      ShareParams(
        text: buildMessage(breach),
        subject: 'Brecha de datos: ${breach.title}',
      ),
    );
  }
}
