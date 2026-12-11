import 'package:flutter/material.dart';

import '../domain/entities/adventure.dart';
import '../domain/entities/step_type.dart';

/// Icône de chaque type de défi (le libellé est dans le domain).
/// `switch` exhaustif : un nouveau type oublié ne compile pas.
extension StepTypeUi on StepType {
  IconData get icon => switch (this) {
    StepType.gps => Icons.my_location,
    StepType.qr => Icons.qr_code_scanner,
    StepType.compass => Icons.explore,
    StepType.photo => Icons.photo_camera,
    StepType.puzzle => Icons.extension,
    StepType.anagram => Icons.shuffle,
    StepType.quiz => Icons.quiz,
    StepType.voice => Icons.mic,
    StepType.imageTap => Icons.touch_app,
    StepType.order => Icons.format_list_numbered,
    StepType.text => Icons.edit_note,
    StepType.sound => Icons.graphic_eq,
    StepType.trueFalse => Icons.rule,
    StepType.code => Icons.pin,
  };
}

/// Icône de chaque niveau de difficulté.
extension DifficultyUi on Difficulty {
  IconData get icon => switch (this) {
    Difficulty.easy => Icons.eco,
    Difficulty.medium => Icons.local_fire_department,
    Difficulty.hard => Icons.whatshot,
  };
}
