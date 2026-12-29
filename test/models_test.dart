import 'package:currency_mate/models/formats.dart';
import 'package:currency_mate/models/rates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rates = Rates.fromJson({
    'date': '2026-12-28',
    'rates': {'USD': 1.25, 'JPY': 160},
    'names': {'EUR': 'Euro'},
  });

  test('converts through the euro', () {
    expect(rates.convert(100, 'EUR', 'USD'), 125);
    expect(rates.convert(125, 'USD', 'EUR'), 100);
    expect(rates.convert(1.25, 'USD', 'JPY'), 160);
    expect(rates.convert(7, 'USD', 'USD'), 7);
  });

  test('rates survive a JSON round trip', () {
    expect(Rates.fromJson(rates.toJson()).toJson(), rates.toJson());
  });

  test('accepts only positive amounts', () {
    expect(parseAmount('12.5'), 12.5);
    expect(parseAmount('12,5'), 12.5);
    for (final bad in ['', '0', '-3', '.', '1.2.3', 'abc', 'Infinity', 'NaN']) {
      expect(parseAmount(bad), isNull, reason: bad);
    }
  });

  test('small values keep their digits', () {
    expect(formatMoney(1234.5), '1,234.50');
    expect(formatMoney(0.5), '0.5000');
    expect(formatMoney(0.00005080), '0.00005080');
    expect(formatRate(1.0677), '1.0677');
  });
}
