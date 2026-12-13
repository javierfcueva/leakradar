import 'package:material_ui/material_ui.dart';

import '../widgets/radar_nav_bar.dart';
import '../widgets/security_tip_banner.dart';
import 'breach_list_screen.dart';
import 'password_check_screen.dart';
import 'watchlist_screen.dart';

// IndexedStack mantiene el estado de cada pestaña (lista descargada,
// búsqueda y formulario) al cambiar entre ellas.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  bool _showTip = true;

  static const _tabs = [
    BreachListScreen(),
    WatchlistScreen(),
    PasswordCheckScreen(),
  ];

  static const _tips = [
    'Explora filtraciones públicas recientes y revisa qué datos fueron comprometidos.',
    'Guarda correos o dominios en tu lista de vigilancia local para monitorear riesgos.',
    'La verificación usa k-anonimato (SHA-1 parcial): tu contraseña nunca sale del dispositivo.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (_showTip)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SecurityTipBanner(
                  title: 'Consejo de seguridad',
                  message: _tips[_index],
                  onDismiss: () => setState(() => _showTip = false),
                ),
              ),
            Expanded(
              child: IndexedStack(index: _index, children: _tabs),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Semantics(
        container: true,
        label: 'Barra de navegación principal entre Brechas, Vigilancia y Contraseña',
        child: RadarNavBar(
          labels: const ['Brechas', 'Vigilancia', 'Contraseña'],
          currentIndex: _index,
          onSelected: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}
