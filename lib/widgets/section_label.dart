import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class SectionLabel extends StatelessWidget {
  final String text;
  final Color color;

  const SectionLabel(this.text, {super.key, this.color = AppColors.textMuted});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTheme.monoStyle(size: 10.5, color: color)
          .copyWith(letterSpacing: 1.4),
    );
  }
}
