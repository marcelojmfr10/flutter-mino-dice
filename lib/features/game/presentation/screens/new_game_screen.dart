import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/rules/game_rules.dart';
import '../providers/game_providers.dart';

class NewGameScreen extends ConsumerWidget {
  const NewGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(newGameFormProvider);
    final form = ref.read(newGameFormProvider.notifier);
    final rounds = GameRules.roundsFor(names.length);

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva partida')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${names.length} jugadores · $rounds rondas',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < names.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('player-$i'),
                      initialValue: names[i],
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Jugador ${i + 1}',
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      onChanged: (v) => form.setName(i, v),
                    ),
                  ),
                  // Solo se puede quitar el último (mantiene los campos estables).
                  if (i == names.length - 1 &&
                      names.length > GameRules.minPlayers)
                    IconButton(
                      tooltip: 'Quitar',
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => form.remove(i),
                    ),
                ],
              ),
            ),
          if (names.length < GameRules.maxPlayers)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: form.add,
                icon: const Icon(Icons.add),
                label: const Text('Agregar jugador'),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: form.isValid
                ? () async {
                    final id = await form.create();
                    if (context.mounted) context.go('/game/$id');
                  }
                : null,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Comenzar'),
          ),
          if (!form.isValid)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Completa todos los nombres (sin repetir).',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
