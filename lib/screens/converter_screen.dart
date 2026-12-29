import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/conversion.dart';
import '../models/formats.dart';
import '../models/rates.dart';
import '../providers/history_provider.dart';
import '../widgets/currency_picker.dart';
import '../widgets/rates_body.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _amount = TextEditingController(text: '100');
  String _from = 'EUR';
  String _to = 'USD';
  int _swaps = 0;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _swap() => setState(() {
    final from = _from;
    _from = _to;
    _to = from;
    _swaps++;
  });

  void _save(double amount, Rates rates) {
    context.read<HistoryProvider>().add(
      Conversion(
        amount: amount,
        from: _from,
        to: _to,
        result: rates.convert(amount, _from, _to),
        savedAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Saved to history')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Convert')),
    body: RatesBody(
      builder: (context, _, rates) {
        final amount = parseAmount(_amount.text);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _amount,
              autovalidateMode: AutovalidateMode.always,
              validator: (text) =>
                  parseAmount(text) == null ? 'Enter an amount above 0' : null,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                LengthLimitingTextInputFormatter(12),
              ],
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            CurrencyPicker(
              label: 'From',
              value: _from,
              onChanged: (code) => setState(() => _from = code),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: IconButton.filledTonal(
                  tooltip: 'Swap currencies',
                  onPressed: _swap,
                  icon: AnimatedRotation(
                    turns: _swaps / 2,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(Icons.swap_vert),
                  ),
                ),
              ),
            ),
            CurrencyPicker(
              label: 'To',
              value: _to,
              onChanged: (code) => setState(() => _to = code),
            ),
            const SizedBox(height: 24),
            _ResultCard(amount: amount, from: _from, to: _to, rates: rates),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: amount == null ? null : () => _save(amount, rates),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save to history'),
            ),
          ],
        );
      },
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.amount,
    required this.from,
    required this.to,
    required this.rates,
  });

  final double? amount;
  final String from, to;
  final Rates rates;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final amount = this.amount;
    return Card.filled(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: scheme.onPrimaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              if (amount != null) Text('${formatMoney(amount)} $from ='),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  amount == null
                      ? 'No result'
                      : '${formatMoney(rates.convert(amount, from, to))} $to',
                  style: text.displaySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text('1 $from = ${formatRate(rates.rate(from, to))} $to'),
              Text('Rates of ${formatDate(rates.date)}'),
            ],
          ),
        ),
      ),
    );
  }
}
