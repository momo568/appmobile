import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/weather/domain/weather.dart';
import 'package:kenz/features/weather/domain/weather_repository.dart';
import 'package:kenz/features/weather/presentation/weather_advice_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  testWidgets('affiche « pluie 60 % » et le badge « Parapluie »', (
    tester,
  ) async {
    const sbeitla = (lat: 35.2403, lon: 9.1197);
    final repository = MockWeatherRepository();
    // Prévision pour l'heure en cours (la carte utilise la vraie horloge).
    final now = DateTime.now();
    when(() => repository.getWeather(sbeitla)).thenAnswer(
      (_) async => Weather(
        hours: [
          (
            time: DateTime(now.year, now.month, now.day, now.hour),
            temperature: 18,
            rainProbability: 60,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RepositoryProvider<WeatherRepository>.value(
            value: repository,
            child: const WeatherAdviceCard(location: sbeitla),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('18 °C · pluie 60 %'), findsOneWidget);
    expect(find.text('Parapluie'), findsOneWidget);
    // Le lecteur d'écran lit une phrase complète.
    expect(
      find.bySemanticsLabel(RegExp('Prenez un parapluie')),
      findsOneWidget,
    );
  });
}
