import 'package:material_ui/material_ui.dart';

import '../models/breach.dart';
import '../services/watchlist_service.dart';
import '../widgets/breach_card.dart';
import '../widgets/state_views.dart';
import 'breach_detail_screen.dart';

// Las brechas vigiladas se leen del almacenamiento local, así que esta
// pantalla funciona sin conexión.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vigilancia')),
      body: ValueListenableBuilder<List<Breach>>(
        valueListenable: WatchlistService.instance.items,
        builder: (context, watched, _) {
          if (watched.isEmpty) {
            return const EmptyView(
              icon: Icons.visibility_outlined,
              message: 'No vigilas ninguna brecha.\n'
                  'Abre una y toca "Vigilar esta brecha".',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            itemCount: watched.length,
            itemBuilder: (context, index) {
              final breach = watched[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BreachCard(
                  breach: breach,
                  isWatched: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BreachDetailScreen(breach: breach),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
