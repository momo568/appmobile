import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kenz/features/settings/domain/setting_switch.dart';
import 'package:kenz/features/settings/presentation/settings_cubit.dart';
import 'package:kenz/features/settings/presentation/settings_screen.dart';

import '../../helpers/in_memory_settings_repository.dart';

void main() {
  group('SettingsScreen', () {
    late InMemorySettingsRepository repository;

    setUp(() => repository = InMemorySettingsRepository());

    Widget buildScreen() {
      return BlocProvider(
        create: (_) => SettingsCubit(repository),
        child: const MaterialApp(home: SettingsScreen()),
      );
    }

    testWidgets('affiche les interrupteurs du jeu', (tester) async {
      await tester.pumpWidget(buildScreen());

      expect(find.text('Sons'), findsOneWidget);
      expect(find.text('Vibrations'), findsOneWidget);
      expect(find.text('Mode démo'), findsOneWidget);
    });

    testWidgets('toucher « Mode démo » active le faux GPS', (tester) async {
      // Arrange : préparer
      await tester.pumpWidget(buildScreen());

      // Act : agir, une seule action
      await tester.tap(find.text('Mode démo'));
      await tester.pump();

      // Assert : vérifier
      expect(repository.switches[SettingSwitch.demoMode], isTrue);
    });
  });
}
