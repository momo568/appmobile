import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/translations.dart';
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
      appBar: AppBar(title: Text(context.tr('Réglages'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _LanguageChoice(),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              context.tr('Thème'),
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
                      label: Text(context.tr(preference.label)),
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
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              context.tr('Jeu'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
                      title: Text(context.tr(setting.label)),
                      subtitle: Text(context.tr(setting.description)),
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

/// Choix de la langue : une puce par langue, écrite dans sa propre langue.
class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice();

  @override
  Widget build(BuildContext context) {
    final current = context.select(
      (SettingsCubit cubit) => cubit.state.language,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.tr('Langue'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final language in AppLanguage.values)
              ChoiceChip(
                label: Text(language.label),
                selected: language == current,
                onSelected: (_) =>
                    context.read<SettingsCubit>().changeLanguage(language),
              ),
          ],
        ),
      ],
    );
  }
}
