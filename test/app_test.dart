import 'dart:convert';

import 'package:currency_mate/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final online = MockClient((request) async {
  final path = request.url.path;
  final Object body;
  if (path.endsWith('/latest')) {
    body = {
      'date': '2026-12-28',
      'rates': {'USD': 1.25, 'GBP': 0.8},
    };
  } else if (path.endsWith('/currencies')) {
    body = {'EUR': 'Euro', 'USD': 'US Dollar', 'GBP': 'British Pound'};
  } else {
    final code = request.url.queryParameters['symbols']!;
    body = {
      'rates': {
        '2026-12-24': {code: 1.0},
        '2026-12-28': {code: 1.25},
      },
    };
  }
  return http.Response(jsonEncode(body), 200);
});
final offline = MockClient((_) async => throw http.ClientException('offline'));

Future<void> openApp(WidgetTester tester, http.Client client) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CurrencyMateApp(key: UniqueKey(), client: client));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('converts while typing, swaps and refuses bad amounts', (
    tester,
  ) async {
    await openApp(tester, online);
    expect(find.text('125.00 USD'), findsOneWidget);
    expect(find.text('Rates of 28 Dec 2026'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '200');
    await tester.pumpAndSettle();
    expect(find.text('250.00 USD'), findsOneWidget);

    await tap(tester, find.byTooltip('Swap currencies'));
    expect(find.text('160.00 EUR'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '0');
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount above 0'), findsOneWidget);
    await tap(tester, find.text('Save to history'));
    await tap(tester, find.text('History'));
    expect(find.textContaining('No saved conversions'), findsOneWidget);
  });

  testWidgets('history keeps the last 20 after a restart', (tester) async {
    await openApp(tester, online);
    for (var i = 1; i <= 21; i++) {
      await tester.enterText(find.byType(TextFormField), '$i');
      await tester.pump();
      await tester.tap(find.text('Save to history'));
      await tester.pump();
    }
    final saved = (await SharedPreferences.getInstance()).getString('history');
    final amounts = [
      for (final item in jsonDecode(saved!) as List) (item as Map)['amount'],
    ];
    expect(amounts, [for (var i = 21; i >= 2; i--) i]);

    await openApp(tester, online);
    await tap(tester, find.text('History'));
    expect(find.text('21.00 EUR = 26.25 USD'), findsOneWidget);
    await tap(tester, find.byTooltip('Clear history'));
    expect(find.textContaining('No saved conversions'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('21.00 EUR = 26.25 USD'), findsOneWidget);
  });

  testWidgets('favourites move to the top and the chart opens', (tester) async {
    await openApp(tester, online);
    await tap(tester, find.text('Rates'));
    double top(String code) => tester.getTopLeft(find.byKey(ValueKey(code))).dy;
    expect(top('GBP'), lessThan(top('USD')));
    await tap(tester, find.byTooltip('Add USD to favourites'));
    expect(top('USD'), lessThan(top('GBP')));

    await tap(tester, find.byKey(const ValueKey('USD')));
    expect(find.text('+25.00 % in 30 days'), findsOneWidget);
  });

  testWidgets('offline: error first, saved rates afterwards', (tester) async {
    await openApp(tester, offline);
    expect(find.text('Retry'), findsWidgets);
    expect(find.text('Save to history'), findsNothing);

    await openApp(tester, online);
    await openApp(tester, offline);
    expect(find.text('125.00 USD'), findsOneWidget);
    expect(find.textContaining('No connection'), findsOneWidget);
  });
}
