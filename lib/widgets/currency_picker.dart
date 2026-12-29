import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/rates_provider.dart';

class CurrencyPicker extends StatelessWidget {
  const CurrencyPicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RatesProvider>();
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          onChanged: (code) => onChanged(code!),
          items: [
            for (final code in provider.codes)
              DropdownMenuItem(
                value: code,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$code  ${provider.rates!.names[code] ?? ''}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (provider.isFavourite(code))
                      const Icon(
                        Icons.star,
                        size: 18,
                        semanticLabel: 'Favourite',
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
