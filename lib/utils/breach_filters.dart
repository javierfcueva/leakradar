import '../models/breach.dart';
import 'data_class_labels.dart';

// Filtros de la lista de brechas.
class BreachFilters {
  BreachFilters._();

  // Cuántas brechas tienen cada tipo de dato: de más a menos y, a igual
  // cantidad, por la etiqueta en español.
  static List<MapEntry<String, int>> dataClassCounts(List<Breach> breaches) {
    final counts = <String, int>{};
    for (final breach in breaches) {
      // Con toSet cuento una sola vez un tipo repetido dentro de la misma brecha.
      for (final dataClass in breach.dataClasses.toSet()) {
        counts[dataClass] = (counts[dataClass] ?? 0) + 1;
      }
    }
    return counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return DataClassLabels.of(a.key).compareTo(DataClassLabels.of(b.key));
      });
  }

  // Con null no filtra; si no, deja las brechas que exponen ese tipo, en el
  // mismo orden.
  static List<Breach> byDataClass(List<Breach> breaches, String? dataClass) {
    if (dataClass == null) return breaches;
    return breaches.where((b) => b.dataClasses.contains(dataClass)).toList();
  }
}
