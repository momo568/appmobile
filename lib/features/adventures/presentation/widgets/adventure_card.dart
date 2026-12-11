import 'package:flutter/material.dart';

import '../../domain/entities/adventure.dart';
import '../adventure_formatters.dart';
import 'adventure_cover.dart';
import 'adventure_info_chips.dart';

/// Carte d'une aventure dans la liste : image, titre, lieu et pastilles.
class AdventureCard extends StatelessWidget {
  const AdventureCard({
    super.key,
    required this.adventure,
    required this.onTap,
  });

  final Adventure adventure;
  final VoidCallback onTap;

  /// Phrase lue par le lecteur d'écran (TalkBack) à la place du contenu.
  String get semanticLabel =>
      '${adventure.title}. ${adventure.city}, ${adventure.governorate}. '
      'Difficulté : ${adventure.difficulty.label}. '
      'Durée : ${formatDuration(adventure.durationMinutes)}. '
      '${pluralize(adventure.stepCount, 'étape', 'étapes')}.';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 2,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AdventureCover(adventure: adventure),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: DifficultyBadge(difficulty: adventure.difficulty),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      adventure.title,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AdventureLocation(adventure: adventure),
                    const SizedBox(height: 12),
                    AdventureInfoChips(adventure: adventure),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
