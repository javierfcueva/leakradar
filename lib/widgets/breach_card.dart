import 'package:material_ui/material_ui.dart';

import '../models/breach.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'breach_logo.dart';

class BreachCard extends StatelessWidget {
  final Breach breach;
  final bool isWatched;
  final VoidCallback onTap;

  const BreachCard({
    super.key,
    required this.breach,
    required this.onTap,
    this.isWatched = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BreachLogo(url: breach.logoPath),
              const SizedBox(width: 12),
              Expanded(child: _buildInfo()),
              const SizedBox(width: 8),
              _buildCount(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          breach.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          breach.domain.isEmpty ? 'sin dominio' : breach.domain,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.monoStyle(size: 11.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(Formatters.date(breach.breachDate),
                style: AppTheme.monoStyle(size: 11.5)),
            if (breach.exposesPasswords) ...[
              const SizedBox(width: 10),
              Text('contraseñas',
                  style:
                      AppTheme.monoStyle(size: 11.5, color: AppColors.danger)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCount() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          Formatters.compactCount(breach.pwnCount),
          style: AppTheme.monoStyle(
              size: 15, color: AppColors.teal, weight: FontWeight.w500),
        ),
        const Text('cuentas',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        if (isWatched) ...[
          const SizedBox(height: 4),
          Text('● vigilando',
              style: AppTheme.monoStyle(size: 11, color: AppColors.gold)),
        ],
      ],
    );
  }
}
