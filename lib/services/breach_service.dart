import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/breach.dart';
import 'api_client.dart';

class BreachService {
  static final _uri = Uri.parse('https://haveibeenpwned.com/api/v3/breaches');
  // La API exige User-Agent.
  static const _headers = {'User-Agent': 'LeakRadar-Flutter-App'};

  final http.Client _client;

  BreachService({http.Client? client}) : _client = client ?? http.Client();

  // Devuelve las brechas de la más reciente a la más antigua.
  Future<List<Breach>> fetchBreaches() async {
    final response = await getOrThrow(_client, _uri, headers: _headers);

    final List<Breach> breaches;
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      breaches = data
          .whereType<Map<String, dynamic>>()
          .map(Breach.fromJson)
          .toList();
    } on FormatException {
      throw const ApiException('Respuesta del servidor no válida.');
    } on TypeError {
      throw const ApiException('Respuesta del servidor no válida.');
    }

    final epoch = DateTime(1970);
    breaches.sort(
        (a, b) => (b.addedDate ?? epoch).compareTo(a.addedDate ?? epoch));
    return breaches;
  }
}
