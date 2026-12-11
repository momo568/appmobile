import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_step.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';

/// Validation des réponses : la logique est dans le domain,
/// les widgets de défi ne font que l'appeler.
void main() {
  group('QrChallenge', () {
    const challenge = QrChallenge(qrCode: 'KENZ-SBEITLA-01');

    test('accepte le texte exact, espaces autour ignorés', () {
      expect(challenge.accepts('KENZ-SBEITLA-01'), isTrue);
      expect(challenge.accepts('  KENZ-SBEITLA-01\n'), isTrue);
    });

    test('le code tapé à la main ignore les majuscules', () {
      expect(challenge.acceptsTyped('kenz-sbeitla-01 '), isTrue);
      expect(challenge.acceptsTyped('kenz-sbeitla-1'), isFalse);
    });

    test('refuse un autre code', () {
      expect(challenge.accepts('KENZ-SBEITLA-02'), isFalse);
      expect(challenge.accepts(''), isFalse);
    });
  });

  group('QuizChallenge et TrueFalseChallenge', () {
    test('le quiz accepte seulement le bon index', () {
      const quiz = QuizChallenge(choices: ['A', 'B', 'C'], answerIndex: 1);
      expect(quiz.accepts(1), isTrue);
      expect(quiz.accepts(0), isFalse);
    });

    test('vrai / faux compare le booléen', () {
      const statement = TrueFalseChallenge(statement: 'Vrai ?', answer: true);
      expect(statement.accepts(true), isTrue);
      expect(statement.accepts(false), isFalse);
    });
  });

  group('Réponses tapées (texte, anagramme, code)', () {
    test('« Byzantins », « byzantin » et « BYZANTIN » sont acceptés', () {
      const challenge = TextChallenge(answers: ['byzantin', 'byzantins']);
      expect(challenge.accepts('Byzantins'), isTrue);
      expect(challenge.accepts('byzantin'), isTrue);
      expect(challenge.accepts('BYZANTIN'), isTrue);
      expect(challenge.accepts('romain'), isFalse);
    });

    test('l’anagramme ignore les accents et les espaces', () {
      const challenge = AnagramChallenge(
        scrambled: 'TALEUSUF',
        answers: ['sufetula'],
      );
      expect(challenge.accepts(' Sufétula '), isTrue);
      expect(challenge.accepts('TALEUSUF'), isFalse);
    });

    test('le code donne sa longueur et refuse une saisie vide', () {
      const challenge = CodeChallenge(answers: ['sufetula']);
      expect(challenge.length, 8);
      expect(challenge.accepts('SUFETULA'), isTrue);
      expect(challenge.accepts(''), isFalse);
    });
  });

  group('VoiceChallenge', () {
    const challenge = VoiceChallenge(answers: ['forum'], locale: 'fr_FR');

    test('accepte une phrase qui contient la réponse', () {
      expect(challenge.accepts('Je crois que c’est le Forum'), isTrue);
    });

    test('refuse un mot qui contient seulement la réponse', () {
      expect(challenge.accepts('les forums'), isFalse);
    });
  });

  test('la question de secours accepte la réponse normalisée', () {
    const fallback = FallbackQuestion(
      question: 'Nom romain de Sbeitla ?',
      answers: ['sufetula'],
    );
    expect(fallback.accepts('SUFETULA'), isTrue);
    expect(fallback.accepts('carthage'), isFalse);
  });
}
