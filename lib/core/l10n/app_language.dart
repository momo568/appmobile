/// Langues de l'application (réglage « Langue »).
///
/// [code] sert à trois choses : sauvegarder le choix dans Hive, trouver les
/// textes de l'interface et trouver les énigmes traduites dans le JSON.
enum AppLanguage {
  french(code: 'fr', label: 'Français', wikipedia: 'fr'),
  arabic(code: 'ar', label: 'العربية', wikipedia: 'ar'),

  /// Dialecte tunisien, écrit en lettres arabes.
  tunisian(code: 'tn', label: 'تونسي', wikipedia: 'ar'),
  english(code: 'en', label: 'English', wikipedia: 'en');

  const AppLanguage({
    required this.code,
    required this.label,
    required this.wikipedia,
  });

  final String code;

  /// Nom de la langue, écrit dans cette langue : on reconnaît toujours
  /// la sienne, même si l'application est dans une autre langue.
  final String label;

  /// Wikipédia de cette langue : `ar` pour `ar.wikipedia.org`. Le tunisien
  /// n'a pas de Wikipédia : on lit celle en arabe.
  final String wikipedia;
}
