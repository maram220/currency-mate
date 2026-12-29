import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/conversion.dart';
import '../models/rates.dart';

class LocalStorage {
  Future<Rates?> loadRates() async {
    final text = (await SharedPreferences.getInstance()).getString('rates');
    return text == null
        ? null
        : Rates.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  Future<void> saveRates(Rates rates) async =>
      (await SharedPreferences.getInstance()).setString(
        'rates',
        jsonEncode(rates),
      );

  Future<Set<String>> loadFavourites() async =>
      (await SharedPreferences.getInstance())
          .getStringList('favourites')
          ?.toSet() ??
      {};

  Future<void> saveFavourites(Set<String> codes) async =>
      (await SharedPreferences.getInstance()).setStringList(
        'favourites',
        codes.toList(),
      );

  Future<List<Conversion>> loadHistory() async {
    final text = (await SharedPreferences.getInstance()).getString('history');
    return [
      if (text != null)
        for (final json in jsonDecode(text) as List)
          Conversion.fromJson(json as Map<String, dynamic>),
    ];
  }

  Future<void> saveHistory(List<Conversion> history) async =>
      (await SharedPreferences.getInstance()).setString(
        'history',
        jsonEncode(history),
      );
}
