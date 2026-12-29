import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A line chart of [values], at least two, scaled from lowest to highest.
class RateChart extends StatelessWidget {
  const RateChart({super.key, required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 220),
    painter: _LinePainter(values, Theme.of(context).colorScheme.primary),
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce(min);
    final range = values.reduce(max) - low;
    Offset point(int i) => Offset(
      size.width * i / (values.length - 1),
      range == 0
          ? size.height / 2
          : size.height * (1 - (values[i] - low) / range),
    );

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(point(i).dx, point(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = color.withValues(alpha: 0.12))
      ..drawPath(
        line,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(point(values.length - 1), 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.values != values || old.color != color;
}
