import 'package:material_ui/material_ui.dart';

import '../models/password_check.dart';
import '../services/api_client.dart';
import '../services/password_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/section_label.dart';

class PasswordCheckScreen extends StatefulWidget {
  final PasswordService? service;

  const PasswordCheckScreen({super.key, this.service});

  @override
  State<PasswordCheckScreen> createState() => _PasswordCheckScreenState();
}

class _PasswordCheckScreenState extends State<PasswordCheckScreen> {
  late final PasswordService _service = widget.service ?? PasswordService();
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  PasswordCheck? _result;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _result = null;
      _error = null;
    });
    try {
      final result = await _service.check(_controller.text);
      if (!mounted) return;
      setState(() => _result = result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verificar contraseña')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const _PrivacyNote(),
          const SizedBox(height: 20),
          const SectionLabel('Contraseña'),
          const SizedBox(height: 8),
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _controller,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              validator: Validators.password,
              onFieldSubmitted: (_) => _check(),
              style: AppTheme.monoStyle(size: 15, color: AppColors.text),
              decoration: InputDecoration(
                helperText: 'Mínimo ${Validators.minPasswordLength} '
                    'caracteres, sin espacios al inicio o final',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                    size: 20,
                  ),
                  tooltip: _obscure ? 'Mostrar' : 'Ocultar',
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _loading ? null : _check,
            child: _loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.background),
                  )
                : const Text('Verificar'),
          ),
          const SizedBox(height: 20),
          if (_error != null) _buildError(),
          if (_result != null) _ResultCard(result: _result!),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('No se pudo verificar',
              style: TextStyle(
                  color: AppColors.danger,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(_error!,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _check,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.teal, width: 2)),
      ),
      child: const Text(
        'Tu contraseña no se envía. La app calcula su hash SHA-1 y solo '
        'manda los primeros 5 caracteres; la comparación se hace en el '
        'teléfono.',
        style: TextStyle(
            fontSize: 13, height: 1.5, color: AppColors.textSecondary),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final PasswordCheck result;

  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final pwned = result.isPwned;
    final color = pwned ? AppColors.danger : AppColors.teal;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pwned ? 'Contraseña comprometida' : 'No aparece en filtraciones',
            style: TextStyle(
                color: color, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          if (pwned) ...[
            Text(Formatters.count(result.timesPwned),
                style: AppTheme.monoStyle(size: 26, color: AppColors.text)),
            const SizedBox(height: 2),
            const Text('veces en filtraciones. No la uses.',
                style: TextStyle(color: AppColors.textSecondary)),
          ] else
            const Text(
              'Eso no garantiza que sea segura: usa contraseñas largas y '
              'distintas en cada servicio.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              style: AppTheme.monoStyle(size: 11.5, color: AppColors.textMuted),
              children: [
                const TextSpan(text: 'Enviado: '),
                TextSpan(
                  text: result.hash.prefix,
                  style: AppTheme.monoStyle(
                      size: 11.5,
                      color: AppColors.teal,
                      weight: FontWeight.w500),
                ),
                TextSpan(
                    text: ' · queda en el teléfono: '
                        '${result.hash.suffix.substring(0, 7)}…'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
