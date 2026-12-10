import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/places/data/place_model.dart';

void main() {
  group('PlaceModel.fromJson', () {
    test('lit le titre, le résumé, la photo et les coordonnées', () {
      // Extrait d'une réponse de /page/summary/Sbeïtla.
      final json = <String, dynamic>{
        'type': 'standard',
        'title': 'Sbeïtla',
        'extract': 'Sbeïtla est une ville du centre-ouest de la Tunisie.',
        'thumbnail': {
          'source': 'https://upload.wikimedia.org/sbeitla.jpg',
          'width': 320,
          'height': 213,
        },
        'coordinates': {'lat': 35.2333, 'lon': 9},
      };

      final place = PlaceModel.fromJson(json);

      expect(place.title, 'Sbeïtla');
      expect(place.extract, startsWith('Sbeïtla est une ville'));
      expect(place.thumbnailUrl, 'https://upload.wikimedia.org/sbeitla.jpg');
      // 9 (int dans le JSON) devient bien un double.
      expect(place.coordinates, (lat: 35.2333, lon: 9.0));
    });

    test('photo et coordonnées absentes : null', () {
      final place = PlaceModel.fromJson(const {
        'title': 'Sufetula',
        'extract': 'Cité antique.',
      });

      expect(place.thumbnailUrl, isNull);
      expect(place.coordinates, isNull);
    });

    test('toJson puis fromJson redonne le même lieu (cache)', () {
      const place = PlaceModel(
        title: 'Sbeïtla',
        extract: 'Ville romaine.',
        thumbnailUrl: 'https://upload.wikimedia.org/sbeitla.jpg',
        coordinates: (lat: 35.24, lon: 9.12),
      );

      expect(PlaceModel.fromJson(place.toJson()), place);
    });
  });
}
