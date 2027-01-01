import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/notification_service.dart';
import 'package:kenz/core/services/shake_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/core/utils/geo_utils.dart';
import 'package:kenz/features/adventures/domain/repositories/adventure_repository.dart';
import 'package:kenz/features/game/domain/progress.dart';
import 'package:kenz/features/game/domain/progress_repository.dart';
import 'package:kenz/features/game/presentation/screens/game_screen.dart';
import 'package:kenz/features/settings/domain/setting_switch.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';

import '../../helpers/adventure_fixtures.dart';
import '../../helpers/in_memory_progress_repository.dart';
import '../../helpers/in_memory_settings_repository.dart';

void main() {
  group('GameScreen', () {
    final adventure = buildAdventure();
    final museum = adventure.steps.first.location;
    final forum = adventure.steps.last.location;
    late FakeLocationService location;
    late FakeCompassService compass;
    late FakeShakeService shake;
    late FakeNotificationService notification;

    setUp(() {
      location = FakeLocationService();
      compass = FakeCompassService();
      shake = FakeShakeService();
      notification = FakeNotificationService();
    });

    tearDown(() async {
      await location.dispose();
      await compass.dispose();
      await shake.dispose();
    });

    /// L'écran de jeu, ouvert depuis une liste (pour tester le retour).
    Widget buildGame({bool demoMode = false, Progress? saved}) {
      final router = GoRouter(
        initialLocation: '/adventures',
        routes: [
          GoRoute(
            path: '/adventures',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () => context.push('/play/sbeitla'),
                child: const Text('Jouer'),
              ),
            ),
          ),
          GoRoute(
            path: '/play/:id',
            builder: (context, state) =>
                GamePage(adventureId: state.pathParameters['id'] ?? ''),
          ),
        ],
      );
      return MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AdventureRepository>.value(
            value: FakeAdventureRepository(),
          ),
          RepositoryProvider<ProgressRepository>.value(
            value: InMemoryProgressRepository(saved),
          ),
          RepositoryProvider.value(
            value: GameSensors(
              location: location,
              compass: compass,
              vibration: FakeVibrationService(),
              shake: shake,
              notification: notification,
            ),
          ),
        ],
        child: BlocProvider(
          create: (_) => SettingsCubit(
            InMemorySettingsRepository(ThemePreference.system, {
              SettingSwitch.demoMode: demoMode,
            }),
          ),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
    }

    /// Ouvre le jeu depuis la liste.
    Future<void> openGame(
      WidgetTester tester, {
      bool demoMode = false,
      Progress? saved,
    }) async {
      await tester.pumpWidget(buildGame(demoMode: demoMode, saved: saved));
      await tester.tap(find.text('Jouer'));
      await tester.pumpAndSettle();
    }

    testWidgets('affiche l’énigme et la distance du lieu', (tester) async {
      // Arrange : préparer
      await openGame(tester);

      // Act : agir, une seule action
      location.moveTo(GeoUtils.destination(museum, 0, 120));
      await tester.pumpAndSettle();

      // Assert : vérifier
      expect(find.text('ÉNIGME'), findsOneWidget);
      expect(find.text('120 m'), findsOneWidget);
      expect(find.text('Cap au sud'), findsOneWidget);
    });

    testWidgets('règle 4 : secouer le téléphone affiche un indice', (
      tester,
    ) async {
      // Arrange : préparer
      await openGame(tester);
      location.moveTo(GeoUtils.destination(museum, 0, 120));
      await tester.pumpAndSettle();
      expect(find.textContaining('Secoue le téléphone'), findsOneWidget);

      // Act : agir, une seule action
      shake.shake();
      await tester.pumpAndSettle();

      // Assert : vérifier
      expect(find.text('Indice 1 : Près de l’entrée.'), findsOneWidget);
      // L'étape n'avait qu'un indice : l'astuce disparaît.
      expect(find.textContaining('Secoue le téléphone'), findsNothing);
    });

    testWidgets(
      'règle 14 : à 40 m du lieu, le téléphone envoie une notification',
      (tester) async {
        // Arrange : préparer
        await openGame(tester);

        // Act : agir, une seule action
        location.moveTo(GeoUtils.destination(museum, 0, 40));
        await tester.pumpAndSettle();

        // Assert : vérifier
        expect(notification.shown, hasLength(1));
      },
    );

    testWidgets('règle 14 : notifications refusées, un message clair', (
      tester,
    ) async {
      // Arrange : préparer (le joueur refuse les notifications)
      notification = FakeNotificationService(granted: false);

      // Act : agir, une seule action
      await openGame(tester);

      // Assert : vérifier
      expect(find.textContaining('Notifications refusées'), findsOneWidget);
    });

    testWidgets('loin du lieu, le défi est verrouillé', (tester) async {
      await openGame(tester);

      location.moveTo(GeoUtils.destination(museum, 0, 120));
      await tester.pumpAndSettle();

      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Défi à 30 m'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('à moins de 30 m, « Relever le défi » ouvre le défi', (
      tester,
    ) async {
      // Arrange : préparer
      await openGame(tester);
      location.moveTo(GeoUtils.destination(museum, 0, 10));
      await tester.pumpAndSettle();

      // Act : agir, une seule action
      await tester.tap(find.text('Relever le défi'));
      await tester.pumpAndSettle();

      // Assert : vérifier
      expect(find.text("Défi de l'étape 1"), findsOneWidget);
      // Le nom du lieu donnerait la réponse : il reste caché.
      expect(find.text('Musée'), findsNothing);
      expect(find.text('Lieu mystère'), findsOneWidget);
    });

    testWidgets('« Indice » révèle l’indice de l’étape', (tester) async {
      await openGame(tester);

      await tester.tap(find.text('Indice · 1'));
      await tester.pump();

      expect(find.text('Indice 1 : Près de l’entrée.'), findsOneWidget);
      expect(find.text('Indice · 0'), findsOneWidget);
    });

    testWidgets('« Indice » marche aussi pendant le défi', (tester) async {
      // Arrange : préparer
      await openGame(tester);
      location.moveTo(GeoUtils.destination(museum, 0, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Relever le défi'));
      await tester.pumpAndSettle();
      // Le joueur a commencé à répondre : il tape le code à la main.
      await tester.tap(find.text('Taper le code à la main'));
      await tester.pumpAndSettle();

      // Act : agir, une seule action
      await tester.tap(find.text('Indice · 1'));
      await tester.pumpAndSettle();

      // Assert : l'indice est affiché et le défi n'a pas recommencé.
      expect(find.text('Indice 1 : Près de l’entrée.'), findsOneWidget);
      expect(find.text('Indice · 1'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('règle 9 : le bouton retour demande une confirmation', (
      tester,
    ) async {
      await openGame(tester);

      // Act : le bouton retour d'Android.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text("Quitter l'aventure ?"), findsOneWidget);
    });

    testWidgets('confirmer « Quitter » revient à la liste', (tester) async {
      await openGame(tester);
      await tester.tap(find.byTooltip("Quitter l'aventure"));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quitter'));
      await tester.pumpAndSettle();

      expect(find.text('Jouer'), findsOneWidget);
    });

    testWidgets('mode démo : « Avancer de 40 m » rapproche du lieu', (
      tester,
    ) async {
      // Arrange : le faux GPS part à 250 m du lieu.
      await openGame(tester, demoMode: true);
      expect(find.text('250 m'), findsOneWidget);

      // Act : agir, une seule action
      await tester.tap(find.text('Avancer de 40 m'));
      await tester.pumpAndSettle();

      // Assert : vérifier
      expect(find.text('210 m'), findsOneWidget);
    });

    testWidgets('règle 5 : après une erreur, le défi revient au bout de 30 s', (
      tester,
    ) async {
      // Arrange : étape 2 (quiz A / B, bonne réponse A), joueur au forum.
      final atStep2 = Progress.start(
        adventureId: 'sbeitla',
        startedAt: DateTime(2026, 12, 12),
      ).solve(adventure.steps.first);
      await openGame(tester, saved: atStep2);
      location.moveTo(forum);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Relever le défi'));
      await tester.pumpAndSettle();

      // Act : mauvaise réponse.
      // « B » apparaît deux fois (pastille et texte du choix).
      await tester.tap(find.text('B').last);
      await tester.pump();

      // Assert : 30 s d'attente, puis un nouvel essai.
      expect(
        find.text('Mauvaise réponse. Réessaie dans 30 s.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 30));
      expect(find.textContaining('Réessaie dans'), findsNothing);
    });

    testWidgets('la barre du jeu propose la lampe torche (bonus)', (
      tester,
    ) async {
      await openGame(tester);
      location.moveTo(GeoUtils.destination(museum, 0, 120));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Allumer la lampe torche'), findsOneWidget);
    });
  });
}
