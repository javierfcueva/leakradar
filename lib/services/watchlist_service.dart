import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/breach.dart';

// Brechas marcadas por el usuario. Se guarda el JSON completo de cada una
// para mostrarlas sin conexión. Las pantallas escuchan [items].
class WatchlistService {
  static const _key = 'watchlist_breaches';

  WatchlistService._();

  static final WatchlistService instance = WatchlistService._();

  final ValueNotifier<List<Breach>> items = ValueNotifier<List<Breach>>([]);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final loaded = <Breach>[];
    for (final item in raw) {
      try {
        loaded.add(Breach.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Se descarta un registro dañado.
      }
    }
    items.value = loaded;
  }

  bool contains(String name) => items.value.any((b) => b.name == name);

  // Devuelve true si la brecha quedó agregada.
  Future<bool> toggle(Breach breach) async {
    final current = List<Breach>.of(items.value);
    final added = !contains(breach.name);
    if (added) {
      current.insert(0, breach);
    } else {
      current.removeWhere((b) => b.name == breach.name);
    }
    items.value = current;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      current.map((b) => jsonEncode(b.toJson())).toList(),
    );
    return added;
  }
}
