import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/utils/map_frame.dart';

void main() {
  test('aucun point → toute la Tunisie', () {
    // Act
    final frame = MapFrame.forPoints(const []);

    // Assert
    expect(frame, isA<CountryFrame>());
  });

  test('un seul point → zoom sur ce point', () {
    // Act
    final frame = MapFrame.forPoints(const [(lat: 35.24, lon: 9.12)]);

    // Assert
    expect(frame, isA<PointFrame>());
    expect((frame as PointFrame).point, (lat: 35.24, lon: 9.12));
  });

  test('plusieurs souvenirs au même endroit → zoom sur ce point', () {
    // Act
    final frame = MapFrame.forPoints(const [
      (lat: 35.24, lon: 9.12),
      (lat: 35.24, lon: 9.12),
    ]);

    // Assert : un cadre de taille nulle ferait un zoom infini.
    expect(frame, isA<PointFrame>());
  });

  test('plusieurs points → cadre qui les contient tous', () {
    // Arrange
    const points = [(lat: 35.24, lon: 9.12), (lat: 36.85, lon: 10.32)];

    // Act
    final frame = MapFrame.forPoints(points);

    // Assert
    expect(frame, isA<BoundsFrame>());
    expect((frame as BoundsFrame).points, points);
  });
}
