import 'package:flutter/foundation.dart';

import '../models/conversion.dart';
import '../services/local_storage.dart';

class HistoryProvider extends ChangeNotifier {
  HistoryProvider(this._storage);

  static const maxItems = 20;

  final LocalStorage _storage;
  List<Conversion> _items = [];
  bool _loading = true;

  /// Newest first.
  List<Conversion> get items => List.unmodifiable(_items);
  bool get loading => _loading;

  Future<void> load() async {
    try {
      _items = await _storage.loadHistory();
    } catch (e) {
      debugPrint('Could not read the history: $e');
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Conversion conversion) =>
      replaceAll([conversion, ..._items].take(maxItems).toList());

  Future<void> replaceAll(List<Conversion> items) {
    _items = items;
    notifyListeners();
    return _storage.saveHistory(items);
  }
}
