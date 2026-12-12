import 'package:flutter/material.dart';

import '../domain/setting_switch.dart';

/// Icône de chaque interrupteur des réglages.
extension SettingSwitchUi on SettingSwitch {
  IconData get icon => switch (this) {
    SettingSwitch.sounds => Icons.volume_up,
    SettingSwitch.vibrations => Icons.vibration,
    SettingSwitch.demoMode => Icons.directions_walk,
  };
}
