import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

// Barra inferior con una línea turquesa sobre la pestaña activa.
class RadarNavBar extends StatelessWidget {
  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const RadarNavBar({
    super.key,
    required this.labels,
    required this.currentIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(child: _buildItem(i)),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final active = index == currentIndex;
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: () => onSelected(index),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 2,
                color: active ? AppColors.teal : Colors.transparent,
              ),
              const SizedBox(height: 8),
              Text(
                labels[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? AppColors.teal : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
