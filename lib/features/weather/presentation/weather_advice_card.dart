import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/translations.dart';
import '../../../core/theme/kenz_colors.dart';
import '../../../core/utils/geo_utils.dart';
import '../domain/weather_advice.dart';
import '../domain/weather_repository.dart';
import 'weather_cubit.dart';
import 'weather_state.dart';

/// Carte autonome : météo des 6 prochaines heures et conseils
/// (ex. « 18 °C · pluie 60 % » avec le badge « Parapluie »).
///
/// Exemple : `WeatherAdviceCard(location: (lat: adventure.lat, lon: adventure.lon))`.
/// Le [WeatherRepository] est fourni par un `RepositoryProvider` (voir app.dart).
class WeatherAdviceCard extends StatelessWidget {
  const WeatherAdviceCard({super.key, required this.location});

  final LatLon location;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          WeatherCubit(context.read<WeatherRepository>())..load(location),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<WeatherCubit, WeatherState>(
            // switch exhaustif sur l'état scellé.
            builder: (context, state) => switch (state) {
              WeatherLoading() => Center(
                child: CircularProgressIndicator(
                  semanticsLabel: context.tr('Chargement de la météo'),
                ),
              ),
              WeatherLoaded() => _WeatherView(state: state),
              WeatherError(:final message) => Row(
                children: [
                  Expanded(child: Text(context.tr(message))),
                  TextButton.icon(
                    onPressed: () =>
                        context.read<WeatherCubit>().load(location),
                    icon: const Icon(Icons.refresh),
                    label: Text(context.tr('Réessayer')),
                  ),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _WeatherView extends StatelessWidget {
  const _WeatherView({required this.state});

  final WeatherLoaded state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final degrees = state.temperature?.round();
    final rain = context.tr('pluie {n} %', {'n': state.rainProbability});
    final headline = degrees == null
        ? rain
        : '${context.translations.leftToRight('$degrees °C')} · $rain';

    // Phrase complète lue par le lecteur d'écran (TalkBack).
    final spoken = [
      if (degrees != null) context.tr('{n} degrés', {'n': degrees}),
      context.tr('{n} % de risque de pluie dans les 6 prochaines heures', {
        'n': state.rainProbability,
      }),
      for (final advice in state.advices) context.tr(advice.message),
    ].join('. ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: context.tr('Météo : {text}', {'text': spoken}),
          excludeSemantics: true,
          child: Row(
            children: [
              _WeatherIcon(advices: state.advices),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      context.tr('Dans les 6 prochaines heures'),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final advice in state.advices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: _AdviceBadge(advice: advice),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('Source : Open-Meteo.com'),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Pictogramme de la météo, dans un carré arrondi bleu clair.
class _WeatherIcon extends StatelessWidget {
  const _WeatherIcon({required this.advices});

  final List<WeatherAdvice> advices;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = advices.contains(WeatherAdvice.umbrella)
        ? Icons.water_drop
        : advices.contains(WeatherAdvice.water)
        ? Icons.wb_sunny
        : Icons.thermostat;

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: colorScheme.onTertiaryContainer, size: 30),
    );
  }
}

/// Badge doré d'un conseil (« Parapluie », « Eau »).
class _AdviceBadge extends StatelessWidget {
  const _AdviceBadge({required this.advice});

  final WeatherAdvice advice;

  @override
  Widget build(BuildContext context) {
    final colors = context.kenzColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.goldContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(advice.icon, size: 18, color: colors.onGoldContainer),
          const SizedBox(width: 6),
          Text(
            context.tr(advice.badgeLabel),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colors.onGoldContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icône et libellé court de chaque conseil (switch exhaustifs sur l'enum).
extension on WeatherAdvice {
  IconData get icon => switch (this) {
    WeatherAdvice.umbrella => Icons.umbrella,
    WeatherAdvice.water => Icons.water_drop_outlined,
  };

  String get badgeLabel => switch (this) {
    WeatherAdvice.umbrella => 'Parapluie',
    WeatherAdvice.water => 'Eau',
  };
}
