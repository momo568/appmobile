import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../utils/french_format.dart';
import 'app_language.dart';
import 'strings_ar.dart';
import 'strings_en.dart';
import 'strings_tn.dart';

/// Les textes de l'interface dans une langue.
///
/// Le texte français sert de clé : `tr('Réglages')` donne « Settings » en
/// anglais. S'il manque une traduction, on affiche le français : l'écran
/// n'est jamais vide.
class Translations {
  const Translations(this.language);

  final AppLanguage language;

  /// `null` en français : les clés sont déjà les bons textes.
  Map<String, String>? get _strings => switch (language) {
    AppLanguage.french => null,
    AppLanguage.arabic => stringsAr,
    AppLanguage.tunisian => stringsTn,
    AppLanguage.english => stringsEn,
  };

  /// Traduit [french], puis remplace `{nom}` par la valeur `values['nom']`.
  String tr(String french, [Map<String, Object> values = const {}]) {
    var text = _strings?[french] ?? french;
    for (final MapEntry(:key, :value) in values.entries) {
      text = text.replaceAll('{$key}', '$value');
    }
    return text;
  }

  /// « 1 étape », « 14 étapes », « 14 مرحلة ».
  String count(int n, String singular, String plural) =>
      '$n ${noun(n, singular, plural)}';

  /// Le nom seul, au singulier ou au pluriel selon [n].
  ///
  /// En arabe, le nom revient au singulier à partir de 11 :
  /// « 3 مراحل », mais « 14 مرحلة ».
  String noun(int n, String singular, String plural) {
    final usesSingular = switch (language) {
      AppLanguage.french => n <= 1,
      AppLanguage.english => n == 1,
      AppLanguage.arabic || AppLanguage.tunisian => n == 1 || n > 10,
    };
    return tr(usesSingular ? singular : plural);
  }

  /// « 10 déc. 2026 » : le jour, le mois traduit, l'année.
  String date(DateTime date) => words(FrenchFormat.date(date));

  /// « 2 h 12 », « 18 min », « 45 s », avec l'unité traduite.
  String duration(Duration duration) => words(FrenchFormat.duration(duration));

  /// Traduit un texte mot par mot : « 2 h 30 », « 1,3 km ».
  /// En anglais, la virgule des nombres devient un point : « 1.3 km ».
  String words(String text) {
    final translated = text.split(' ').map(tr).join(' ');
    return language == AppLanguage.english
        ? translated.replaceAll(',', '.')
        : translated;
  }

  /// Garde [text] de gauche à droite dans une phrase en arabe : sans ces
  /// deux caractères invisibles, « 18 °C » s'affiche « °C 18 ».
  String leftToRight(String text) => switch (language) {
    AppLanguage.arabic || AppLanguage.tunisian => '\u2066$text\u2069',
    AppLanguage.french || AppLanguage.english => text,
  };
}

/// Donne les [Translations] à tous les widgets, comme Flutter le fait pour
/// ses propres textes (`GlobalMaterialLocalizations`).
class TranslationsDelegate extends LocalizationsDelegate<Translations> {
  const TranslationsDelegate(this.language);

  final AppLanguage language;

  @override
  bool isSupported(Locale locale) => true;

  // SynchronousFuture : les textes sont déjà en mémoire, aucune attente.
  @override
  Future<Translations> load(Locale locale) =>
      SynchronousFuture(Translations(language));

  @override
  bool shouldReload(TranslationsDelegate old) => old.language != language;
}

/// `Locale` de Flutter pour chaque langue. Elle règle aussi le sens de
/// lecture : de droite à gauche pour l'arabe et le tunisien.
extension AppLanguageLocale on AppLanguage {
  Locale get locale => switch (this) {
    AppLanguage.french => const Locale('fr'),
    AppLanguage.arabic => const Locale('ar'),
    AppLanguage.tunisian => const Locale('ar', 'TN'),
    AppLanguage.english => const Locale('en'),
  };
}

/// Raccourcis : `context.tr('Réglages')`.
///
/// Sans [TranslationsDelegate] (un widget testé seul), tout est en français.
extension TranslationsContext on BuildContext {
  Translations get translations =>
      Localizations.of<Translations>(this, Translations) ??
      const Translations(AppLanguage.french);

  String tr(String french, [Map<String, Object> values = const {}]) =>
      translations.tr(french, values);

  String count(int n, String singular, String plural) =>
      translations.count(n, singular, plural);

  String noun(int n, String singular, String plural) =>
      translations.noun(n, singular, plural);

  String date(DateTime date) => translations.date(date);

  String duration(Duration duration) => translations.duration(duration);

  String words(String text) => translations.words(text);

  /// Espace entre les lettres d'un petit titre en capitales. Jamais en
  /// arabe : les lettres d'un mot y sont attachées.
  double capsSpacing(double spacing) =>
      Directionality.of(this) == TextDirection.rtl ? 0 : spacing;
}
