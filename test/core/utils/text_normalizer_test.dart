import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/utils/text_normalizer.dart';

void main() {
  group('TextNormalizer.normalize', () {
    test('met en minuscules et enlève les espaces en trop', () {
      expect(
        TextNormalizer.normalize('  Empire   BYZANTIN '),
        'empire byzantin',
      );
    });

    test('enlève les accents', () {
      expect(TextNormalizer.normalize('Sbeïtla'), 'sbeitla');
      expect(TextNormalizer.normalize('Dioclétien'), 'diocletien');
      expect(TextNormalizer.normalize('Cœur'), 'coeur');
    });

    test('arabe : réunit les variantes d’une même lettre', () {
      expect(
        TextNormalizer.normalize('الإمبراطورية'),
        TextNormalizer.normalize('الامبراطوريه'),
      );
      // Voyelles et trait d'allongement ignorés, chiffres arabes lus.
      expect(
        TextNormalizer.normalize('زَيْتُون'),
        TextNormalizer.normalize('زيتـــون'),
      );
      expect(TextNormalizer.normalize('٦٤٧'), '647');
    });
  });

  group('TextNormalizer.matchesAny', () {
    // Réponses du défi « texte » de Sbeitla.
    const answers = ['byzantin', 'byzantins', 'empire byzantin', 'byzance'];

    test('« Byzantins », « byzantin » et « BYZANTIN » sont acceptés', () {
      expect(TextNormalizer.matchesAny('Byzantins', answers), isTrue);
      expect(TextNormalizer.matchesAny('byzantin', answers), isTrue);
      expect(TextNormalizer.matchesAny('BYZANTIN', answers), isTrue);
    });

    test('une mauvaise réponse ou une réponse vide est refusée', () {
      expect(TextNormalizer.matchesAny('romain', answers), isFalse);
      expect(TextNormalizer.matchesAny('   ', answers), isFalse);
    });
  });
}
