import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rates.dart';

/// European Central Bank rates from https://frankfurter.dev, without a key.
class RatesApi {
  RatesApi(this._client);

  final http.Client _client;

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.https('api.frankfurter.dev', '/v1/$path', query);
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}', uri);
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<Rates> latest() async {
    final [rates, names] = await Future.wait([
      _get('latest', {'base': 'EUR'}),
      _get('currencies'),
    ]);
    return Rates.fromJson({...rates, 'names': names});
  }

  /// The value of 1 [from] in [to] for each working day since [start].
  Future<Map<DateTime, double>> history(
    String from,
    String to,
    DateTime start,
  ) async {
    final day = start.toIso8601String().substring(0, 10);
    final json = await _get('$day..', {'base': from, 'symbols': to});
    return {
      for (final MapEntry(:key, :value) in (json['rates'] as Map).entries)
        DateTime.parse(key as String): ((value as Map)[to] as num).toDouble(),
    };
  }
}
