import 'package:flutter/material.dart';

import '../domain/game_badge.dart';

/// Icône de chaque badge (couche presentation : le domain ne connaît
/// pas Flutter). `switch` exhaustif : un nouveau badge sans icône
/// ne compile pas.
extension GameBadgeUi on GameBadge {
  IconData get icon => switch (this) {
    GameBadge.firstTreasure => Icons.emoji_events,
    GameBadge.explorer => Icons.workspace_premium,
    GameBadge.noHint => Icons.psychology,
    GameBadge.fast => Icons.timer,
    GameBadge.traveler => Icons.public,
  };
}
