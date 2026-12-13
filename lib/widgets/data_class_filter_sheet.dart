import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/data_class_labels.dart';
import '../utils/formatters.dart';

// Hoja para elegir un tipo de dato. Devuelve (dataClass: tipo), o
// (dataClass: null) si elige "Todos"; null si se cierra sin elegir.
Future<({String? dataClass})?> showDataClassFilterSheet(
  BuildContext context, {
  required List<MapEntry<String, int>> counts,
  String? selected,
}) {
  return showModalBottomSheet<({String? dataClass})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        // Título y "Todos" van dentro de la lista para que todo se desplace
        // junto con la hoja.
        child: ListView.builder(
          controller: scrollController,
          itemCount: counts.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) return const _SheetTitle();
            if (index == 1) {
              return _OptionTile(
                label: 'Todos los tipos de datos',
                isSelected: selected == null,
                onTap: () => Navigator.pop(context, (dataClass: null)),
              );
            }
            final entry = counts[index - 2];
            return _OptionTile(
              label: DataClassLabels.of(entry.key),
              count: entry.value,
              isSelected: entry.key == selected,
              onTap: () => Navigator.pop(context, (dataClass: entry.key)),
            );
          },
        ),
      ),
    ),
  );
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        'Filtrar por tipo de dato',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final int? count;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.teal : AppColors.text,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count != null)
            Text(
              Formatters.count(count!),
              style: AppTheme.monoStyle(size: 12, color: AppColors.textMuted),
            ),
          if (isSelected) ...[
            const SizedBox(width: 12),
            const Icon(Icons.check, size: 20, color: AppColors.teal),
          ],
        ],
      ),
      onTap: onTap,
    );
  }
}
