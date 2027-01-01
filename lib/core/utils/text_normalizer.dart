/// Met un texte sous une forme simple pour comparer deux réponses :
/// minuscules, sans accents, sans espaces en trop.
///
/// Exemple : « BYZANTIN », « Byzantin » et «  byzantin  » donnent « byzantin ».
/// En arabe aussi, les variantes d'une même lettre sont réunies :
/// « الإمبراطورية » et « الامبراطورية » sont égales.
/// Sert aux défis texte, anagramme, code et voix, et à la recherche.
abstract final class TextNormalizer {
  /// Lettres accentuées et leur version sans accent.
  static const Map<String, String> _accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'ã': 'a',
    'ç': 'c',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'í': 'i',
    'ì': 'i',
    'ô': 'o',
    'ö': 'o',
    'ó': 'o',
    'ò': 'o',
    'õ': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ú': 'u',
    'ÿ': 'y',
    'ñ': 'n',
    'œ': 'oe',
    'æ': 'ae',
    // Arabe : hamzas, alif maqsoura et ta marbouta.
    'أ': 'ا',
    'إ': 'ا',
    'آ': 'ا',
    'ى': 'ي',
    'ئ': 'ي',
    'ؤ': 'و',
    'ة': 'ه',
    // Chiffres arabes : « ٦٤٧ » vaut « 647 ».
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  /// Voyelles arabes (َ ِ ُ ّ …) et trait d'allongement « ـ » : ignorés.
  static final RegExp _arabicMarks = RegExp('[\u064B-\u0652\u0640]');

  static final RegExp _spaces = RegExp(r'\s+');

  static String normalize(String text) {
    final buffer = StringBuffer();
    final letters = text.toLowerCase().replaceAll(_arabicMarks, '').split('');
    for (final char in letters) {
      buffer.write(_accents[char] ?? char);
    }
    // Plusieurs espaces (ou tabulations) deviennent un seul espace.
    return buffer.toString().trim().replaceAll(_spaces, ' ');
  }

  /// `true` si [input] est égal à l'une des [answers], après normalisation.
  static bool matchesAny(String input, Iterable<String> answers) {
    final normalizedInput = normalize(input);
    if (normalizedInput.isEmpty) return false;
    return answers.any((answer) => normalize(answer) == normalizedInput);
  }
}
