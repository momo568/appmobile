import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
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
  });
}
