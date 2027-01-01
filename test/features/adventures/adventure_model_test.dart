import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/adventures/data/models/adventure_model.dart';
import 'package:kenz/features/adventures/domain/entities/adventure.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';
import 'package:kenz/features/adventures/domain/entities/step_type.dart';

void main() {
  /// Le vrai fichier livré avec l'application.
  Map<String, dynamic> readAssetJson() {
    final text = File('assets/data/adventures.json').readAsStringSync();
    return jsonDecode(text) as Map<String, dynamic>;
  }

  group('AdventureModel.fromJson sur l’aventure Sbeitla', () {
    late Adventure sbeitla;

    setUp(() => sbeitla = AdventureModel.listFromJson(readAssetJson()).first);

    test('lit les champs principaux', () {
      expect(sbeitla.id, 'sbeitla');
      expect(sbeitla.title, 'Le secret de Sufetula');
      expect(sbeitla.city, 'Sbeitla');
      expect(sbeitla.difficulty, Difficulty.medium);
      expect(sbeitla.durationMinutes, 150);
      expect(sbeitla.location, (lat: 35.2403, lon: 9.1197));
      expect(sbeitla.coordsVerified, isFalse);
    });

    test('lit les 14 étapes dans l’ordre, une par type de défi', () {
      expect(sbeitla.stepCount, 14);
      expect(
        [for (final s in sbeitla.steps) s.order],
        [for (var i = 1; i <= 14; i++) i],
      );
      expect(sbeitla.steps.first.type, StepType.qr);
      expect(sbeitla.steps.last.type, StepType.code);
    });

    test('lit les champs propres à chaque défi', () {
      final qr = sbeitla.steps[0];
      expect(qr.challenge, const QrChallenge(qrCode: 'KENZ-SBEITLA-01'));
      expect(qr.fallbackQuestion?.answers, ['sufetula']);

      final compass = sbeitla.steps[1].challenge;
      expect(compass, isA<CompassChallenge>());
      if (compass is CompassChallenge) {
        expect(compass.targetHeading, 0);
        expect(compass.tolerance, 20);
        expect(compass.holdSeconds, 3);
      }

      final imageTap = sbeitla.steps[7].challenge;
      expect(
        imageTap,
        const ImageTapChallenge(
          image: 'images/sbeitla/capitole.jpg',
          targetX: 0.5,
          targetY: 0.45,
          radius: 0.15,
        ),
      );
    });
  });

  test('le fichier contient Sbeitla puis Sfax', () {
    final adventures = AdventureModel.listFromJson(readAssetJson());

    expect([for (final a in adventures) a.id], ['sbeitla', 'sfax']);
    final sfax = adventures.last;
    expect(sfax.title, 'Le secret de Taparura');
    expect(sfax.difficulty, Difficulty.easy);
    expect(sfax.stepCount, 9);
    expect(sfax.secretCode, 'TAPARURA');
    // La ville et le gouvernorat ont le même nom : on l'écrit une fois.
    expect(sfax.place, 'Sfax');
    expect(adventures.first.place, 'Sbeitla · Kasserine');
  });

  // Ces règles valent pour toutes les aventures du fichier.
  for (final adventure in AdventureModel.listFromJson(readAssetJson())) {
    group('Règles de contenu : ${adventure.title}', () {
      test('les lettres gagnées forment le code secret', () {
        final letters = [
          for (final step in adventure.steps) ?step.letter,
        ].join();
        expect(letters, adventure.secretCode);
        expect(adventure.letterCount, 8);
      });

      test('les étapes se suivent et la dernière ouvre le trésor', () {
        expect(
          [for (final step in adventure.steps) step.order],
          [for (var i = 1; i <= adventure.stepCount; i++) i],
        );
        final last = adventure.steps.last.challenge;
        expect(last, isA<CodeChallenge>());
        if (last is CodeChallenge) {
          expect(last.accepts(adventure.secretCode), isTrue);
        }
      });

      test('chaque photo existe dans assets/ et cite son auteur', () {
        expect(adventure.imageCredit, isNotNull);
        expect(File('assets/${adventure.image}').existsSync(), isTrue);
        expect(adventure.photoCount, adventure.stepCount);
        for (final step in adventure.steps) {
          final photo = step.photo;
          expect(photo, isNotNull, reason: 'étape ${step.order}');
          expect(File('assets/$photo').existsSync(), isTrue, reason: photo);
          expect(step.photoCredit, isNotNull, reason: photo);
        }
        // Images des défis puzzle et « toucher l'image ».
        for (final step in adventure.steps) {
          final image = switch (step.challenge) {
            PuzzleChallenge(:final image) => image,
            ImageTapChallenge(:final image) => image,
            _ => null,
          };
          if (image != null) {
            expect(File('assets/$image').existsSync(), isTrue, reason: image);
          }
        }
      });

      test('règle 7 : chaque étape a une question si le lieu est fermé', () {
        for (final step in adventure.steps) {
          final fallback = step.fallbackQuestion;
          expect(fallback, isNotNull, reason: 'étape ${step.order}');
          expect(fallback?.answers, isNotEmpty, reason: 'étape ${step.order}');
        }
      });
    });
  }

  group('AdventureModel.fromJson refuse un JSON invalide', () {
    test('un champ manquant lance une FormatException', () {
      final json = readAssetJson();
      final adventure =
          (json['adventures'] as List).first as Map<String, dynamic>;
      adventure.remove('title');
      expect(
        () => AdventureModel.listFromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('un type de défi inconnu lance une FormatException', () {
      final json = readAssetJson();
      final adventure =
          (json['adventures'] as List).first as Map<String, dynamic>;
      final step = (adventure['steps'] as List).first as Map<String, dynamic>;
      step['type'] = 'teleportation';
      expect(
        () => AdventureModel.listFromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
