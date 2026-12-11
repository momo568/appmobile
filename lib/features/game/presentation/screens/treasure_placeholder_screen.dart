import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../domain/game_result.dart';

/// Écran du trésor **provisoire** : affiche le [GameResult] reçu.
///
/// Le vrai écran (coffre animé, certificat, partage) est la partie
/// d'Oumaima : elle remplacera cet écran dans la route `/play/:id/treasure`.
class TreasurePlaceholderScreen extends StatelessWidget {
  const TreasurePlaceholderScreen({super.key, required this.result});

  /// `null` si on arrive ici sans résultat (par exemple par un lien direct).
  final GameResult? result;

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    return Scaffold(
      appBar: AppBar(title: const Text('Trésor')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (result == null)
                const Text('Aucun résultat à afficher.')
              else ...[
                Text(
                  result.adventureTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text('Score : ${result.score} points'),
                Text('Temps : ${_formatDuration(result.duration)}'),
                Text('Code : ${result.code}'),
                Text(
                  'Étapes réussies : ${result.solvedSteps} / ${result.totalSteps}',
                ),
                const SizedBox(height: 8),
                Text(
                  result.allStepsSolved
                      ? 'Certificat disponible'
                      : 'Termine toutes les étapes pour obtenir le certificat.',
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go(AppRoutes.adventures),
                child: const Text('Retour aux aventures'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 1 h 05 min, ou 12 min 30 s.
  static String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    if (hours > 0) {
      return '$hours h ${minutes.toString().padLeft(2, '0')} min';
    }
    return '$minutes min ${seconds.toString().padLeft(2, '0')} s';
  }
}
