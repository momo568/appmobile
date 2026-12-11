import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/adventure.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_filter.dart';
import 'package:kenz/features/adventures/domain/entities/step_type.dart';
import 'package:kenz/features/adventures/presentation/adventure_formatters.dart';

import '../../helpers/adventure_fixtures.dart';

void main() {
  final sbeitla = buildAdventure();

  group('AdventureFilter', () {
    test('sans filtre, tout passe', () {
      expect(const AdventureFilter().isActive, isFalse);
      expect(const AdventureFilter().matches(sbeitla), isTrue);
    });

    test('la recherche ignore accents et majuscules', () {
      expect(const AdventureFilter(query: 'SBEÏTLA').matches(sbeitla), isTrue);
      expect(
        const AdventureFilter(query: 'kasserine').matches(sbeitla),
        isTrue,
      );
      expect(
        const AdventureFilter(query: 'carthage').matches(sbeitla),
        isFalse,
      );
    });

    test('filtre par difficulté et par ville', () {
      expect(
        const AdventureFilter(difficulty: Difficulty.medium).matches(sbeitla),
        isTrue,
      );
      expect(
        const AdventureFilter(difficulty: Difficulty.hard).matches(sbeitla),
        isFalse,
      );
      expect(const AdventureFilter(city: 'Tunis').matches(sbeitla), isFalse);
    });
  });

  group('Adventure', () {
    test('compte les lettres et liste les types de défis sans doublon', () {
      expect(sbeitla.letterCount, 2);
      expect(sbeitla.challengeTypes, [StepType.qr, StepType.quiz]);
      expect(sbeitla.stepLocations.length, 2);
    });
  });

  group('formatDuration', () {
    test('affiche les heures et les minutes', () {
      expect(formatDuration(150), '2 h 30');
      expect(formatDuration(65), '1 h 05');
      expect(formatDuration(60), '1 h');
      expect(formatDuration(45), '45 min');
    });

    test('pluralize accorde le nom', () {
      expect(pluralize(1, 'étape', 'étapes'), '1 étape');
      expect(pluralize(14, 'étape', 'étapes'), '14 étapes');
    });
  });
}
