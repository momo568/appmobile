import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/l10n/app_language.dart';
import 'package:kenz/core/l10n/translations.dart';
import 'package:kenz/features/game/domain/certificate.dart';
import 'package:kenz/features/game/presentation/certificate_texts.dart';

import '../../helpers/game_result_fixtures.dart';

void main() {
  group('Certificate.fromResult (règle 10)', () {
    test('toutes les étapes validées → certificat délivré', () {
      // Arrange
      final result = sbeitlaResult();

      // Act
      final certificate = Certificate.fromResult(result);

      // Assert
      expect(certificate, isNotNull);
      expect(certificate?.code, 'SUFETULA');
    });

    test('une étape manquante → pas de certificat', () {
      // Arrange
      final result = sbeitlaResult(solvedSteps: 13);

      // Act
      final certificate = Certificate.fromResult(result);

      // Assert
      expect(certificate, isNull);
    });
  });

  group('Certificate', () {
    // Arrange (commun aux tests)
    const french = Translations(AppLanguage.french);
    final certificate = Certificate.fromResult(sbeitlaResult());

    test('sous-titre : titre et date', () {
      // Act
      final subtitle = certificate?.subtitle(french);

      // Assert
      expect(subtitle, 'Le secret de Sufetula · 10 déc. 2026');
    });

    test('le texte partagé contient le code, le score et le temps', () {
      // Act
      final text = certificate?.shareText(french) ?? '';

      // Assert
      expect(text, contains('Le secret de Sufetula'));
      expect(text, contains('SUFETULA'));
      expect(text, contains('1 340 points'));
      expect(text, contains('2 h 12'));
    });

    test('le texte partagé suit la langue choisie', () {
      const english = Translations(AppLanguage.english);

      final text = certificate?.shareText(english) ?? '';

      expect(text, contains('Secret code: SUFETULA'));
      expect(text, contains('10 Dec 2026'));
    });

    test('numéro : date et heure de la victoire', () {
      expect(certificate?.number, 'KZ-20261210-1730');
    });
  });
}
