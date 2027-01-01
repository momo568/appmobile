import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/notification_service.dart';
import 'package:kenz/core/services/shake_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/adventures/domain/entities/adventure_step.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/game/domain/nearby_alert.dart';
import 'package:kenz/features/game/domain/progress.dart';
import 'package:kenz/features/game/domain/step_state.dart';
import 'package:kenz/features/game/presentation/cubit/game_cubit.dart';
import 'package:kenz/features/game/presentation/cubit/game_state.dart';

import '../../helpers/adventure_fixtures.dart';
import '../../helpers/in_memory_progress_repository.dart';

void main() {
  final startedAt = DateTime(2026, 12, 12, 9);
  final adventure = buildAdventure();
  final museum = adventure.steps[0].location;
  final forum = adventure.steps[1].location;
  final start = Progress.start(adventureId: 'sbeitla', startedAt: startedAt);

  late FakeAdventureRepository adventures;
  late InMemoryProgressRepository progress;
  late FakeLocationService location;
  late FakeCompassService compass;
  late FakeVibrationService vibration;
  late FakeShakeService shake;
  late FakeNotificationService notifications;

  setUp(() {
    adventures = FakeAdventureRepository();
    progress = InMemoryProgressRepository();
    location = FakeLocationService();
    compass = FakeCompassService();
    vibration = FakeVibrationService();
    shake = FakeShakeService();
    notifications = FakeNotificationService();
  });

  tearDown(() async {
    await location.dispose();
    await compass.dispose();
    await shake.dispose();
  });

  GameCubit buildCubit({bool vibrationsEnabled = true}) {
    return GameCubit(
      adventures: adventures,
      progress: progress,
      location: location,
      compass: compass,
      vibration: vibration,
      shake: shake,
      notifications: notifications,
      vibrationsEnabled: vibrationsEnabled,
      clock: () => startedAt,
    );
  }

  /// Un point à [meters] mètres au nord de [target].
  LatLon near(LatLon target, double meters) =>
      GeoUtils.destination(target, 0, meters);

  /// Laisse passer les positions envoyées par le faux GPS.
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  /// Le joueur cherche l'étape [index] avec la progression [saved].
  GameNavigating navigating(
    int index, {
    Progress? saved,
    StepState stepState = const StepLocked(),
  }) {
    return GameNavigating(
      adventure: adventure,
      progress: saved ?? start,
      step: adventure.steps[index],
      stepState: stepState,
    );
  }

  GameChallenge challenge({Progress? saved, int attempt = 1}) {
    return GameChallenge(
      adventure: adventure,
      progress: saved ?? start,
      step: adventure.steps[0],
      attempt: attempt,
    );
  }

  group('GameCubit : démarrage', () {
    blocTest<GameCubit, GameState>(
      'commence l’aventure à la première étape et la sauvegarde',
      build: buildCubit,
      act: (cubit) => cubit.start('sbeitla'),
      expect: () => [navigating(0)],
      verify: (_) => expect(progress.saved['sbeitla'], start),
    );

    blocTest<GameCubit, GameState>(
      'règle 8 : reprend l’aventure sauvegardée à la bonne étape',
      setUp: () => progress = InMemoryProgressRepository(
        start.solve(adventure.steps[0]),
      ),
      build: buildCubit,
      act: (cubit) => cubit.start('sbeitla'),
      expect: () => [navigating(1, saved: start.solve(adventure.steps[0]))],
    );

    blocTest<GameCubit, GameState>(
      'aventure inconnue : message d’erreur',
      build: buildCubit,
      act: (cubit) => cubit.start('carthage'),
      expect: () => [const GameError("Cette aventure n'existe pas.")],
    );

    blocTest<GameCubit, GameState>(
      'GPS refusé : message clair qui propose le mode démo',
      setUp: () =>
          location = FakeLocationService(access: LocationAccess.denied),
      build: buildCubit,
      act: (cubit) => cubit.start('sbeitla'),
      expect: () => [
        isA<GameError>().having(
          (error) => error.message,
          'message',
          contains('mode démo'),
        ),
      ],
    );
  });

  group('GameCubit : règles 1 et 2 (déblocage)', () {
    blocTest<GameCubit, GameState>(
      'à 29 m du lieu, l’étape est débloquée',
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        location.moveTo(near(museum, 29));
        await flush();
      },
      skip: 1,
      expect: () => [
        isA<GameNavigating>()
            .having((s) => s.stepState, 'stepState', isA<StepUnlocked>())
            .having((s) => s.distance, 'distance', closeTo(29, 0.5)),
      ],
    );

    blocTest<GameCubit, GameState>(
      'à 31 m, l’étape reste verrouillée',
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        location.moveTo(near(museum, 31));
        await flush();
      },
      skip: 1,
      expect: () => [
        isA<GameNavigating>().having(
          (s) => s.stepState,
          'stepState',
          isA<StepNearby>(),
        ),
      ],
    );

    blocTest<GameCubit, GameState>(
      'une position précise à 50 m près est ignorée',
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        location.moveTo(near(museum, 5), accuracy: 50);
        await flush();
      },
      expect: () => [navigating(0)],
    );

    blocTest<GameCubit, GameState>(
      'les étapes se font dans l’ordre : être au lieu de l’étape 2 ne '
      'débloque pas l’étape 1',
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        location.moveTo(forum);
        await flush();
      },
      skip: 1,
      expect: () => [
        isA<GameNavigating>()
            .having((s) => s.step.order, 'étape', 1)
            .having((s) => s.stepState, 'stepState', isA<StepLocked>()),
      ],
    );
  });

  group('GameCubit : défi, indices et fin de partie', () {
    blocTest<GameCubit, GameState>(
      '« Relever le défi » ouvre le défi quand l’étape est débloquée',
      build: buildCubit,
      seed: () => navigating(0, stepState: const StepUnlocked(distance: 10)),
      act: (cubit) => cubit.openChallenge(),
      expect: () => [challenge()],
    );

    blocTest<GameCubit, GameState>(
      'le défi reste fermé tant que l’étape est verrouillée',
      build: buildCubit,
      seed: () => navigating(0, stepState: const StepNearby(distance: 40)),
      act: (cubit) => cubit.openChallenge(),
      expect: () => <GameState>[],
    );

    blocTest<GameCubit, GameState>(
      'défi réussi : « Lieu découvert ! », 100 points et la lettre',
      build: buildCubit,
      seed: challenge,
      act: (cubit) => cubit.challengeSolved(),
      expect: () => [
        GameStepDiscovered(
          adventure: adventure,
          progress: start.solve(adventure.steps[0]),
          step: adventure.steps[0],
          attempt: 1,
          pointsEarned: 100,
          hintsUsed: 0,
        ),
      ],
      verify: (_) {
        expect(progress.saved['sbeitla']?.letters, ['S']);
        expect(vibration.successes, 1);
      },
    );

    blocTest<GameCubit, GameState>(
      'un indice est révélé, dans la limite des indices de l’étape',
      build: buildCubit,
      seed: () => navigating(0),
      act: (cubit) async {
        await cubit.useHint();
        await cubit.useHint(); // l’étape 1 n’a qu’un indice
      },
      expect: () => [
        isA<GameNavigating>()
            .having((s) => s.revealedHints, 'indices', ['Près de l’entrée.'])
            .having((s) => s.hintsLeft, 'restants', 0),
      ],
    );

    blocTest<GameCubit, GameState>(
      'un défi réussi avec un indice rapporte 80 points',
      build: buildCubit,
      seed: () => challenge(saved: start.withHint()),
      act: (cubit) => cubit.challengeSolved(),
      expect: () => [
        isA<GameStepDiscovered>()
            .having((s) => s.pointsEarned, 'points', 80)
            .having((s) => s.progress.score, 'score', 80),
      ],
    );

    blocTest<GameCubit, GameState>(
      '« Continuer » passe à l’étape suivante',
      build: buildCubit,
      seed: () => GameStepDiscovered(
        adventure: adventure,
        progress: start.solve(adventure.steps[0]),
        step: adventure.steps[0],
        attempt: 1,
        pointsEarned: 100,
        hintsUsed: 0,
      ),
      act: (cubit) => cubit.continueAfterDiscovery(),
      expect: () => [navigating(1, saved: start.solve(adventure.steps[0]))],
    );

    blocTest<GameCubit, GameState>(
      'après la dernière étape : résultat complet et progression effacée',
      setUp: () => progress = InMemoryProgressRepository(start),
      build: buildCubit,
      seed: () => GameStepDiscovered(
        adventure: adventure,
        progress: start.solve(adventure.steps[0]).solve(adventure.steps[1]),
        step: adventure.steps[1],
        attempt: 1,
        pointsEarned: 100,
        hintsUsed: 0,
      ),
      act: (cubit) => cubit.continueAfterDiscovery(),
      expect: () => [
        isA<GameFinished>()
            .having((s) => s.result.score, 'score', 200)
            .having((s) => s.result.code, 'code', 'SU')
            .having((s) => s.result.allStepsSolved, 'certificat', isTrue),
      ],
      verify: (_) => expect(progress.saved['sbeitla'], isNull),
    );
  });

  group('GameCubit : règle 4 (secouer pour un indice)', () {
    blocTest<GameCubit, GameState>(
      'secouer pendant la recherche révèle un indice',
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        shake.shake();
        await flush();
      },
      expect: () => [
        navigating(0),
        isA<GameNavigating>()
            .having((s) => s.revealedHints, 'indices', ['Près de l’entrée.'])
            .having((s) => s.progress.hintsUsed, 'utilisés', 1),
      ],
      verify: (_) => expect(progress.saved['sbeitla']?.hintsUsed, 1),
    );

    blocTest<GameCubit, GameState>(
      'secouer quand il ne reste plus d’indice ne change rien',
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        shake.shake();
        await flush();
        shake.shake(); // l’étape 1 n’a qu’un indice
        await flush();
      },
      skip: 1,
      expect: () => [
        isA<GameNavigating>().having((s) => s.hintsLeft, 'restants', 0),
      ],
    );

    test('secouer pendant le défi ne coûte aucun point', () async {
      // Arrange : préparer (joueur sur le lieu, défi ouvert)
      final cubit = buildCubit();
      await cubit.start('sbeitla');
      location.moveTo(near(museum, 10));
      await flush();
      cubit.openChallenge();

      // Act : agir, une seule action
      shake.shake();
      await flush();

      // Assert : vérifier
      expect(
        cubit.state,
        isA<GameChallenge>().having((s) => s.progress.hintsUsed, 'indices', 0),
      );
      await cubit.close();
    });
  });

  group('GameCubit : règle 5 (attente de 30 s)', () {
    test('après une erreur, il faut attendre 30 s avant de réessayer', () {
      fakeAsync((async) {
        // Arrange : préparer (joueur sur le lieu, défi ouvert)
        final cubit = buildCubit();
        cubit.start('sbeitla');
        async.flushMicrotasks();
        location.moveTo(near(museum, 10));
        async.flushMicrotasks();
        cubit.openChallenge();

        // Act : agir, une seule action
        cubit.challengeFailed();

        // Assert : vérifier
        expect(
          cubit.state,
          isA<GameCooldown>().having((s) => s.secondsLeft, 'secondes', 30),
        );
        async.elapse(const Duration(seconds: 29));
        expect(
          cubit.state,
          isA<GameCooldown>().having((s) => s.secondsLeft, 'secondes', 1),
        );
        async.elapse(const Duration(seconds: 1));
        expect(
          cubit.state,
          isA<GameChallenge>().having((s) => s.attempt, 'essai', 2),
        );
        cubit.close();
      });
    });

    test('pendant l’attente, réussir le défi est impossible', () {
      fakeAsync((async) {
        final cubit = buildCubit();
        cubit.start('sbeitla');
        async.flushMicrotasks();
        location.moveTo(near(museum, 10));
        async.flushMicrotasks();
        cubit.openChallenge();
        cubit.challengeFailed();

        cubit.challengeSolved();
        async.flushMicrotasks();

        expect(cubit.state, isA<GameCooldown>());
        cubit.close();
      });
    });

    test('l’heure de fin de l’attente est sauvegardée', () async {
      // Arrange : préparer (joueur sur le lieu, défi ouvert)
      final cubit = buildCubit();
      await cubit.start('sbeitla');
      location.moveTo(near(museum, 10));
      await flush();
      cubit.openChallenge();

      // Act : agir, une seule action
      await cubit.challengeFailed();

      // Assert : vérifier
      expect(
        progress.saved['sbeitla']?.retryAt,
        startedAt.add(const Duration(seconds: 30)),
      );
      await cubit.close();
    });

    test('rouvrir l’appli ne permet pas de réessayer tout de suite', () async {
      // Arrange : préparer (erreur 10 s avant la fermeture de l’appli)
      progress = InMemoryProgressRepository(
        start.waitUntil(startedAt.add(const Duration(seconds: 20))),
      );
      final cubit = buildCubit();
      await cubit.start('sbeitla');
      location.moveTo(near(museum, 10));
      await flush();

      // Act : agir, une seule action
      cubit.openChallenge();

      // Assert : vérifier
      expect(
        cubit.state,
        isA<GameCooldown>().having((s) => s.secondsLeft, 'secondes', 20),
      );
      await cubit.close();
    });

    test('une attente déjà finie laisse relever le défi', () async {
      // Arrange : préparer
      progress = InMemoryProgressRepository(start.waitUntil(startedAt));
      final cubit = buildCubit();
      await cubit.start('sbeitla');
      location.moveTo(near(museum, 10));
      await flush();

      // Act : agir, une seule action
      cubit.openChallenge();

      // Assert : vérifier
      expect(cubit.state, isA<GameChallenge>());
      await cubit.close();
    });
  });

  group('GameCubit : règle 14 (notification à moins de 50 m)', () {
    test('la permission est demandée au démarrage', () async {
      // Arrange : préparer
      final cubit = buildCubit();
      addTearDown(cubit.close);

      // Act : agir, une seule action
      await cubit.start('sbeitla');

      // Assert : vérifier
      expect(notifications.permissionRequests, 1);
    });

    test('GPS refusé : on ne demande pas les notifications', () async {
      // Arrange : préparer
      location = FakeLocationService(access: LocationAccess.denied);
      final cubit = buildCubit();
      addTearDown(cubit.close);

      // Act : agir, une seule action
      await cubit.start('sbeitla');

      // Assert : vérifier
      expect(notifications.permissionRequests, 0);
    });

    test('à 40 m de l’étape : une notification, sans le nom du lieu', () async {
      // Arrange : préparer
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.start('sbeitla');

      // Act : agir, une seule action
      location.moveTo(near(museum, 40));
      await flush();

      // Assert : vérifier
      expect(notifications.shown, hasLength(1));
      expect(notifications.shown.single.title, NearbyAlert.title);
      expect(notifications.shown.single.body, isNot(contains('Musée')));
    });

    test('à 120 m : pas encore de notification', () async {
      // Arrange : préparer
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.start('sbeitla');

      // Act : agir, une seule action
      location.moveTo(near(museum, 120));
      await flush();

      // Assert : vérifier
      expect(notifications.shown, isEmpty);
    });

    test('une seule notification pour la même étape', () async {
      // Arrange : préparer (déjà prévenu à 45 m)
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.start('sbeitla');
      location.moveTo(near(museum, 45));
      await flush();

      // Act : agir, une seule action
      location.moveTo(near(museum, 35));
      await flush();

      // Assert : vérifier
      expect(notifications.shown, hasLength(1));
    });

    test('l’étape suivante a droit à sa notification', () async {
      // Arrange : préparer (étape 1 annoncée puis réussie)
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.start('sbeitla');
      location.moveTo(near(museum, 40));
      await flush();
      location.moveTo(near(museum, 10));
      await flush();
      cubit.openChallenge();
      await cubit.challengeSolved();
      await cubit.continueAfterDiscovery();

      // Act : agir, une seule action
      location.moveTo(near(forum, 40));
      await flush();

      // Assert : vérifier
      expect(notifications.shown, hasLength(2));
    });

    test(
      'notifications refusées : rien n’est envoyé et l’état le dit',
      () async {
        // Arrange : préparer (le joueur refuse)
        notifications = FakeNotificationService(granted: false);
        final cubit = buildCubit();
        addTearDown(cubit.close);
        await cubit.start('sbeitla');

        // Act : agir, une seule action
        location.moveTo(near(museum, 40));
        await flush();

        // Assert : vérifier
        expect(notifications.shown, isEmpty);
        expect(
          cubit.state,
          isA<GameNavigating>().having(
            (s) => s.notificationsAllowed,
            'notifications',
            isFalse,
          ),
        );
      },
    );
  });

  group('GameCubit : règle 13 (vibrations chaud / froid)', () {
    /// Nombre de vibrations en 10 s, le joueur étant à [meters] m du lieu.
    int pulsesAt(double meters, {bool vibrationsEnabled = true}) {
      var pulses = 0;
      fakeAsync((async) {
        final cubit = buildCubit(vibrationsEnabled: vibrationsEnabled);
        cubit.start('sbeitla');
        async.flushMicrotasks();
        location.moveTo(near(museum, meters));
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 10));
        pulses = vibration.pulses;
        cubit.close();
      });
      return pulses;
    }

    test('plus de 200 m : aucune vibration', () {
      expect(pulsesAt(250), 0);
    });

    test('plus on est près, plus les vibrations sont rapprochées', () {
      final warm = pulsesAt(150);
      vibration.pulses = 0;
      final hot = pulsesAt(60);

      expect(warm, greaterThan(0));
      expect(hot, greaterThan(warm));
    });

    test('réglage « Vibrations » désactivé : aucune vibration', () {
      expect(pulsesAt(60, vibrationsEnabled: false), 0);
    });
  });

  group('GameCubit : type gps et question de secours (règle 7)', () {
    const fallback = FallbackQuestion(
      question: 'Ancien nom de Sbeitla ?',
      answers: ['sufetula'],
    );

    void useSteps(List<Challenge> challenges) {
      adventures = FakeAdventureRepository(
        adventures: [
          buildAdventure(
            steps: [
              for (final (index, challenge) in challenges.indexed)
                AdventureStep(
                  order: index + 1,
                  name: 'Lieu ${index + 1}',
                  location: museum,
                  riddle: 'Énigme ${index + 1}',
                  hints: const [],
                  challenge: challenge,
                  fallbackQuestion: fallback,
                ),
            ],
          ),
        ],
      );
    }

    blocTest<GameCubit, GameState>(
      'type gps : arriver à moins de 30 m suffit à réussir l’étape',
      setUp: () => useSteps([const GpsChallenge()]),
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        location.moveTo(near(museum, 10));
        await flush();
      },
      skip: 1,
      expect: () => [
        isA<GameStepDiscovered>().having((s) => s.pointsEarned, 'points', 100),
      ],
    );

    blocTest<GameCubit, GameState>(
      'lieu fermé : la bonne réponse de secours remplace le QR code',
      setUp: () => useSteps([const QrChallenge(qrCode: 'KENZ-01')]),
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        await cubit.answerFallback('Sufetula');
      },
      skip: 1,
      expect: () => [isA<GameStepDiscovered>()],
    );

    blocTest<GameCubit, GameState>(
      'lieu fermé : pour un quiz, la réponse de secours ouvre le défi',
      setUp: () => useSteps([
        const QuizChallenge(choices: ['A', 'B'], answerIndex: 0),
      ]),
      build: buildCubit,
      act: (cubit) async {
        await cubit.start('sbeitla');
        await cubit.answerFallback('sufetula');
      },
      skip: 1,
      expect: () => [isA<GameChallenge>()],
    );

    test('une mauvaise réponse de secours ne change rien', () async {
      useSteps([const QrChallenge(qrCode: 'KENZ-01')]);
      final cubit = buildCubit();
      await cubit.start('sbeitla');

      final accepted = await cubit.answerFallback('Carthage');

      expect(accepted, isFalse);
      expect(cubit.state, isA<GameNavigating>());
      await cubit.close();
    });
  });

  test('écran fermé pendant le démarrage : aucune erreur', () async {
    // Arrange : préparer
    final cubit = buildCubit();
    final starting = cubit.start('sbeitla');

    // Act : agir, une seule action
    await cubit.close();

    // Assert : vérifier
    await expectLater(starting, completes);
  });
}
