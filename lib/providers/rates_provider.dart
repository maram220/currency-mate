import 'package:flutter/foundation.dart';

import '../models/rates.dart';
import '../services/local_storage.dart';
import '../services/rates_api.dart';

class RatesProvider extends ChangeNotifier {
  RatesProvider(this._api, this._storage);

  final RatesApi _api;
  final LocalStorage _storage;

  Rates? _rates;
  Set<String> _favourites = {};
  bool _loading = false;
  bool _failed = false;

  /// The newest rates known, null until the first successful load.
  Rates? get rates => _rates;
  bool get loading => _loading;

  /// True when the last download failed. [rates] may still hold saved ones.
  bool get failed => _failed;

  bool isFavourite(String code) => _favourites.contains(code);

  /// Favourites first, then alphabetical.
  List<String> get codes {
    final all = _rates!.perEuro.keys.toList()..sort();
    return [
      ...all.where(isFavourite),
      ...all.where((code) => !isFavourite(code)),
    ];
  }

  /// Shows the saved rates at once, then replaces them with today's.
  Future<void> load() async {
    _loading = true;
    _failed = false;
    notifyListeners();
    if (_rates == null) {
      try {
        _favourites = await _storage.loadFavourites();
        _rates = await _storage.loadRates();
      } catch (e) {
        debugPrint('Could not read the saved rates: $e');
      }
      notifyListeners();
    }
    try {
      final latest = await _api.latest();
      _rates = latest;
      await _storage.saveRates(latest);
    } catch (e) {
      debugPrint('Could not download the rates: $e');
      _failed = true;
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> toggleFavourite(String code) {
    if (!_favourites.remove(code)) _favourites.add(code);
    notifyListeners();
    return _storage.saveFavourites(_favourites);
  }

  Future<Map<DateTime, double>> last30Days(String from, String to) {
    final now = DateTime.now();
    return _api.history(from, to, DateTime(now.year, now.month, now.day - 30));
  }
}
