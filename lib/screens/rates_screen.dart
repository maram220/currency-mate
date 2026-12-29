import 'package:material_ui/material_ui.dart';

import '../models/formats.dart';
import '../widgets/currency_picker.dart';
import '../widgets/rates_body.dart';
import 'rate_detail_screen.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  String _base = 'EUR';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rates')),
    body: RatesBody(
      builder: (context, provider, rates) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: CurrencyPicker(
              label: 'Value of 1',
              value: _base,
              onChanged: (code) => setState(() => _base = code),
            ),
          ),
          Text('Rates of ${formatDate(rates.date)}'),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  for (final code in provider.codes)
                    if (code != _base)
                      ListTile(
                        key: ValueKey(code),
                        leading: IconButton(
                          tooltip: provider.isFavourite(code)
                              ? 'Remove $code from favourites'
                              : 'Add $code to favourites',
                          onPressed: () => provider.toggleFavourite(code),
                          icon: Icon(
                            provider.isFavourite(code)
                                ? Icons.star
                                : Icons.star_border,
                          ),
                        ),
                        title: Text(code),
                        subtitle: Text(rates.names[code] ?? ''),
                        trailing: Text(
                          formatRate(rates.rate(_base, code)),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                RateDetailScreen(from: _base, to: code),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
