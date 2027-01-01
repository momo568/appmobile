/// Langues de l'application (réglage « Langue »).
///
/// [code] sert à trois choses : sauvegarder le choix dans Hive, trouver les
/// textes de l'interface et trouver les énigmes traduites dans le JSON.
enum AppLanguage {
  french(code: 'fr', label: 'Français'),
  arabic(code: 'ar', label: 'العربية'),

  /// Dialecte tunisien, écrit en lettres arabes.
  tunisian(code: 'tn', label: 'تونسي'),
  english(code: 'en', label: 'English');

  const AppLanguage({required this.code, required this.label});

  final String code;

  /// Nom de la langue, écrit dans cette langue : on reconnaît toujours
  /// la sienne, même si l'application est dans une autre langue.
  final String label;
}
