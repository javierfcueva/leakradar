import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BreachLogo extends StatelessWidget {
  final String url;
  final double size;

  const BreachLogo({super.key, required this.url, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final fallback =
        Icon(Icons.shield_outlined, size: size * 0.55, color: AppColors.border);

    // Fondo blanco porque los logos están pensados para fondos claros.
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      // Flutter no lee SVG sin un paquete extra; se muestra el ícono.
      child: url.isEmpty || url.endsWith('.svg')
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
