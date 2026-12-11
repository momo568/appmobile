import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/certificate.dart';
import 'package:kenz/features/game/domain/game_result.dart';

GameResult sbeitlaResult({int solvedSteps = 14}) => GameResult(
  adventureId: 'sbeitla',
  adventureTitle: 'Le secret de Sufetula',
  score: 1340,
  duration: const Duration(hours: 2, minutes: 12),
  letters: const ['S', 'U', 'F', 'E', 'T', 'U', 'L', 'A'],
  solvedSteps: solvedSteps,
  totalSteps: 14,
  finishedAt: DateTime(2026, 12, 10, 17, 30),
);

void main() {
  group('Certificate.fromResult (règle 10)', () {
    test('toutes les étapes validées → certificat délivré', () {
      final certificate = Certificate.fromResult(sbeitlaResult());

      expect(certificate, isNotNull);
      expect(certificate?.code, 'SUFETULA');
    });

    test('une étape manquante → pas de certificat', () {
      expect(Certificate.fromResult(sbeitlaResult(solvedSteps: 13)), isNull);
    });
  });

  group('Certificate', () {
    final certificate = Certificate.fromResult(sbeitlaResult());

    test('sous-titre : titre et date', () {
      expect(certificate?.subtitle, 'Le secret de Sufetula · 10 déc. 2026');
    });

    test('le texte partagé contient le code, le score et le temps', () {
      final text = certificate?.shareText ?? '';

      expect(text, contains('Le secret de Sufetula'));
      expect(text, contains('SUFETULA'));
      expect(text, contains('1 340 points'));
      expect(text, contains('2 h 12'));
    });
  });
}
