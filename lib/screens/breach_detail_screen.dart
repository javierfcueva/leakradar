import 'package:material_ui/material_ui.dart';

import '../models/breach.dart';
import '../services/breach_share_service.dart';
import '../services/watchlist_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/data_class_labels.dart';
import '../utils/formatters.dart';
import '../widgets/breach_logo.dart';
import '../widgets/section_label.dart';

class BreachDetailScreen extends StatelessWidget {
  final Breach breach;

  /// Servicio que abre el diálogo nativo para compartir la brecha.
  final BreachShareService shareService;

  const BreachDetailScreen({
    super.key,
    required this.breach,
    this.shareService = const BreachShareService(),
  });

  Future<void> _share(BuildContext context) async {
    try {
      await shareService.share(breach);
    } catch (_) {
      // Si el sistema no puede abrir el diálogo, se avisa sin romper la pantalla.
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('No se pudo compartir la brecha.'),
        ));
    }
  }

  Future<void> _toggleWatch(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final added = await WatchlistService.instance.toggle(breach);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(added
            ? '${breach.title} agregada a vigilancia'
            : '${breach.title} quitada de vigilancia'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Compartir brecha',
            onPressed: () => _share(context),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ValueListenableBuilder<List<Breach>>(
            valueListenable: WatchlistService.instance.items,
            builder: (context, _, _) {
              final watched = WatchlistService.instance.contains(breach.name);
              return OutlinedButton(
                onPressed: () => _toggleWatch(context),
                child: Text(watched ? 'Dejar de vigilar' : 'Vigilar esta brecha'),
              );
            },
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          Row(
            children: [
              _StatTile(
                label: 'Cuentas',
                value: Formatters.count(breach.pwnCount),
                highlight: true,
              ),
              const SizedBox(width: 8),
              _StatTile(
                  label: 'Brecha', value: Formatters.date(breach.breachDate)),
              const SizedBox(width: 8),
              _StatTile(
                  label: 'En HIBP', value: Formatters.date(breach.addedDate)),
            ],
          ),
          const SizedBox(height: 24),
          const SectionLabel('Datos expuestos'),
          const SizedBox(height: 10),
          _buildDataClasses(),
          const SizedBox(height: 24),
          const SectionLabel('Qué pasó · texto original en inglés'),
          const SizedBox(height: 10),
          Text(
            breach.plainDescription.isEmpty
                ? 'Sin descripción.'
                : breach.plainDescription,
            style: const TextStyle(
                fontSize: 14, height: 1.55, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Text(
            'Fuente: haveibeenpwned.com (CC BY 4.0)',
            style: AppTheme.monoStyle(size: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final verifiedColor =
        breach.isVerified ? AppColors.teal : AppColors.textMuted;
    return Row(
      children: [
        BreachLogo(url: breach.logoPath, size: 60),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(breach.title,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w600)),
              if (breach.domain.isNotEmpty)
                Text(breach.domain,
                    style: AppTheme.monoStyle(
                        size: 12, color: AppColors.textMuted)),
              const SizedBox(height: 4),
              Text(
                breach.isVerified ? '✓ verificada' : 'sin verificar',
                style: AppTheme.monoStyle(size: 12, color: verifiedColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDataClasses() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: breach.dataClasses.map((c) {
        final isPassword = c.toLowerCase().contains('password');
        return Chip(
          label: Text(DataClassLabels.of(c)),
          labelStyle: TextStyle(
            fontSize: 13,
            color: isPassword ? AppColors.danger : AppColors.textSecondary,
          ),
          side: BorderSide(
              color: isPassword ? const Color(0xFF5A3431) : AppColors.border),
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: highlight ? AppColors.blue : AppColors.surface,
          border: Border.all(
              color: highlight ? AppColors.blue : AppColors.border),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionLabel(label,
                color: highlight
                    ? const Color(0xFFCFE3F3)
                    : AppColors.textMuted),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: AppTheme.monoStyle(
                      size: 14,
                      color: AppColors.text,
                      weight: FontWeight.w500)),
            ),
          ],
        ),
      ),
    );
  }
}
