import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/formats.dart';
import '../providers/history_provider.dart';
import '../widgets/message_view.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _clear(BuildContext context) {
    final provider = context.read<HistoryProvider>();
    final items = provider.items;
    provider.replaceAll([]);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('History cleared'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.replaceAll(items),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HistoryProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (provider.items.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              onPressed: () => _clear(context),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.items.isEmpty
          ? const MessageView(
              icon: Icons.history,
              text: 'No saved conversions yet.\nSave one from the Convert tab.',
            )
          : ListView(
              children: [
                for (final item in provider.items)
                  ListTile(
                    title: Text(
                      '${formatMoney(item.amount)} ${item.from} = '
                      '${formatMoney(item.result)} ${item.to}',
                    ),
                    subtitle: Text(formatDate(item.savedAt)),
                  ),
              ],
            ),
    );
  }
}
