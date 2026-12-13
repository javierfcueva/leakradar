import 'package:material_ui/material_ui.dart';

import '../models/breach.dart';
import '../services/breach_service.dart';
import '../services/watchlist_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/breach_filters.dart';
import '../utils/data_class_labels.dart';
import '../utils/formatters.dart';
import '../widgets/breach_card.dart';
import '../widgets/data_class_filter_sheet.dart';
import '../widgets/state_views.dart';
import 'breach_detail_screen.dart';

enum BreachSort { recent, largest, name }

class BreachListScreen extends StatefulWidget {
  final BreachService? service;

  const BreachListScreen({super.key, this.service});

  @override
  State<BreachListScreen> createState() => _BreachListScreenState();
}

class _BreachListScreenState extends State<BreachListScreen> {
  late final BreachService _service = widget.service ?? BreachService();
  late Future<List<Breach>> _future;
  final _searchController = TextEditingController();
  String _query = '';
  BreachSort _sort = BreachSort.recent;
  String? _dataClass;
  // Brechas ya descargadas; el filtro las necesita para contar los tipos.
  List<Breach> _all = const [];

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Breach>> _load() async {
    final all = await _service.fetchBreaches();
    if (mounted) setState(() => _all = all);
    return all;
  }

  void _retry() {
    setState(() {
      _all = const [];
      _future = _load();
    });
  }

  Future<void> _openFilter() async {
    final result = await showDataClassFilterSheet(
      context,
      counts: BreachFilters.dataClassCounts(_all),
      selected: _dataClass,
    );
    if (result != null) setState(() => _dataClass = result.dataClass);
  }

  List<Breach> _visible(List<Breach> all) {
    final q = _query.trim().toLowerCase();
    // El filtro por tipo va primero; la búsqueda y el orden trabajan sobre eso.
    final result = BreachFilters.byDataClass(all, _dataClass)
        .where((b) =>
            q.isEmpty ||
            b.title.toLowerCase().contains(q) ||
            b.domain.toLowerCase().contains(q))
        .toList();
    switch (_sort) {
      case BreachSort.recent:
        break; // El servicio ya las ordena por fecha.
      case BreachSort.largest:
        result.sort((a, b) => b.pwnCount.compareTo(a.pwnCount));
      case BreachSort.name:
        result.sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    }
    return result;
  }

  void _openDetail(Breach breach) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BreachDetailScreen(breach: breach)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text.rich(TextSpan(children: [
          TextSpan(text: 'Leak'),
          TextSpan(text: 'Radar', style: TextStyle(color: AppColors.teal)),
        ])),
        actions: [
          Badge(
            isLabelVisible: _dataClass != null,
            backgroundColor: AppColors.teal,
            child: IconButton(
              icon: const Icon(Icons.filter_list),
              tooltip: 'Filtrar por tipo de dato',
              // Sin datos descargados no hay tipos que contar.
              onPressed: _all.isEmpty ? null : _openFilter,
            ),
          ),
          PopupMenuButton<BreachSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar',
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: BreachSort.recent, child: Text('Más recientes')),
              PopupMenuItem(
                  value: BreachSort.largest, child: Text('Más cuentas')),
              PopupMenuItem(value: BreachSort.name, child: Text('Nombre A-Z')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<Breach>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: 'Descargando brechas...');
          }
          if (snapshot.hasError) {
            return ErrorView(
                message: snapshot.error.toString(), onRetry: _retry);
          }
          final all = snapshot.data ?? [];
          return Column(
            children: [
              // El encabezado cuenta solo las brechas del tipo elegido.
              _buildHeader(BreachFilters.byDataClass(all, _dataClass)),
              Expanded(child: _buildList(_visible(all))),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(List<Breach> all) {
    final total = all.fold<int>(0, (sum, b) => sum + b.pwnCount);
    final numberStyle = AppTheme.monoStyle(
        size: 12, color: AppColors.teal, weight: FontWeight.w500);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Buscar por empresa o dominio',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: 'Limpiar búsqueda',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: AppTheme.monoStyle(size: 12),
              children: [
                TextSpan(text: Formatters.count(all.length), style: numberStyle),
                const TextSpan(text: ' brechas · '),
                TextSpan(
                    text: Formatters.compactCount(total), style: numberStyle),
                const TextSpan(text: ' de cuentas'),
              ],
            ),
          ),
          if (_dataClass case final dataClass?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InputChip(
                label: Text('Tipo: ${DataClassLabels.of(dataClass)}'),
                onDeleted: () => setState(() => _dataClass = null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList(List<Breach> visible) {
    if (visible.isEmpty) {
      return const EmptyView(
        icon: Icons.search_off,
        message: 'Ninguna brecha coincide con la búsqueda.',
      );
    }
    return ValueListenableBuilder<List<Breach>>(
      valueListenable: WatchlistService.instance.items,
      builder: (context, watched, _) {
        final names = watched.map((b) => b.name).toSet();
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final breach = visible[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BreachCard(
                breach: breach,
                isWatched: names.contains(breach.name),
                onTap: () => _openDetail(breach),
              ),
            );
          },
        );
      },
    );
  }
}
