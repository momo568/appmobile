import 'package:kenz/features/places/data/place_local_data_source.dart';
import 'package:kenz/features/places/data/place_remote_data_source.dart';
import 'package:kenz/features/places/domain/place_repository.dart';
import 'package:kenz/features/weather/domain/weather_repository.dart';
import 'package:mocktail/mocktail.dart';

// Fausses versions créées avec mocktail : on choisit leurs réponses
// avec `when(...)` et on vérifie leurs appels avec `verify(...)`.

class MockPlaceRepository extends Mock implements PlaceRepository {}

class MockPlaceRemoteDataSource extends Mock implements PlaceRemoteDataSource {}

class MockPlaceLocalDataSource extends Mock implements PlaceLocalDataSource {}

class MockWeatherRepository extends Mock implements WeatherRepository {}
