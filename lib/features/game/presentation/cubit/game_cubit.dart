import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/compass_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/shake_service.dart';
import '../../../../core/services/vibration_service.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../core/utils/score_calculator.dart';
import '../../../adventures/domain/entities/adventure.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../../adventures/domain/repositories/adventure_repository.dart';
import '../../domain/heat.dart';
import '../../domain/nearby_alert.dart';
import '../../domain/progress.dart';
import '../../domain/progress_repository.dart';
import '../../domain/step_state.dart';
import 'game_state.dart';

/// ViewModel de l'écran de jeu (MVVM).
///
/// Il reçoit les positions GPS et la boussole par des **interfaces**
/// de service (jamais les packages directement) : dans les tests et en
/// mode démo, on lui donne de fausses versions.
class GameCubit extends Cubit<GameState> {
  GameCubit({
    required this.adventures,
    required ProgressRepository progress,
    required this.location,
    required this.compass,
    required this.vibration,
    this.shake = const NoShakeService(),
    this.notifications = const NoNotificationService(),
    this.vibrationsEnabled = true,
    this.translate = _french,
    DateTime Function()? clock,
  }) : _progressRepository = progress,
       _clock = clock ?? DateTime.now,
       super(const GameLoading());

  /// Attente après une mauvaise réponse (règle 5).
  static const Duration cooldown = Duration(seconds: 30);

  /// Réglage « Vibrations » : sans lui, pas de jeu chaud / froid.
  final bool vibrationsEnabled;

  /// Traduit les textes de la notification, affichée hors de l'application
  /// (les écrans traduisent eux-mêmes leurs textes).
  final String Function(String french) translate;

  static String _french(String text) => text;

  /// Le repository des aventures et les capteurs (interfaces de service).
  final AdventureRepository adventures;
  final LocationService location;
  final CompassService compass;
  final VibrationService vibration;

  /// Secouer le téléphone donne un indice (règle 4).
  final ShakeService shake;

  /// Notification quand l'étape est à moins de 50 m (règle 14).
  final NotificationService notifications;

  final ProgressRepository _progressRepository;
  final DateTime Function() _clock;

  StreamSubscription<LocationFix>? _positions;
  StreamSubscription<double>? _headings;
  StreamSubscription<void>? _shakes;
  Timer? _heatTimer;
  Heat? _heat;
  Timer? _cooldownTimer;

  /// Dernière position assez précise, gardée pour l'étape suivante.
  LocationFix? _lastFix;

  /// Règle 14 : se souvient de l'étape déjà annoncée par notification.
  NearbyAlert _nearbyAlert = NearbyAlert();
  bool _notificationsAllowed = true;

  /// Démarre (ou reprend) l'aventure [adventureId].
  Future<void> start(String adventureId) async {
    if (state is! GameLoading) emit(const GameLoading());
    await _stopSensors();
    // `isClosed` : le joueur a quitté l'écran pendant l'attente. Un Cubit
    // fermé ne doit plus rien émettre (même contrôle après chaque `await`).
    if (isClosed) return;

    final Adventure? adventure;
    try {
      adventure = await adventures.getAdventureById(adventureId);
    } on Object {
      if (isClosed) return;
      emit(const GameError("Impossible de charger l'aventure."));
      return;
    }
    if (isClosed) return;
    if (adventure == null || adventure.steps.isEmpty) {
      emit(const GameError("Cette aventure n'existe pas."));
      return;
    }

    // Règle 8 : on reprend la partie sauvegardée, sinon on en commence une.
    final saved = _progressRepository.load(adventureId);
    if (saved != null && saved.isFinished(adventure)) {
      await _finish(adventure, saved);
      return;
    }
    final progress =
        saved ?? Progress.start(adventureId: adventureId, startedAt: _clock());
    await _progressRepository.save(progress);

    // La permission est demandée au moment où elle sert.
    final access = await location.requestAccess();
    if (isClosed) return;
    if (access != LocationAccess.granted) {
      emit(GameError(_accessMessage(access)));
      return;
    }
    // Règle 14 : permission des notifications, demandée après celle du
    // GPS (Android n'affiche qu'une demande à la fois). Un refus
    // n'arrête pas le jeu : l'écran et les vibrations guident déjà.
    _notificationsAllowed = await notifications.requestPermission();
    if (isClosed) return;
    _nearbyAlert = NearbyAlert();

    emit(
      GameNavigating(
        adventure: adventure,
        progress: progress,
        step: adventure.steps[progress.currentStepIndex],
        notificationsAllowed: _notificationsAllowed,
      ),
    );
    // Une erreur d'un capteur (GPS coupé, pas de boussole) ne doit pas
    // arrêter le jeu : on garde la dernière mesure et on attend la suivante.
    _positions = location.positions().listen(_onFix, onError: _ignore);
    _headings = compass.headings().listen(_onHeading, onError: _ignore);
    _shakes = shake.shakes().listen((_) => _onShake(), onError: _ignore);
  }

  /// « Relever le défi » : possible seulement sur le lieu (moins de 30 m).
  void openChallenge() {
    final current = state;
    if (current is! GameNavigating || current.stepState is! StepUnlocked) {
      return;
    }
    _setHeat(null);
    _openChallenge(current);
  }

  /// Le widget du défi a appelé `onSolved`.
  Future<void> challengeSolved() async {
    final current = state;
    if (current is GameChallenge) await _solveStep(current, current.attempt);
  }

  /// Le widget du défi a appelé `onFailed` : 30 secondes d'attente.
  ///
  /// L'heure de fin de l'attente est sauvegardée : fermer et rouvrir
  /// l'application ne permet pas de réessayer tout de suite.
  Future<void> challengeFailed() async {
    final current = state;
    if (current is! GameChallenge) return;
    final progress = current.progress.waitUntil(_clock().add(cooldown));
    _startCooldown(
      GameChallenge(
        adventure: current.adventure,
        progress: progress,
        step: current.step,
        attempt: current.attempt,
      ),
      cooldown.inSeconds,
    );
    await _progressRepository.save(progress);
  }

  /// Bouton « Indice » : révèle l'indice suivant (−20 points sur l'étape).
  Future<void> useHint() async {
    final current = state;
    if (current is! GameInProgress || current.hintsLeft == 0) return;
    final progress = current.progress.withHint();
    if (current is GameNavigating) {
      emit(current.copyWith(progress: progress));
    } else if (current is GameChallenge) {
      emit(current.copyWith(progress: progress));
    } else {
      return;
    }
    await _progressRepository.save(progress);
  }

  /// Question de secours si le lieu est fermé (règle 7).
  ///
  /// Une bonne réponse remplace l'arrivée GPS ; pour un défi `gps` ou `qr`,
  /// elle valide aussi l'étape. Renvoie `false` si la réponse est fausse.
  Future<bool> answerFallback(String answer) async {
    final current = state;
    if (current is! GameNavigating) return false;
    final question = current.step.fallbackQuestion;
    if (question == null || !question.accepts(answer)) return false;

    _setHeat(null);
    final challenge = current.step.challenge;
    if (challenge is GpsChallenge || challenge is QrChallenge) {
      await _solveStep(current, 1);
    } else {
      _openChallenge(current);
    }
    return true;
  }

  /// « Continuer » après « Lieu découvert ! » : étape suivante, ou trésor.
  Future<void> continueAfterDiscovery() async {
    final current = state;
    if (current is! GameStepDiscovered) return;
    if (current.isLastStep) {
      await _finish(current.adventure, current.progress);
      return;
    }
    final next = GameNavigating(
      adventure: current.adventure,
      progress: current.progress,
      step: current.adventure.steps[current.progress.currentStepIndex],
      notificationsAllowed: _notificationsAllowed,
    );
    emit(next);
    // Le joueur est peut-être déjà près de l'étape suivante.
    final fix = _lastFix;
    if (fix != null) await _navigate(next, fix);
  }

  // ---------------------------------------------------------------------

  /// Ouvre le défi, ou l'attente si une erreur est encore « punie »
  /// (par exemple après avoir fermé et rouvert l'application).
  void _openChallenge(GameNavigating current) {
    final challenge = GameChallenge(
      adventure: current.adventure,
      progress: current.progress,
      step: current.step,
      attempt: 1,
    );
    final wait = current.progress.secondsBeforeRetry(_clock());
    if (wait > 0) {
      _startCooldown(challenge, wait);
    } else {
      emit(challenge);
    }
  }

  /// Compte à rebours de [seconds] secondes, puis nouvel essai du défi.
  void _startCooldown(GameChallenge challenge, int seconds) {
    var secondsLeft = seconds;
    GameCooldown cooldownState() => GameCooldown(
      adventure: challenge.adventure,
      progress: challenge.progress,
      step: challenge.step,
      attempt: challenge.attempt,
      secondsLeft: secondsLeft,
    );

    emit(cooldownState());
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) return timer.cancel();
      secondsLeft--;
      if (secondsLeft > 0) {
        emit(cooldownState());
        return;
      }
      // Fin de l'attente : nouvel essai, avec un défi tout neuf.
      timer.cancel();
      emit(
        GameChallenge(
          adventure: challenge.adventure,
          progress: challenge.progress,
          step: challenge.step,
          attempt: challenge.attempt + 1,
        ),
      );
    });
  }

  /// Le joueur a secoué le téléphone : un indice, s'il en reste.
  ///
  /// Seulement pendant la recherche du lieu : pendant un défi, on bouge
  /// le téléphone (boussole, photo) et un indice partirait par erreur.
  /// Le bouton « Indice » reste disponible dans le défi.
  void _onShake() {
    final current = state;
    if (isClosed || current is! GameNavigating || current.hintsLeft == 0) {
      return;
    }
    if (vibrationsEnabled) unawaited(vibration.pulse());
    unawaited(useHint());
  }

  Future<void> _onFix(LocationFix fix) async {
    // Règle 1 : une position trop imprécise est ignorée.
    if (isClosed || fix.accuracy > StepRules.maxAccuracy) return;
    _lastFix = fix;
    final current = state;
    if (current is GameNavigating) await _navigate(current, fix);
  }

  static void _ignore(Object error) {}

  void _onHeading(double heading) {
    final current = state;
    if (isClosed || current is! GameNavigating) return;
    // On ignore les petits mouvements, pour ne pas reconstruire l'écran
    // des dizaines de fois par seconde.
    final previous = current.heading;
    if (previous != null && (heading - previous).abs() < 2) return;
    emit(current.copyWith(heading: heading));
  }

  /// Met à jour la distance, le cap et la chaleur pour la position [fix].
  Future<void> _navigate(GameNavigating current, LocationFix fix) async {
    final step = current.step;
    final stepState = StepRules.evaluate(fix, step.location);
    if (stepState == null) return;

    final justArrived =
        stepState is StepUnlocked && current.stepState is! StepUnlocked;
    if (justArrived && vibrationsEnabled) unawaited(vibration.success());

    // Type `gps` : l'arrivée à moins de 30 m suffit.
    if (stepState is StepUnlocked && step.challenge is GpsChallenge) {
      _setHeat(null);
      await _solveStep(current, 1);
      return;
    }
    _notifyIfNear(current, stepState);

    emit(
      current.copyWith(
        stepState: stepState,
        bearing: GeoUtils.bearingDegrees(fix.position, step.location),
      ),
    );
    final navigating = state;
    if (navigating is GameNavigating) _setHeat(navigating.heat);
  }

  /// Règle 14 : notification quand l'étape est à moins de 50 m,
  /// une seule fois par étape.
  void _notifyIfNear(GameNavigating current, StepState stepState) {
    if (!_notificationsAllowed) return;
    final notify = _nearbyAlert.shouldNotify(
      stepIndex: current.progress.currentStepIndex,
      state: stepState,
    );
    if (notify) {
      unawaited(
        notifications.show(
          title: translate(NearbyAlert.title),
          body: translate(NearbyAlert.body),
        ),
      );
    }
  }

  /// L'étape est réussie : points, lettre, sauvegarde, « Lieu découvert ! ».
  Future<void> _solveStep(GameInProgress current, int attempt) async {
    final hintsUsed = current.progress.hintsUsed;
    final progress = current.progress.solve(current.step);
    emit(
      GameStepDiscovered(
        adventure: current.adventure,
        progress: progress,
        step: current.step,
        attempt: attempt,
        pointsEarned: ScoreCalculator.stepPoints(hintsUsed: hintsUsed),
        hintsUsed: hintsUsed,
      ),
    );
    if (vibrationsEnabled) unawaited(vibration.success());
    await _progressRepository.save(progress);
  }

  /// Fin de l'aventure : résultat, progression effacée, capteurs arrêtés.
  Future<void> _finish(Adventure adventure, Progress progress) async {
    await _stopSensors();
    // Écran fermé : la progression reste sauvegardée, le trésor s'ouvrira
    // à la prochaine visite.
    if (isClosed) return;
    emit(GameFinished(progress.toResult(adventure, finishedAt: _clock())));
    await _progressRepository.clear(adventure.id);
  }

  /// Change le rythme des vibrations « chaud / froid » (règle 13).
  void _setHeat(Heat? heat) {
    if (heat == _heat) return;
    _heat = heat;
    _heatTimer?.cancel();
    _heatTimer = null;
    final interval = heat?.pulseInterval;
    if (interval == null || !vibrationsEnabled) return;
    _heatTimer = Timer.periodic(interval, (_) => vibration.pulse());
  }

  Future<void> _stopSensors() async {
    _setHeat(null);
    _cooldownTimer?.cancel();
    await _positions?.cancel();
    await _headings?.cancel();
    await _shakes?.cancel();
    _positions = null;
    _headings = null;
    _shakes = null;
  }

  static String _accessMessage(LocationAccess access) {
    return switch (access) {
      LocationAccess.serviceDisabled =>
        'Le GPS du téléphone est éteint. Allume la localisation, '
            'puis réessaie.',
      LocationAccess.deniedForever =>
        'La localisation est bloquée pour Kenz. Autorise-la dans les '
            'réglages du téléphone, ou active le mode démo.',
      LocationAccess.denied || LocationAccess.granted =>
        'Kenz a besoin de ta position pour te guider jusqu’aux lieux. '
            'Autorise la localisation, ou active le mode démo dans les '
            'réglages.',
    };
  }

  @override
  Future<void> close() async {
    await _stopSensors();
    return super.close();
  }
}
