import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/formats.dart';
import '../models/rates.dart';
import '../providers/rates_provider.dart';
import 'message_view.dart';

/// Shows the loading and error states, or [builder] once there are rates.
class RatesBody extends StatelessWidget {
  const RatesBody({super.key, required this.builder});

  final Widget Function(BuildContext, RatesProvider, Rates) builder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RatesProvider>();
    final rates = provider.rates;
    if (rates == null) {
      return provider.failed
          ? MessageView(
              icon: Icons.cloud_off,
              text: 'The rates could not be loaded.\nCheck your connection and try again.',
              onRetry: provider.load,
            )
          : const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        if (provider.failed)
          ListTile(
            tileColor: Theme.of(context).colorScheme.errorContainer,
            textColor: Theme.of(context).colorScheme.onErrorContainer,
            iconColor: Theme.of(context).colorScheme.onErrorContainer,
            leading: const Icon(Icons.cloud_off),
            title: Text(
              'No connection. Using ${formatDate(rates.date)} rates.',
            ),
            trailing: TextButton(
              onPressed: provider.load,
              child: const Text('Retry'),
            ),
          ),
        Expanded(child: builder(context, provider, rates)),
      ],
    );
  }
}
