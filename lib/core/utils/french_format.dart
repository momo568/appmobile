/// Mise en forme « à la française » des nombres, durées et dates.
///
/// Du Dart pur (sans Flutter) : utilisable dans le domain et facile à tester.
abstract final class FrenchFormat {
  /// Espace fine insécable, le séparateur des milliers en français.
  static const String _thinSpace = ' ';

  static const List<String> _months = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];

  /// 1340 → « 1 340 ».
  static String number(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      // Un espace avant chaque groupe de 3 chiffres (en partant de la fin).
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(_thinSpace);
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Durée courte, comme sur la maquette du trésor :
  /// 2 h 12 · 12 min · 45 s.
  static String duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) return '$hours h ${minutes.toString().padLeft(2, '0')}';
    if (minutes > 0) return '$minutes min';
    return '${duration.inSeconds} s';
  }

  /// Date courte : 10 déc. 2026.
  static String date(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';
}
