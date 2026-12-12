import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/setting_switch.dart';
import '../domain/theme_preference.dart';
import 'settings_cubit.dart';
import 'setting_switch_ui.dart';
import 'settings_state.dart';
import 'theme_preference_ui.dart';

/// Écran « Réglages » (route `/settings`).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Thème',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          // Seul ce bouton est reconstruit quand le thème change.
          BlocBuilder<SettingsCubit, SettingsState>(
            buildWhen: (previous, current) =>
                previous.themePreference != current.themePreference,
            builder: (context, state) {
              return SegmentedButton<ThemePreference>(
                segments: [
                  for (final preference in ThemePreference.values)
                    ButtonSegment(
                      value: preference,
                      label: Text(preference.label),
                      icon: Icon(preference.icon),
                    ),
                ],
                selected: {state.themePreference},
                // read (et pas watch) dans un callback, comme dans le cours.
                onSelectionChanged: (selection) =>
                    context.read<SettingsCubit>().changeTheme(selection.first),
              );
            },
          ),
          const SizedBox(height: 32),
          Semantics(
            header: true,
            child: Text('Jeu', style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 4),
          // Un interrupteur par valeur de l'enum (sons, vibrations, démo).
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              return Column(
                children: [
                  for (final setting in SettingSwitch.values)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(setting.icon),
                      title: Text(setting.label),
                      subtitle: Text(setting.description),
                      value: state.isOn(setting),
                      onChanged: (value) =>
                          context.read<SettingsCubit>().toggle(setting, value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
