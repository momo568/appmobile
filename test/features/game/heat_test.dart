import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/game/domain/heat.dart';

void main() {
  group('Heat.fromDistance (règle 13 : chaud / froid)', () {
    test('au-delà de 200 m : froid, aucune vibration', () {
      expect(Heat.fromDistance(250), Heat.cold);
      expect(Heat.cold.pulseInterval, isNull);
    });

    test('de 100 à 200 m : tiède, vibrations lentes', () {
      expect(Heat.fromDistance(200), Heat.warm);
      expect(Heat.fromDistance(100), Heat.warm);
      expect(Heat.warm.pulseInterval, isNotNull);
    });

    test('de 30 à 100 m : chaud, vibrations rapides', () {
      expect(Heat.fromDistance(99), Heat.hot);
      expect(Heat.fromDistance(30), Heat.hot);
      expect(
        Heat.hot.pulseInterval,
        lessThan(Heat.warm.pulseInterval ?? Duration.zero),
      );
    });

    test('à moins de 30 m : arrivé, plus de vibrations répétées', () {
      expect(Heat.fromDistance(29), Heat.arrived);
      expect(Heat.arrived.pulseInterval, isNull);
    });
  });

  group('Heat.gaugeLevel', () {
    test('0 quand on est loin, 1 quand on est arrivé', () {
      expect(Heat.gaugeLevel(500), 0);
      expect(Heat.gaugeLevel(300), 0);
      expect(Heat.gaugeLevel(30), 1);
      expect(Heat.gaugeLevel(5), 1);
    });

    test('plus on s’approche, plus le curseur avance', () {
      expect(Heat.gaugeLevel(120), greaterThan(Heat.gaugeLevel(200)));
    });
  });
}
