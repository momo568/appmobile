import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/l10n/app_language.dart';
import 'package:kenz/features/adventures/data/datasources/adventure_local_data_source.dart';
import 'package:kenz/features/adventures/data/datasources/adventure_remote_data_source.dart';
import 'package:kenz/features/adventures/data/models/adventure_model.dart';
import 'package:kenz/features/adventures/data/repositories/adventure_repository_impl.dart';
import 'package:kenz/features/adventures/domain/entities/challenge.dart';

/// Le vrai fichier livré avec l'application.
Map<String, dynamic> readAssetJson() {
  final text = File('assets/data/adventures.json').readAsStringSync();
  return jsonDecode(text) as Map<String, dynamic>;
}

List<AdventureModel> readAsset() =>
    AdventureModel.listFromJson(readAssetJson());

class _AssetSource
    implements AdventureRemoteDataSource, AdventureLocalDataSource {
  _AssetSource({this.translatedOnline = true});

  /// `false` : l'API n'a pas encore les traductions (ancien fichier).
  final bool translatedOnline;
  int calls = 0;

  @override
  Future<List<AdventureModel>> fetchAdventures() async {
    calls++;
    if (translatedOnline) return readAsset();
    final json = readAssetJson();
    for (final adventure in json['adventures'] as List<dynamic>) {
      (adventure as Map<String, dynamic>).remove('translations');
    }
    return AdventureModel.listFromJson(json);
  }

  @override
  Future<List<AdventureModel>> loadAdventures() async => readAsset();
}

void main() {
  final adventures = readAsset();

  // Chaque langue du menu, sauf le français, doit être dans le fichier.
  for (final french in adventures) {
    for (final language in AppLanguage.values) {
      if (language == AppLanguage.french) continue;

      test('${french.title} · ${language.label} : autres textes', () {
        final translated = french.translations[language.code];
        if (translated == null) fail('traduction absente');

        expect(translated.id, french.id);
        expect(translated.title, isNot(french.title));
        expect(translated.secretCode, french.secretCode);
        expect(translated.steps, hasLength(french.steps.length));
        for (var i = 0; i < french.steps.length; i++) {
          final step = translated.steps[i];
          final original = french.steps[i];
          // Ce qui ne change pas : le lieu, la lettre et le type de défi.
          expect(step.location, original.location);
          expect(step.letter, original.letter);
          expect(step.challenge.type, original.challenge.type);
          expect(step.hints, hasLength(original.hints.length));
          // Ce qui change : l'énigme et la question de secours.
          expect(step.riddle, isNot(original.riddle));
          expect(
            step.fallbackQuestion?.question,
            isNot(original.fallbackQuestion?.question),
          );
        }
      });
    }
  }

  test('en arabe, la réponse arabe et la réponse française marchent', () {
    final steps = adventures.first.translations['ar']?.steps ?? const [];
    final forts = steps[10].challenge;

    expect(forts, isA<TextChallenge>());
    if (forts is! TextChallenge) return;
    expect(forts.accepts('البيزنطية'), isTrue);
    expect(forts.accepts('byzantin'), isTrue);
    expect(forts.accepts('روماني'), isFalse);
  });

  test('à Sfax, le métier se dit dans la langue choisie ou en français', () {
    final sfax = adventures.last;
    for (final (code, answer) in [
      ('ar', 'حدّاد'),
      ('tn', 'الحدّاد'),
      ('en', 'blacksmith'),
    ]) {
      final challenge = sfax.translations[code]?.steps[5].challenge;
      expect(challenge, isA<VoiceChallenge>(), reason: code);
      if (challenge is! VoiceChallenge) continue;
      expect(challenge.accepts(answer), isTrue, reason: code);
      expect(challenge.accepts('forgeron'), isTrue, reason: code);
    }
  });

  test('le repository répond dans la langue des réglages', () async {
    var language = AppLanguage.french;
    final source = _AssetSource();
    final repository = AdventureRepositoryImpl(
      source,
      source,
      language: () => language,
    );

    final first = await repository.getAdventureById('sbeitla');
    language = AppLanguage.english;
    final second = await repository.getAdventureById('sbeitla');

    expect(first?.title, 'Le secret de Sufetula');
    expect(second?.title, 'The Secret of Sufetula');
    // Un seul téléchargement : la traduction est dans le même fichier.
    expect(source.calls, 1);
  });

  test('API pas encore traduite : on prend la traduction locale', () async {
    final source = _AssetSource(translatedOnline: false);
    final repository = AdventureRepositoryImpl(
      source,
      source,
      language: () => AppLanguage.tunisian,
    );

    final catalog = await repository.getAdventures();

    expect(catalog.isOffline, isFalse);
    expect(
      [for (final adventure in catalog.adventures) adventure.title],
      ['سرّ سفيطلة', 'سرّ تبرورة'],
    );
  });
}
