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

  group('SoundChallenge (règle 6 : au moins 10 s)', () {
    const theatre = SoundChallenge(minSeconds: 10, minDecibels: 55);

    test('10 s avec un pic à 60 dB → réussi', () {
      // Act
      final ok = theatre.accepts(
        recorded: const Duration(seconds: 10),
        peakDecibels: 60,
      );

      // Assert
      expect(ok, isTrue);
    });

    test('trop court (9 s) → raté, même très fort', () {
      expect(
        theatre.accepts(recorded: const Duration(seconds: 9), peakDecibels: 90),
        isFalse,
      );
    });

    test('assez long mais trop faible (50 dB) → raté', () {
      expect(
        theatre.accepts(
          recorded: const Duration(seconds: 12),
          peakDecibels: 50,
        ),
        isFalse,
      );
    });

    test('le JSON demande 5 s : il faut quand même 10 s', () {
      // Arrange
      const short = SoundChallenge(minSeconds: 5, minDecibels: 40);

      // Assert
      expect(short.requiredDuration, const Duration(seconds: 10));
      expect(
        short.accepts(recorded: const Duration(seconds: 6), peakDecibels: 70),
        isFalse,
      );
    });

    test('progression de 0 à 1', () {
      expect(theatre.progress(Duration.zero), 0);
      expect(theatre.progress(const Duration(seconds: 5)), 0.5);
      expect(theatre.progress(const Duration(seconds: 30)), 1);
    });
  });
}
