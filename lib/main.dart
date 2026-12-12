import 'package:material_ui/material_ui.dart';

import 'screens/breach_list_screen.dart';
import 'services/watchlist_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WatchlistService.instance.load();
  runApp(const LeakRadarApp());
}

class LeakRadarApp extends StatelessWidget {
  const LeakRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeakRadar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const BreachListScreen(),
    );
  }
}
