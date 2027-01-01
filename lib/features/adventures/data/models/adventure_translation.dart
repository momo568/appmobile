import 'json_reader.dart';

/// Remplace les textes français d'une aventure par ceux d'une autre langue.
///
/// Dans `adventures.json`, une traduction contient **seulement des textes**
/// (`"translations": { "en": {...}, "ar": {...}, "tn": {...} }`) : les
/// positions GPS, les photos, les lettres et les types de défis sont écrits
/// une seule fois, en français, et valent pour toutes les langues.
abstract final class AdventureTranslation {
  /// Le JSON de [adventure], avec les textes de [translation].
  static Map<String, dynamic> apply(
    Map<String, dynamic> adventure,
    Map<String, dynamic> translation,
  ) {
    // Les étapes traduites, rangées par numéro d'étape.
    final texts = {
      for (final step in translation.readObjectList('steps'))
        step.read<int>('order'): step,
    };
    return {
      ...adventure,
      ...translation,
      'steps': [
        for (final step in adventure.readObjectList('steps'))
          _step(step, texts[step.read<int>('order')] ?? const {}),
      ],
    }..remove('translations');
  }

  static Map<String, dynamic> _step(
    Map<String, dynamic> step,
    Map<String, dynamic> text,
  ) {
    final question = step.readOptional<Map<String, dynamic>>(
      'fallbackQuestion',
    );
    final translated = text.readOptional<Map<String, dynamic>>(
      'fallbackQuestion',
    );
    return {
      ...step,
      ...text,
      if (text.containsKey('answers')) 'answers': _answers(step, text),
      if (question != null && translated != null)
        'fallbackQuestion': {
          ...translated,
          'answers': _answers(question, translated),
        },
    };
  }

  /// Les réponses s'ajoutent : en arabe, « بيزنطية » est accepté,
  /// et « byzantin » aussi.
  static List<String> _answers(
    Map<String, dynamic> french,
    Map<String, dynamic> translated,
  ) => [
    ...french.readStringList('answers'),
    ...translated.readStringList('answers'),
  ];
}
