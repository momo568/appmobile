import 'package:flutter/widgets.dart';

import '../../../core/l10n/translations.dart';

// Petits textes affichés sur les écrans des aventures.

/// 150 → « 2 h 30 », 60 → « 1 h », 45 → « 45 min ».
String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest min';
  if (rest == 0) return '$hours h';
  return '$hours h ${rest.toString().padLeft(2, '0')}';
}

/// `context.minutes(150)` : « 2 h 30 », avec les unités dans la langue choisie.
extension AdventureFormatters on BuildContext {
  String minutes(int minutes) => words(formatDuration(minutes));
}
