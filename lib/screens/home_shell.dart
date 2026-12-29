import 'package:material_ui/material_ui.dart';

import 'converter_screen.dart';
import 'history_screen.dart';
import 'rates_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: const [ConverterScreen(), RatesScreen(), HistoryScreen()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (tab) => setState(() => _tab = tab),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.currency_exchange),
          label: 'Convert',
        ),
        NavigationDestination(icon: Icon(Icons.show_chart), label: 'Rates'),
        NavigationDestination(icon: Icon(Icons.history), label: 'History'),
      ],
    ),
  );
}
