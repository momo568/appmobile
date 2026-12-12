import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/nearby_alert.dart';
import 'package:kenz/features/game/domain/step_state.dart';

void main() {
  group('NearbyAlert (règle 14 : notification à moins de 50 m)', () {
    late NearbyAlert alert;

    setUp(() {
      alert = NearbyAlert();
    });

    test('à 45 m de l’étape : on prévient le joueur', () {
      // Arrange : préparer
      const state = StepNearby(distance: 45);

      // Act : agir, une seule action
      final notify = alert.shouldNotify(stepIndex: 0, state: state);

      // Assert : vérifier
      expect(notify, isTrue);
    });

    test('à 50 m pile : pas encore', () {
      // Arrange : préparer
      const state = StepNearby(distance: 50);

      // Act : agir, une seule action
      final notify = alert.shouldNotify(stepIndex: 0, state: state);

      // Assert : vérifier
      expect(notify, isFalse);
    });

    test('à 120 m : trop loin', () {
      // Arrange : préparer
      const state = StepLocked(distance: 120);

      // Act : agir, une seule action
      final notify = alert.shouldNotify(stepIndex: 0, state: state);

      // Assert : vérifier
      expect(notify, isFalse);
    });

    test('sans position GPS : rien', () {
      // Arrange : préparer
      const state = StepLocked();

      // Act : agir, une seule action
      final notify = alert.shouldNotify(stepIndex: 0, state: state);

      // Assert : vérifier
      expect(notify, isFalse);
    });

    test('déjà sur le lieu (moins de 30 m) : on prévient aussi', () {
      // Arrange : préparer
      const state = StepUnlocked(distance: 10);

      // Act : agir, une seule action
      final notify = alert.shouldNotify(stepIndex: 0, state: state);

      // Assert : vérifier
      expect(notify, isTrue);
    });

    test('une seule notification par étape', () {
      // Arrange : préparer (déjà prévenu à 45 m)
      alert.shouldNotify(stepIndex: 0, state: const StepNearby(distance: 45));

      // Act : agir, une seule action
      final again = alert.shouldNotify(
        stepIndex: 0,
        state: const StepNearby(distance: 35),
      );

      // Assert : vérifier
      expect(again, isFalse);
    });

    test('l’étape suivante a droit à sa notification', () {
      // Arrange : préparer (étape 1 déjà annoncée)
      alert.shouldNotify(stepIndex: 0, state: const StepNearby(distance: 45));

      // Act : agir, une seule action
      final next = alert.shouldNotify(
        stepIndex: 1,
        state: const StepNearby(distance: 40),
      );

      // Assert : vérifier
      expect(next, isTrue);
    });

    test('étape réussie : pas de notification', () {
      // Arrange : préparer
      const state = StepSolved();

      // Act : agir, une seule action
      final notify = alert.shouldNotify(stepIndex: 0, state: state);

      // Assert : vérifier
      expect(notify, isFalse);
    });
  });
}
