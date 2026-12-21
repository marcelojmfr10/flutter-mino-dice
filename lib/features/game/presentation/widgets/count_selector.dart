import 'package:flutter/material.dart';

/// Selector de 0..[max] (apuesta o resultado) de un jugador.
class CountSelector extends StatelessWidget {
  const CountSelector({
    super.key,
    required this.playerName,
    required this.max,
    required this.value,
    required this.onChanged,
    this.hint,
    this.extra,
  });

  final String playerName;
  final int max;
  final int? value;
  final ValueChanged<int> onChanged;
  final String? hint;

  /// Contenido adicional bajo el selector (p. ej. bonus).
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(playerName, style: textTheme.titleMedium)),
                if (hint != null) Text(hint!, style: textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (var i = 0; i <= max; i++)
                  ChoiceChip(
                    label: Text('$i'),
                    selected: value == i,
                    onSelected: (_) => onChanged(i),
                  ),
              ],
            ),
            if (extra != null) ...[const SizedBox(height: 8), extra!],
          ],
        ),
      ),
    );
  }
}
