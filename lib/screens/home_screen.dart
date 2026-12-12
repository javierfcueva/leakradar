import 'package:material_ui/material_ui.dart';

import '../widgets/radar_nav_bar.dart';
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

  static const _tabs = [
    BreachListScreen(),
    WatchlistScreen(),
    PasswordCheckScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: RadarNavBar(
        labels: const ['Brechas', 'Vigilancia', 'Contraseña'],
        currentIndex: _index,
        onSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}
