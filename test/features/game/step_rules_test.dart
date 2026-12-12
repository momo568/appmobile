import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/game/domain/step_state.dart';

void main() {
  const LatLon target = (lat: 35.2403, lon: 9.1197);

  /// Une position à [meters] mètres au nord de la cible.
  LocationFix fixAt(double meters, {double accuracy = 5}) {
    return (
      position: GeoUtils.destination(target, 0, meters),
      accuracy: accuracy,
    );
  }

  group('StepRules.evaluate (règle 1 : déblocage à moins de 30 m)', () {
    test('à 29 m, l’étape est débloquée', () {
      expect(StepRules.evaluate(fixAt(29), target), isA<StepUnlocked>());
    });

    test('à 31 m, l’étape reste verrouillée (mais tout près)', () {
      final state = StepRules.evaluate(fixAt(31), target);

      expect(state, isNot(isA<StepUnlocked>()));
      expect(state, isA<StepNearby>());
    });

    test('à 150 m, l’étape est verrouillée', () {
      expect(StepRules.evaluate(fixAt(150), target), isA<StepLocked>());
    });

    test('une position précise à 50 m près est ignorée', () {
      expect(StepRules.evaluate(fixAt(10, accuracy: 50), target), isNull);
    });

    test('une précision de 30 m tout juste est acceptée', () {
      expect(
        StepRules.evaluate(fixAt(10, accuracy: 30), target),
        isA<StepUnlocked>(),
      );
    });

    test('l’état garde la distance au lieu', () {
      final state = StepRules.evaluate(fixAt(150), target);

      expect(state, isA<StepLocked>());
      if (state is StepLocked) {
        expect(state.distance, closeTo(150, 0.5));
      }
    });
  });
}
