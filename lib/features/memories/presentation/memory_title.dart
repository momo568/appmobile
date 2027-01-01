import 'package:flutter/widgets.dart';

import '../../../core/l10n/translations.dart';
import '../domain/memory.dart';

/// Titre d'un souvenir à l'écran. Seul « Souvenir », le titre par défaut,
/// est traduit : les mots écrits par le joueur ne changent pas.
extension MemoryTitle on Memory {
  String titleIn(BuildContext context) => context.tr(displayTitle);
}
