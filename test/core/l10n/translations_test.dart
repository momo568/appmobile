import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/l10n/app_language.dart';
import 'package:kenz/core/l10n/strings_ar.dart';
import 'package:kenz/core/l10n/strings_en.dart';
import 'package:kenz/core/l10n/strings_tn.dart';
import 'package:kenz/core/l10n/translations.dart';

void main() {
  const french = Translations(AppLanguage.french);
  const english = Translations(AppLanguage.english);
  const arabic = Translations(AppLanguage.arabic);
  const tunisian = Translations(AppLanguage.tunisian);

  group('Translations.tr', () {
    test('traduit un texte dans chaque langue', () {
      expect(french.tr('Réglages'), 'Réglages');
      expect(english.tr('Réglages'), 'Settings');
      expect(arabic.tr('Réglages'), 'الإعدادات');
      expect(tunisian.tr('Valider'), 'أكّد');
    });

    test('remplace les valeurs entre accolades', () {
      const values = {'n': 3, 'total': 14};

      expect(french.tr('Étape {n} sur {total}', values), 'Étape 3 sur 14');
      expect(english.tr('Étape {n} sur {total}', values), 'Step 3 of 14');
      expect(arabic.tr('Étape {n} sur {total}', values), 'المرحلة 3 من 14');
    });

    test('texte sans traduction : on garde le français', () {
      expect(english.tr('Texte inconnu'), 'Texte inconnu');
    });
  });

  group('Translations.count', () {
    String steps(Translations translations, int n) =>
        translations.count(n, 'étape', 'étapes');

    test('français : singulier jusqu’à 1', () {
      expect(steps(french, 0), '0 étape');
      expect(steps(french, 1), '1 étape');
      expect(steps(french, 14), '14 étapes');
    });

    test('anglais : singulier pour 1 seulement', () {
      expect(steps(english, 0), '0 steps');
      expect(steps(english, 1), '1 step');
      expect(steps(english, 14), '14 steps');
    });

    test('arabe : pluriel de 2 à 10, singulier à partir de 11', () {
      expect(steps(arabic, 3), '3 مراحل');
      expect(steps(arabic, 14), '14 مرحلة');
    });
  });

  test('dates et durées : mois et unités traduits', () {
    final date = DateTime(2026, 12, 10);
    const duration = Duration(hours: 2, minutes: 12);

    expect(french.date(date), '10 déc. 2026');
    expect(english.date(date), '10 Dec 2026');
    expect(tunisian.date(date), '10 ديسمبر 2026');
    expect(french.duration(duration), '2 h 12');
    expect(arabic.duration(duration), '2 س 12');
    expect(french.words('1,3 km'), '1,3 km');
    expect(english.words('1,3 km'), '1.3 km');
  });

  group('les trois dictionnaires', () {
    /// `{n}`, `{total}`… : les valeurs attendues dans un texte.
    Set<String?> placeholders(String text) => {
      for (final match in RegExp(r'\{\w+\}').allMatches(text)) match.group(0),
    };

    for (final (name, strings) in [
      ('anglais', stringsEn),
      ('arabe', stringsAr),
      ('tunisien', stringsTn),
    ]) {
      test('$name : mêmes clés et mêmes valeurs que le français', () {
        expect(strings.keys.toSet(), stringsEn.keys.toSet());
        for (final MapEntry(:key, :value) in strings.entries) {
          expect(value.trim(), isNotEmpty, reason: key);
          expect(placeholders(value), placeholders(key), reason: key);
        }
      });
    }
  });
}
