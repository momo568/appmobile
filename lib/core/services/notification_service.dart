import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notifications locales du téléphone (règle 14 : étape à moins de 50 m).
///
/// Le jeu n'appelle jamais `flutter_local_notifications` directement :
/// il passe par cette interface. Dans les tests, on la remplace par
/// [FakeNotificationService].
abstract interface class NotificationService {
  /// Demande la permission d'afficher des notifications (Android 13
  /// et plus). Renvoie `false` si le joueur refuse.
  Future<bool> requestPermission();

  /// Affiche une notification.
  Future<void> show({required String title, required String body});
}

/// Vraie version : `flutter_local_notifications`.
class LocalNotificationService implements NotificationService {
  const LocalNotificationService();

  // Un seul plugin pour toute l'application, préparé au premier usage.
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// Canal Android « Étapes proches » : le joueur peut le couper dans
  /// les réglages du téléphone. Importance haute : la notification
  /// s'affiche en haut de l'écran, même téléphone dans la poche.
  static const AndroidNotificationDetails _channel = AndroidNotificationDetails(
    'kenz_etapes_proches',
    'Étapes proches',
    channelDescription: 'Prévient quand le prochain lieu est à moins de 50 m.',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        // L'icône de l'application, celle de l'écran d'accueil.
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _init();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      // Android 12 et moins (ou autre système) : rien à demander.
      return await android?.requestNotificationsPermission() ?? true;
    } on Object {
      // Plugin indisponible : le jeu continue, sans notification.
      return false;
    }
  }

  @override
  Future<void> show({required String title, required String body}) async {
    try {
      await _init();
      await _plugin.show(
        // Toujours le même numéro : une nouvelle notification remplace
        // l'ancienne au lieu de s'empiler.
        id: 0,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: _channel),
      );
    } on Object {
      // Une notification ratée ne doit jamais arrêter le jeu.
    }
  }
}

/// Aucune notification : pour les tests qui n'en ont pas besoin.
class NoNotificationService implements NotificationService {
  const NoNotificationService();

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> show({required String title, required String body}) async {}
}

/// Fausse version pour les tests : retient les notifications « affichées ».
class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.granted = true});

  /// `false` pour simuler un joueur qui refuse les notifications.
  final bool granted;

  /// Nombre de demandes de permission.
  int permissionRequests = 0;

  /// Les notifications affichées, de la plus ancienne à la plus récente.
  final List<({String title, String body})> shown = [];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<void> show({required String title, required String body}) async {
    shown.add((title: title, body: body));
  }
}
