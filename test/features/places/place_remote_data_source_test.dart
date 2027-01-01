import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/places/data/place_remote_data_source.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('PlaceRemoteDataSource', () {
    late _MockDio dio;

    setUp(() {
      dio = _MockDio();
      when(() => dio.get<Map<String, dynamic>>(any())).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(),
          data: {'title': 'Sbeitla', 'extract': 'Une ville.'},
        ),
      );
    });

    /// L'adresse appelée pour [wikiTitle].
    Future<Uri> calledUrl(String wikiTitle) async {
      await PlaceRemoteDataSource(dio).fetchSummary(wikiTitle);
      final captured = verify(
        () => dio.get<Map<String, dynamic>>(captureAny()),
      ).captured;
      return Uri.parse(captured.single as String);
    }

    test('sans préfixe : Wikipédia en français', () async {
      final url = await calledUrl('Arc de Dioclétien');

      expect(url.host, 'fr.wikipedia.org');
      expect(url.pathSegments.last, 'Arc_de_Dioclétien');
    });

    test('« ar: » : Wikipédia en arabe', () async {
      final url = await calledUrl('ar:سبيطلة');

      expect(url.host, 'ar.wikipedia.org');
      expect(url.pathSegments.last, 'سبيطلة');
    });
  });
}
