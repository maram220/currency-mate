import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/history_provider.dart';
import 'providers/rates_provider.dart';
import 'screens/home_shell.dart';
import 'services/local_storage.dart';
import 'services/rates_api.dart';

void main() => runApp(CurrencyMateApp(client: http.Client()));

class CurrencyMateApp extends StatelessWidget {
  const CurrencyMateApp({super.key, required this.client});

  final http.Client client;

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => RatesProvider(RatesApi(client), LocalStorage())..load(),
      ),
      ChangeNotifierProvider(
        create: (_) => HistoryProvider(LocalStorage())..load(),
      ),
    ],
    child: MaterialApp(
      title: 'CurrencyMate',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const HomeShell(),
    ),
  );
}
