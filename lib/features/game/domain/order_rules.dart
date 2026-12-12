import 'dart:math';

import '../../adventures/domain/entities/challenge.dart';

/// Règles du défi `order` : remettre une liste dans le bon ordre.
///
/// Dans le JSON, `items` est **déjà** dans le bon ordre : on le mélange
/// pour le joueur, puis on compare sa réponse à `items`.
extension OrderChallengeRules on OrderChallenge {
  /// Vrai si [proposed] contient les éléments dans le même ordre que `items`.
  bool accepts(List<String> proposed) {
    if (proposed.length != items.length) return false;
    for (var i = 0; i < items.length; i++) {
      if (proposed[i] != items[i]) return false;
    }
    return true;
  }

  /// Les éléments mélangés, **jamais** déjà dans le bon ordre
  /// (sinon le défi serait réussi sans rien faire).
  ///
  /// [random] : un `Random(graine)` dans les tests, pour un mélange connu.
  List<String> shuffled([Random? random]) {
    final list = [...items];
    // Avec moins de 2 éléments, il n'y a rien à mélanger.
    if (list.length < 2) return list;
    do {
      list.shuffle(random);
    } while (accepts(list));
    return list;
  }
}
