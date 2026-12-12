import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/settings/domain/setting_switch.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';
import 'package:kenz/features/settings/presentation/settings_state.dart';

import 'helpers/in_memory_settings_repository.dart';

void main() {
  group('SettingsCubit', () {
    late InMemorySettingsRepository repository;

    setUp(() => repository = InMemorySettingsRepository());

    test('démarre avec le thème sauvegardé', () {
      final cubit = SettingsCubit(
        InMemorySettingsRepository(ThemePreference.dark),
      );
      expect(cubit.state.themePreference, ThemePreference.dark);
    });

    blocTest<SettingsCubit, SettingsState>(
      'émet le thème choisi et le sauvegarde',
      build: () => SettingsCubit(repository),
      act: (cubit) => cubit.changeTheme(ThemePreference.light),
      expect: () => [
        const SettingsState(themePreference: ThemePreference.light),
      ],
      verify: (_) => expect(repository.saved, ThemePreference.light),
    );

    blocTest<SettingsCubit, SettingsState>(
      "n'émet rien si on choisit le thème déjà actif",
      build: () => SettingsCubit(repository),
      act: (cubit) => cubit.changeTheme(ThemePreference.system),
      expect: () => <SettingsState>[],
    );

    test(
      'premier lancement : sons et vibrations allumés, pas de mode démo',
      () {
        final state = SettingsCubit(repository).state;

        expect(state.soundsEnabled, isTrue);
        expect(state.vibrationsEnabled, isTrue);
        expect(state.demoMode, isFalse);
      },
    );

    test('démarre avec le mode démo sauvegardé', () {
      final cubit = SettingsCubit(
        InMemorySettingsRepository(ThemePreference.system, {
          SettingSwitch.demoMode: true,
        }),
      );

      expect(cubit.state.demoMode, isTrue);
    });

    blocTest<SettingsCubit, SettingsState>(
      'active le mode démo et le sauvegarde',
      build: () => SettingsCubit(repository),
      act: (cubit) => cubit.toggle(SettingSwitch.demoMode, true),
      expect: () => [
        const SettingsState(
          themePreference: ThemePreference.system,
          demoMode: true,
        ),
      ],
      verify: (_) => expect(repository.switches[SettingSwitch.demoMode], true),
    );

    blocTest<SettingsCubit, SettingsState>(
      'coupe les vibrations',
      build: () => SettingsCubit(repository),
      act: (cubit) => cubit.toggle(SettingSwitch.vibrations, false),
      expect: () => [
        isA<SettingsState>().having(
          (state) => state.vibrationsEnabled,
          'vibrations',
          isFalse,
        ),
      ],
    );
  });
}
