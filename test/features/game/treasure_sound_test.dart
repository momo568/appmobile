import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/core/services/compass_service.dart';
import 'package:kenz/core/services/game_sensors.dart';
import 'package:kenz/core/services/location_service.dart';
import 'package:kenz/core/services/sound_effect_service.dart';
import 'package:kenz/core/services/vibration_service.dart';
import 'package:kenz/features/game/presentation/widgets/treasure_sound.dart';
import 'package:kenz/features/settings/domain/setting_switch.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';

import '../../helpers/in_memory_settings_repository.dart';

void main() {
  group('TreasureSound', () {
    late FakeSoundEffectService sounds;

    setUp(() => sounds = FakeSoundEffectService());

    Widget buildSound({required bool soundsEnabled}) {
      return RepositoryProvider.value(
        value: GameSensors(
          location: FakeLocationService(),
          compass: FakeCompassService(),
          vibration: FakeVibrationService(),
          sounds: sounds,
        ),
        child: BlocProvider(
          create: (_) => SettingsCubit(
            InMemorySettingsRepository(ThemePreference.system, {
              SettingSwitch.sounds: soundsEnabled,
            }),
          ),
          child: const TreasureSound(enabled: true, child: SizedBox()),
        ),
      );
    }

    testWidgets('joue la mélodie une seule fois', (tester) async {
      await tester.pumpWidget(buildSound(soundsEnabled: true));
      await tester.pump();

      expect(sounds.treasures, 1);
    });

    testWidgets('réglage « Sons » coupé : aucun son', (tester) async {
      await tester.pumpWidget(buildSound(soundsEnabled: false));

      expect(sounds.treasures, 0);
    });
  });
}
