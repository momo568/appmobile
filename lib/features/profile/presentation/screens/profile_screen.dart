import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/french_format.dart';
import '../../../../core/widgets/card_header.dart';
import '../../../adventures/presentation/widgets/message_view.dart';
import '../../../game/domain/certificate.dart';
import '../../../game/domain/game_result.dart';
import '../../domain/game_badge.dart';
import '../../domain/profile_stats.dart';
import '../game_badge_ui.dart';
import '../profile_cubit.dart';
import '../profile_state.dart';

/// Onglet « Profil » : résumé, lettres gagnées, badges, meilleurs scores
/// et historique des parties.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Mon profil')),
        actions: [
          IconButton(
            tooltip: context.tr('Réglages'),
            icon: const Icon(Icons.settings),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          // switch exhaustif sur l'état sealed : un cas par état.
          return switch (state) {
            ProfileLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProfileEmpty() => MessageView(
              icon: Icons.emoji_events_outlined,
              title: context.tr('Ton profil est encore vide'),
              message: context.tr(
                'Termine ta première aventure pour gagner des lettres, '
                'des badges et un score.',
              ),
              action: FilledButton(
                onPressed: () => context.go(AppRoutes.adventures),
                child: Text(context.tr('Voir les aventures')),
              ),
            ),
            ProfileError(:final message) => MessageView(
              icon: Icons.error_outline,
              title: context.tr('Profil indisponible'),
              message: context.tr(message),
              action: FilledButton(
                onPressed: () => context.read<ProfileCubit>().load(),
                child: Text(context.tr('Réessayer')),
              ),
            ),
            ProfileLoaded(:final stats) => _ProfileContent(stats: stats),
          };
        },
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.stats});

  final ProfileStats stats;

  @override
  Widget build(BuildContext context) {
    // Sur tablette, le contenu garde une largeur confortable à lire.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _Summary(stats: stats),
            const SizedBox(height: 24),
            if (stats.letters.isNotEmpty) ...[
              CardHeader(icon: Icons.key, title: context.tr('Lettres gagnées')),
              const SizedBox(height: 8),
              for (final result in stats.letters) _LettersCard(result: result),
              const SizedBox(height: 16),
            ],
            CardHeader(icon: Icons.military_tech, title: context.tr('Badges')),
            const SizedBox(height: 8),
            _Badges(earned: stats.earnedBadges),
            const SizedBox(height: 24),
            CardHeader(
              icon: Icons.leaderboard,
              title: context.tr('Meilleurs scores'),
            ),
            const SizedBox(height: 8),
            for (final (index, result) in stats.bestScores.indexed)
              _BestScoreTile(rank: index + 1, result: result),
            const SizedBox(height: 24),
            CardHeader(icon: Icons.history, title: context.tr('Historique')),
            const SizedBox(height: 8),
            for (final result in stats.history) _HistoryTile(result: result),
          ],
        ),
      ),
    );
  }
}

/// Les 3 chiffres du haut : aventures, meilleur score, temps de jeu.
class _Summary extends StatelessWidget {
  const _Summary({required this.stats});

  final ProfileStats stats;

  @override
  Widget build(BuildContext context) {
    final adventures = stats.adventuresFinished;
    return Row(
      children: [
        _StatCard(
          value: '$adventures',
          label: context.noun(adventures, 'aventure', 'aventures'),
        ),
        const SizedBox(width: 8),
        _StatCard(
          value: FrenchFormat.number(stats.bestScore),
          label: context.tr('meilleur score'),
        ),
        const SizedBox(width: 8),
        _StatCard(
          value: context.duration(stats.totalTime),
          label: context.tr('de jeu'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      // Lu en une seule phrase par TalkBack : « 1 340 meilleur score ».
      child: Semantics(
        container: true,
        label: '$value $label',
        excludeSemantics: true,
        child: Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              children: [
                FittedBox(
                  child: Text(
                    value,
                    style: textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Les lettres trouvées dans une aventure, une case par lettre.
class _LettersCard extends StatelessWidget {
  const _LettersCard({required this.result});

  final GameResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final complete = result.allStepsSolved;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        container: true,
        label: context.tr(
          complete
              ? '{title} : lettres {letters}, code complet'
              : '{title} : lettres {letters}',
          {
            'title': result.adventureTitle,
            'letters': result.letters.join(', '),
          },
        ),
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(result.adventureTitle, style: textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                // Le code se lit de gauche à droite, même en arabe.
                textDirection: TextDirection.ltr,
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final letter in result.letters)
                    Container(
                      width: 36,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        letter,
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tous les badges : gagnés en couleur, à gagner en gris.
class _Badges extends StatelessWidget {
  const _Badges({required this.earned});

  final Set<GameBadge> earned;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 3 badges par ligne sur téléphone, plus sur un grand écran.
        final columns = (constraints.maxWidth / 120).floor().clamp(3, 5);
        final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 16,
          children: [
            for (final badge in GameBadge.values)
              SizedBox(
                width: width,
                child: _BadgeTile(badge: badge, earned: earned.contains(badge)),
              ),
          ],
        );
      },
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.earned});

  final GameBadge badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: context.tr(
        earned
            ? 'Badge {label}, gagné. {description}'
            : 'Badge {label}, à gagner. {description}',
        {
          'label': context.tr(badge.label),
          'description': context.tr(badge.description),
        },
      ),
      excludeSemantics: true,
      child: Column(
        children: [
          // Implicite : la couleur change en douceur quand le badge est gagné.
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: earned ? colors.primary : colors.surfaceContainerHighest,
            ),
            child: Icon(
              earned ? badge.icon : Icons.lock_outline,
              color: earned ? colors.onPrimary : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(badge.label),
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: earned ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.tr(badge.description),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Meilleure partie d'une aventure, avec son rang.
class _BestScoreTile extends StatelessWidget {
  const _BestScoreTile({required this.rank, required this.result});

  final int rank;
  final GameResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hints = result.hintsUsed;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.tertiaryContainer,
          foregroundColor: colors.onTertiaryContainer,
          child: Text('$rank'),
        ),
        title: Text(result.adventureTitle),
        subtitle: Text(
          '${context.duration(result.duration)} · '
          '${context.count(hints, 'indice', 'indices')}',
        ),
        trailing: Text(
          context.tr('{n} pts', {'n': FrenchFormat.number(result.score)}),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800, color: colors.primary),
        ),
      ),
    );
  }
}

/// Une partie terminée : date, temps, score, certificat ou non.
///
/// Toucher une partie complète ouvre son certificat.
class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.result});

  final GameResult result;

  @override
  Widget build(BuildContext context) {
    final certificate = Certificate.fromResult(result);
    final complete = certificate != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: complete
            ? () => context.push(AppRoutes.certificate, extra: certificate)
            : null,
        leading: Icon(
          complete ? Icons.workspace_premium : Icons.flag_outlined,
          semanticLabel: complete
              ? context.tr('Certificat obtenu')
              : context.tr('Sans certificat'),
        ),
        title: Text(result.adventureTitle),
        subtitle: Text(
          context.tr('{date} · {duration} · {solved}/{total} étapes', {
            'date': context.date(result.finishedAt),
            'duration': context.duration(result.duration),
            'solved': result.solvedSteps,
            'total': result.totalSteps,
          }),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('{n} pts', {'n': FrenchFormat.number(result.score)}),
            ),
            if (complete) const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
