import 'compass_service.dart';
import 'location_service.dart';
import 'vibration_service.dart';

/// Les capteurs utilisés par le jeu, réunis pour être injectés.
///
/// `main.dart` donne les vrais capteurs ; les tests donnent les faux.
/// L'écran de jeu les lit avec `context.read<GameSensors>()`.
class GameSensors {
  const GameSensors({
    required this.location,
    required this.compass,
    required this.vibration,
  });

  /// Les vrais capteurs du téléphone.
  const GameSensors.device()
    : location = const GeolocatorLocationService(),
      compass = const FlutterCompassService(),
      vibration = const DeviceVibrationService();

  final LocationService location;
  final CompassService compass;
  final VibrationService vibration;
}
