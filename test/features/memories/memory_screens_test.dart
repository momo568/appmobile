import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kenz/core/services/audio_note_service.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/features/adventures/domain/entities/adventure.dart';
import 'package:kenz/features/memories/domain/memory.dart';
import 'package:kenz/features/memories/domain/solved_steps_reader.dart';
import 'package:kenz/features/memories/presentation/memories_cubit.dart';
import 'package:kenz/features/memories/presentation/photo_picker.dart';
import 'package:kenz/features/memories/presentation/screens/memories_screen.dart';
import 'package:kenz/features/memories/presentation/screens/memory_detail_screen.dart';
import 'package:kenz/features/memories/presentation/screens/new_memory_screen.dart';
import 'package:kenz/features/memories/presentation/solved_steps_cubit.dart';

import '../../helpers/adventure_fixtures.dart';
import '../../helpers/in_memory_memory_repository.dart';
import '../../helpers/in_memory_progress_repository.dart';
import '../../helpers/in_memory_result_repository.dart';
import '../../helpers/profile_fixtures.dart';

/// Fait défiler le formulaire jusqu'au bouton « Enregistrer ».
/// (Les champs de texte ont leur propre défilement : on vise la liste.)
Future<void> scrollToSave(WidgetTester tester) => tester.scrollUntilVisible(
  find.text('Enregistrer le souvenir'),
  200,
  scrollable: find.byType(Scrollable).first,
);

void main() {
  final capitole = Memory(
    id: 'm1',
    createdAt: DateTime(2026, 12, 10),
    title: 'Le Capitole',
    note: 'Trois temples côte à côte.',
    position: (lat: 35.2403, lon: 9.1197),
    stepName: 'Le Capitole',
  );

  /// Les 3 écrans des souvenirs dans un petit routeur, avec un vrai
  /// MemoriesCubit et un faux dépôt en mémoire.
  Future<MemoriesCubit> pumpMemories(
    WidgetTester tester, {
    List<Memory> memories = const [],
    String initialLocation = '/map',
    PickPhoto? pickPhoto,
    AudioNoteService? audio,
    InMemoryResultRepository? results,
    LocationService? location,
    List<Adventure>? adventures,
  }) async {
    // Taille d'un téléphone (360 × 800 dp).
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final cubit = MemoriesCubit(InMemoryMemoryRepository(memories));
    await cubit.load();
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/map', builder: (_, _) => const MemoriesScreen()),
        GoRoute(
          path: '/memory/new',
          builder: (_, _) => NewMemoryScreen(
            pickPhoto: pickPhoto ?? (_) async => null,
            audio: audio ?? FakeAudioNoteService(),
            location: location,
          ),
        ),
        GoRoute(
          path: '/memory/:id',
          builder: (_, state) => MemoryDetailScreen(
            memoryId: state.pathParameters['id'] ?? '',
            audio: audio ?? FakeAudioNoteService(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    // Étapes réussies : aucune partie, sauf si le test en donne.
    final steps = SolvedStepsCubit(
      SolvedStepsReader(
        adventures: FakeAdventureRepository(adventures: adventures),
        progress: InMemoryProgressRepository(),
        results: results ?? InMemoryResultRepository(),
      ),
    );
    addTearDown(steps.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: steps),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('liste vide : message, puis ajout d’une note', (tester) async {
    // Arrange
    final cubit = await pumpMemories(tester);
    expect(find.text('Aucun souvenir pour l’instant'), findsOneWidget);

    // Act : « Nouveau souvenir », une note, « Enregistrer ».
    await tester.tap(find.text('Nouveau souvenir'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Note'),
      'Le forum au coucher du soleil',
    );
    await tester.pump();
    await scrollToSave(tester);
    await tester.tap(find.text('Enregistrer le souvenir'));
    await tester.pumpAndSettle();

    // Assert : retour à la liste, avec le souvenir.
    expect(find.text('Souvenir enregistré'), findsOneWidget);
    // Sans position, il n'est pas sur la carte : il est dans la liste.
    expect(
      find.text('1 souvenir sans position : il est dans la liste.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('^Souvenir, ')), findsOneWidget);
    expect((await cubit.find('m1'))?.note, 'Le forum au coucher du soleil');
  });

  testWidgets('règle 11 : « Enregistrer » désactivé sans photo ni note', (
    tester,
  ) async {
    // Arrange
    await pumpMemories(tester, initialLocation: '/memory/new');

    // Act : seulement un titre.
    await tester.enterText(
      find.widgetWithText(TextField, 'Titre (facultatif)'),
      'Sans contenu',
    );
    await tester.pump();
    await scrollToSave(tester);

    // Assert
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Enregistrer le souvenir'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Ajoute au moins une photo, une note ou un audio.'),
      findsOneWidget,
    );
  });

  testWidgets('une photo suffit pour enregistrer', (tester) async {
    // Arrange : le faux appareil photo renvoie un chemin.
    ImageSource? asked;
    await pumpMemories(
      tester,
      initialLocation: '/memory/new',
      pickPhoto: (source) async {
        asked = source;
        return 'photo.jpg';
      },
    );

    // Act
    await tester.tap(find.text('Prendre une photo'));
    await tester.pumpAndSettle();

    // Assert
    expect(asked, ImageSource.camera);
    expect(find.text('Reprendre'), findsOneWidget);
    expect(
      find.text('Ajoute au moins une photo, une note ou un audio.'),
      findsNothing,
    );
  });

  testWidgets('toucher un repère de la carte ouvre le souvenir', (
    tester,
  ) async {
    // Arrange : l'onglet s'ouvre sur la carte.
    await pumpMemories(tester, memories: [capitole]);

    // Act
    await tester.tap(find.bySemanticsLabel('Souvenir : Le Capitole'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Trois temples côte à côte.'), findsOneWidget);
    expect(find.text('10 déc. 2026'), findsOneWidget);
    expect(find.text('35.2403, 9.1197'), findsOneWidget);
  });

  testWidgets('supprimer demande une confirmation', (tester) async {
    // Arrange
    final cubit = await pumpMemories(tester, memories: [capitole]);
    // Cette fois, on passe par la liste.
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('^Le Capitole')));
    await tester.pumpAndSettle();

    // Act : « Supprimer », puis « Annuler ».
    await tester.ensureVisible(find.text('Supprimer ce souvenir'));
    await tester.tap(find.text('Supprimer ce souvenir'));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer ce souvenir ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    // Assert : toujours là. Puis on confirme pour de bon.
    expect(find.text('Trois temples côte à côte.'), findsOneWidget);
    await tester.tap(find.text('Supprimer ce souvenir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun souvenir pour l’instant'), findsOneWidget);
    expect(await cubit.find('m1'), isNull);
  });

  testWidgets('souvenir inconnu → « Souvenir introuvable »', (tester) async {
    // Arrange + Act
    await pumpMemories(
      tester,
      memories: [capitole],
      initialLocation: '/memory/absent',
    );

    // Assert
    expect(find.text('Souvenir introuvable'), findsOneWidget);
  });

  testWidgets('une note vocale suffit, et se réécoute', (tester) async {
    // Arrange
    final audio = FakeAudioNoteService();
    await pumpMemories(tester, initialLocation: '/memory/new', audio: audio);

    // Act : enregistrer 3 s, arrêter, puis écouter.
    await tester.ensureVisible(find.text('Enregistrer une note vocale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer une note vocale'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('Enregistrement… 3 s'), findsOneWidget);
    await tester.tap(find.text('Arrêter'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Écouter la note vocale'));
    await tester.pump();

    // Assert : la règle 11 est respectée avec le seul audio.
    expect(find.text('Note vocale enregistrée'), findsOneWidget);
    expect(audio.playing, 'note_test.m4a');
    expect(
      find.text('Ajoute au moins une photo, une note ou un audio.'),
      findsNothing,
    );
  });

  testWidgets('micro refusé : message clair', (tester) async {
    // Arrange
    await pumpMemories(
      tester,
      initialLocation: '/memory/new',
      audio: FakeAudioNoteService(granted: false),
    );

    // Act
    await tester.ensureVisible(find.text('Enregistrer une note vocale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer une note vocale'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('Micro refusé'), findsOneWidget);
  });

  testWidgets('le détail lit la note vocale', (tester) async {
    // Arrange
    final audio = FakeAudioNoteService();
    final withAudio = Memory(
      id: 'a1',
      createdAt: DateTime(2026, 12, 11),
      audioPath: 'theatre.m4a',
      stepName: 'Le théâtre',
    );
    await pumpMemories(
      tester,
      memories: [withAudio],
      initialLocation: '/memory/a1',
      audio: audio,
    );

    // Act : écouter, puis la lecture se termine.
    await tester.tap(find.text('Écouter la note vocale'));
    await tester.pump();
    expect(audio.playing, 'theatre.m4a');
    expect(find.text('Arrêter'), findsOneWidget);
    audio.finishPlaying();
    await tester.pump();

    // Assert : le bouton revient à « Écouter ».
    expect(find.text('Écouter la note vocale'), findsOneWidget);
  });

  testWidgets(
    'sans souvenir mais avec une étape réussie : la carte s’affiche',
    (tester) async {
      // Arrange : une aventure terminée (étape 1 « Musée » réussie).
      final results = InMemoryResultRepository();
      await results.save(result(solvedSteps: 1, totalSteps: 2));

      // Act : l'onglet Carte s'ouvre et relit les étapes.
      await pumpMemories(tester, results: results);

      // Assert : le drapeau de l'étape, pas le message « Aucun souvenir ».
      expect(
        find.bySemanticsLabel('Étape réussie : Musée, Le secret de Sufetula'),
        findsOneWidget,
      );
      expect(find.text('Aucun souvenir pour l’instant'), findsNothing);
    },
  );

  testWidgets('deux aventures jouées : des pastilles pour changer de ville', (
    tester,
  ) async {
    // Arrange : une étape réussie à Sbeitla et une à Sfax.
    final results = InMemoryResultRepository();
    await results.save(result(solvedSteps: 1, totalSteps: 2));
    await results.save(
      result(adventureId: 'sfax', solvedSteps: 1, totalSteps: 2),
    );
    await pumpMemories(
      tester,
      results: results,
      adventures: [
        buildAdventure(),
        buildAdventure(id: 'sfax', city: 'Sfax', governorate: 'Sfax'),
      ],
    );
    ChoiceChip chip(String label) => tester.widget<ChoiceChip>(
      find.ancestor(of: find.text(label), matching: find.byType(ChoiceChip)),
    );
    expect(chip('Toutes').selected, isTrue);

    // Act
    await tester.tap(find.text('Sbeitla'));
    await tester.pumpAndSettle();

    // Assert
    expect(chip('Sbeitla').selected, isTrue);
    expect(chip('Toutes').selected, isFalse);
    expect(chip('Sfax').selected, isFalse);
  });

  testWidgets('une seule aventure jouée : pas de pastilles', (tester) async {
    final results = InMemoryResultRepository();
    await results.save(result(solvedSteps: 1, totalSteps: 2));

    await pumpMemories(tester, results: results);

    expect(find.byType(ChoiceChip), findsNothing);
  });

  group('position du souvenir', () {
    const forum = (lat: 35.2398, lon: 9.1199);

    testWidgets('« Ajouter ma position » place le souvenir sur la carte', (
      tester,
    ) async {
      // Arrange
      final cubit = await pumpMemories(
        tester,
        initialLocation: '/memory/new',
        location: FakeLocationService(start: forum),
      );
      expect(
        find.text('Pas de position : le souvenir ne sera pas sur la carte.'),
        findsOneWidget,
      );

      // Act : la position, une note, « Enregistrer ».
      await tester.enterText(find.widgetWithText(TextField, 'Note'), 'Ici');
      await tester.ensureVisible(find.text('Ajouter ma position'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajouter ma position'));
      await tester.pumpAndSettle();

      // Assert : coordonnées affichées, puis enregistrées.
      expect(find.text('Position : 35.2398, 9.1199'), findsOneWidget);
      expect(find.text('Retirer la position'), findsOneWidget);
      await scrollToSave(tester);
      await tester.tap(find.text('Enregistrer le souvenir'));
      await tester.pumpAndSettle();
      expect((await cubit.find('m1'))?.position, forum);
    });

    testWidgets('position refusée : message clair, souvenir sans position', (
      tester,
    ) async {
      // Arrange
      await pumpMemories(
        tester,
        initialLocation: '/memory/new',
        location: FakeLocationService(
          start: forum,
          access: LocationAccess.denied,
        ),
      );

      // Act
      await tester.ensureVisible(find.text('Ajouter ma position'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajouter ma position'));
      await tester.pumpAndSettle();

      // Assert : le bouton reste là pour réessayer.
      expect(
        find.text(
          'Position refusée : le souvenir sera enregistré sans position.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ajouter ma position'), findsOneWidget);
    });

    testWidgets('« Retirer la position » enlève la position de l’étape', (
      tester,
    ) async {
      // Arrange : souvenir pré-rempli par une étape (avec position).
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => MemoriesCubit(InMemoryMemoryRepository()),
          child: MaterialApp(
            home: NewMemoryScreen(
              initial: const MemoryDraft.atStep(
                adventureId: 'sbeitla',
                stepName: 'Le Capitole',
                position: (lat: 35.2403, lon: 9.1197),
              ),
              pickPhoto: (_) async => null,
              audio: FakeAudioNoteService(),
            ),
          ),
        ),
      );
      expect(find.text('Position : 35.2403, 9.1197'), findsOneWidget);

      // Act
      await tester.ensureVisible(find.text('Retirer la position'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retirer la position'));
      await tester.pump();

      // Assert
      expect(
        find.text('Pas de position : le souvenir ne sera pas sur la carte.'),
        findsOneWidget,
      );
      expect(find.text('Ajouter ma position'), findsOneWidget);
    });
  });
}
