import 'package:torch_light/torch_light.dart';

/// Résultat d'une demande d'allumage de la lampe torche.
enum TorchResult {
  /// La lampe est allumée.
  on,

  /// Pas de flash sur ce téléphone.
  unavailable,

  /// Le flash est déjà pris (ex. par l'appareil photo).
  busy,
}

/// Lampe torche (flash de l'appareil photo).
///
/// Les widgets n'appellent jamais `torch_light` directement : ils passent
/// par cette interface. Dans les tests, on la remplace par
/// [FakeTorchService].
abstract interface class TorchService {
  Future<TorchResult> turnOn();

  Future<void> turnOff();
}

/// Vraie lampe, avec le package `torch_light`.
class DeviceTorchService implements TorchService {
  @override
  Future<TorchResult> turnOn() async {
    try {
      if (!await TorchLight.isTorchAvailable()) return TorchResult.unavailable;
      await TorchLight.enableTorch();
      return TorchResult.on;
    } on EnableTorchExistentUserException {
      return TorchResult.busy;
    } on Exception {
      return TorchResult.unavailable;
    }
  }

  @override
  Future<void> turnOff() async {
    try {
      await TorchLight.disableTorch();
    } on Exception {
      // Déjà éteinte ou indisponible : rien à faire.
    }
  }
}

/// Fausse lampe : répond toujours [result], sans matériel.
class FakeTorchService implements TorchService {
  FakeTorchService({this.result = TorchResult.on});

  final TorchResult result;
  bool isOn = false;

  @override
  Future<TorchResult> turnOn() async {
    isOn = result == TorchResult.on;
    return result;
  }

  @override
  Future<void> turnOff() async => isOn = false;
}
