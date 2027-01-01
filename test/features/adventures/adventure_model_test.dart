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

    test('les lettres gagnées forment le code secret', () {
      final letters = [for (final step in sbeitla.steps) ?step.letter].join();
      expect(letters, sbeitla.secretCode);
      expect(sbeitla.letterCount, 8);
    });

    test('chaque photo du JSON existe dans assets/ et cite son auteur', () {
      expect(sbeitla.imageCredit, isNotNull);
      expect(File('assets/${sbeitla.image}').existsSync(), isTrue);
      expect(sbeitla.photoCount, sbeitla.stepCount);
      for (final step in sbeitla.steps) {
        final photo = step.photo;
        expect(photo, isNotNull, reason: 'étape ${step.order}');
        expect(File('assets/$photo').existsSync(), isTrue, reason: photo);
        expect(step.photoCredit, isNotNull, reason: photo);
      }
      // Images des défis puzzle et « toucher l'image ».
      for (final challenge in sbeitla.steps.map((step) => step.challenge)) {
        final image = switch (challenge) {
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
      for (final step in sbeitla.steps) {
        final fallback = step.fallbackQuestion;
        expect(fallback, isNotNull, reason: 'étape ${step.order}');
        expect(fallback?.answers, isNotEmpty, reason: 'étape ${step.order}');
      }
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
