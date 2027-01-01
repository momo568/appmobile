import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../utils/geo_utils.dart';

/// Une position GPS et sa précision en mètres (record Dart).
///
/// Une précision de 12 m veut dire : « tu es quelque part dans un cercle
/// de 12 m autour de ce point ».
typedef LocationFix = ({LatLon position, double accuracy});

/// Réponse à la demande d'accès à la position.
enum LocationAccess { granted, denied, deniedForever, serviceDisabled }

/// Contrat du service de localisation.
///
/// Le GameCubit ne connaît que ce contrat, jamais le package `geolocator` :
/// dans les tests et en mode démo, on lui donne [FakeLocationService].
abstract interface class LocationService {
  /// Demande la permission au moment où elle sert (au début d'une partie).
  Future<LocationAccess> requestAccess();

  /// Les positions successives du téléphone.
  Stream<LocationFix> positions();

  /// Dernière position connue du téléphone, même ancienne (`null` s'il n'en
  /// a aucune). Jamais pour le jeu : seulement quand « à peu près ici »
  /// suffit, par exemple pour chercher des sites à 10 km.
  Future<LocationFix?> lastKnown();
}

/// Vraie localisation, avec le GPS du téléphone (package `geolocator`).
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Affiche la fenêtre « Autoriser Kenz à accéder à la position ? ».
      permission = await Geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine => LocationAccess.denied,
    };
  }

  @override
  Stream<LocationFix> positions() {
    return Geolocator.getPositionStream(
      // Précision maximale ; une nouvelle position tous les 2 m parcourus.
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 2,
      ),
    ).map(_toFix);
  }

  @override
  Future<LocationFix?> lastKnown() async {
    final position = await Geolocator.getLastKnownPosition();
    return position == null ? null : _toFix(position);
  }

  /// `Position` du package → notre record, pour que le reste de
  /// l'application ne dépende pas de `geolocator`.
  static LocationFix _toFix(Position position) => (
    position: (lat: position.latitude, lon: position.longitude),
    accuracy: position.accuracy,
  );
}

/// Faux GPS : pour les tests et le **mode démo** de la soutenance.
///
/// On le déplace à la main : [moveTo] pour se téléporter, [moveTowards]
/// pour le bouton « Avancer de 40 m ».
class FakeLocationService implements LocationService {
  FakeLocationService({
    LatLon? start,
    this.accuracy = 5,
    this.access = LocationAccess.granted,
    this.last,
  }) : _position = start;

  /// Sans position de départ, le faux GPS part à cette distance (en mètres)
  /// au sud de la première cible.
  static const double startDistance = 250;

  /// Précision annoncée pour chaque position (5 m : un bon GPS).
  final double accuracy;

  /// Réponse donnée à [requestAccess] (pour tester un refus).
  final LocationAccess access;

  /// Réponse donnée à [lastKnown].
  final LocationFix? last;

  /// Un flux par abonné : chaque abonné reçoit toutes les positions,
  /// même celles envoyées juste après son abonnement.
  final List<StreamController<LocationFix>> _listeners = [];
  LatLon? _position;

  /// Position actuelle, `null` tant que le faux GPS n'a pas bougé.
  LatLon? get position => _position;

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Stream<LocationFix> positions() {
    late final StreamController<LocationFix> controller;
    controller = StreamController<LocationFix>(
      onListen: () {
        // Donne d'abord la position actuelle, puis chaque déplacement.
        final current = _position;
        if (current != null) {
          controller.add((position: current, accuracy: accuracy));
        }
        _listeners.add(controller);
      },
      onCancel: () => _listeners.remove(controller),
    );
    return controller.stream;
  }

  @override
  Future<LocationFix?> lastKnown() async => last;

  /// Place le faux GPS sur [position] (précision donnée, ou celle par défaut).
  void moveTo(LatLon position, {double? accuracy}) {
    _position = position;
    final fix = (position: position, accuracy: accuracy ?? this.accuracy);
    for (final listener in [..._listeners]) {
      listener.add(fix);
    }
  }

  /// Avance de [meters] mètres vers [target].
  void moveTowards(LatLon target, double meters) {
    final from = _position ?? GeoUtils.destination(target, 180, startDistance);
    moveTo(GeoUtils.moveTowards(from, target, meters));
  }

  /// Ferme les flux de positions.
  Future<void> dispose() async {
    for (final listener in [..._listeners]) {
      await listener.close();
    }
  }
}
