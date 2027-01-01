import 'compass_service.dart';
import 'location_service.dart';
import 'notification_service.dart';
import 'shake_service.dart';
import 'sound_effect_service.dart';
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
    this.shake = const NoShakeService(),
    this.notification = const NoNotificationService(),
    this.sounds = const NoSoundEffectService(),
  });

  /// Les vrais capteurs du téléphone.
  const GameSensors.device()
    : location = const GeolocatorLocationService(),
      compass = const FlutterCompassService(),
      vibration = const DeviceVibrationService(),
      shake = const AccelerometerShakeService(),
      notification = const LocalNotificationService(),
      sounds = const AssetSoundEffectService();

  final LocationService location;
  final CompassService compass;
  final VibrationService vibration;

  /// Secouer le téléphone pour un indice (aucune secousse si on ne
  /// donne rien : pratique pour les tests qui n'en ont pas besoin).
  final ShakeService shake;

  /// Notification quand l'étape est à moins de 50 m (règle 14).
  final NotificationService notification;

  /// Effets sonores (coffre au trésor).
  final SoundEffectService sounds;
}
