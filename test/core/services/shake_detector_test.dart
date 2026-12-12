import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/shake_service.dart';

void main() {
  group('ShakeDetector', () {
    late ShakeDetector detector;
    final start = DateTime(2027, 1, 5, 10);

    setUp(() => detector = ShakeDetector());

    test('un téléphone posé (1 g) n’est pas une secousse', () {
      expect(detector.isShake(0, 0, 9.81, start), isFalse);
    });

    test('une marche normale (1,5 g) n’est pas une secousse', () {
      expect(detector.isShake(5, 3, 12, start), isFalse);
    });

    test('un mouvement brusque (plus de 2,7 g) est une secousse', () {
      expect(detector.isShake(25, 5, 9.81, start), isTrue);
    });

    test('le va-et-vient qui suit ne compte pas une 2e fois', () {
      // Arrange : préparer
      detector.isShake(25, 5, 9.81, start);

      // Act : agir, une seule action
      final again = detector.isShake(
        -25,
        5,
        9.81,
        start.add(const Duration(milliseconds: 400)),
      );

      // Assert : vérifier
      expect(again, isFalse);
    });

    test('une nouvelle secousse après 1,5 s compte de nouveau', () {
      // Arrange : préparer
      detector.isShake(25, 5, 9.81, start);

      // Act : agir, une seule action
      final again = detector.isShake(
        25,
        5,
        9.81,
        start.add(const Duration(seconds: 2)),
      );

      // Assert : vérifier
      expect(again, isTrue);
    });
  });

  group('FakeShakeService', () {
    test('shake() envoie un événement sur le flux', () async {
      // Arrange : préparer
      final service = FakeShakeService();
      final shakes = <void>[];
      final subscription = service.shakes().listen(shakes.add);

      // Act : agir, une seule action
      service.shake();
      await Future<void>.delayed(Duration.zero);

      // Assert : vérifier
      expect(shakes, hasLength(1));
      await subscription.cancel();
      await service.dispose();
    });
  });
}
