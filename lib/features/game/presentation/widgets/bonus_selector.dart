import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bonus extra por combinación de dados: cantidad libre de puntos.
class BonusSelector extends StatelessWidget {
  const BonusSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final int value;
  final ValueChanged<int> onChanged;

  /// Solo habilitado si el jugador apostó más de 0 y cumplió.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value > 0 ? '$value' : '',
      enabled: enabled,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: const Icon(Icons.casino_outlined),
        labelText: 'Bonus por combinación',
        prefixText: '+',
        helperText: enabled ? null : 'Solo si apostó más de 0 y cumplió',
        border: const OutlineInputBorder(),
      ),
      onChanged: (text) => onChanged(int.tryParse(text) ?? 0),
    );
  }
}
