import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/formats.dart';
import '../providers/rates_provider.dart';
import '../widgets/message_view.dart';
import '../widgets/rate_chart.dart';

/// The last 30 days of one rate.
class RateDetailScreen extends StatefulWidget {
  const RateDetailScreen({super.key, required this.from, required this.to});

  final String from, to;

  @override
  State<RateDetailScreen> createState() => _RateDetailScreenState();
}

class _RateDetailScreenState extends State<RateDetailScreen> {
  late Future<Map<DateTime, double>> _history = _load();

  Future<Map<DateTime, double>> _load() =>
      context.read<RatesProvider>().last30Days(widget.from, widget.to);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${widget.from} to ${widget.to}')),
    body: FutureBuilder(
      future: _history,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final history = snapshot.data;
        if (history == null) {
          return MessageView(
            icon: Icons.cloud_off,
            text: 'The chart needs a connection.',
            onRetry: () => setState(() => _history = _load()),
          );
        }
        if (history.length < 2) {
          return const MessageView(
            icon: Icons.show_chart,
            text: 'There are not enough rates for a chart.',
          );
        }
        return _History(history: history, to: widget.to);
      },
    ),
  );
}

class _History extends StatelessWidget {
  const _History({required this.history, required this.to});

  final Map<DateTime, double> history;
  final String to;

  @override
  Widget build(BuildContext context) {
    final values = history.values.toList();
    final change = (values.last / values.first - 1) * 100;
    final changeText =
        '${change >= 0 ? '+' : ''}${change.toStringAsFixed(2)} % in 30 days';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${formatRate(values.last)} $to',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        Text(changeText, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 32),
        Semantics(
          label: 'Chart of the last 30 days, $changeText',
          child: RateChart(values: values),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(formatDate(history.keys.first)),
            Text(formatDate(history.keys.last)),
          ],
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.arrow_upward),
          title: const Text('Highest'),
          trailing: Text(formatRate(values.reduce(max))),
        ),
        ListTile(
          leading: const Icon(Icons.arrow_downward),
          title: const Text('Lowest'),
          trailing: Text(formatRate(values.reduce(min))),
        ),
      ],
    );
  }
}
