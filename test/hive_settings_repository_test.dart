import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kenz/core/l10n/app_language.dart';
import 'package:kenz/features/settings/data/hive_settings_repository.dart';
import 'package:kenz/features/settings/domain/setting_switch.dart';
import 'package:kenz/features/settings/domain/theme_preference.dart';

void main() {
  group('HiveSettingsRepository', () {
    late Directory directory;
    late Box<dynamic> box;

    // Une vraie boîte Hive, dans un dossier temporaire supprimé après chaque test.
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('kenz_test_');
      Hive.init(directory.path);
      box = await Hive.openBox<dynamic>(HiveSettingsRepository.boxName);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await directory.delete(recursive: true);
    });

    test('premier lancement : thème du système', () {
      final repository = HiveSettingsRepository(box);
      expect(repository.loadThemePreference(), ThemePreference.system);
    });

    test('relit le thème sauvegardé', () async {
      await HiveSettingsRepository(box)
          .saveThemePreference(ThemePreference.dark);
      // Un nouveau repository sur la même boîte, comme après un redémarrage.
      expect(
        HiveSettingsRepository(box).loadThemePreference(),
        ThemePreference.dark,
      );
    });

    test('valeur inconnue : thème du système', () async {
      await box.put('themePreference', 'violet');
      expect(
        HiveSettingsRepository(box).loadThemePreference(),
        ThemePreference.system,
      );
    });

    test('premier lancement : mode démo éteint', () {
      expect(
        HiveSettingsRepository(box).loadSwitch(SettingSwitch.demoMode),
        isFalse,
      );
    });

    test('relit un interrupteur sauvegardé', () async {
      await HiveSettingsRepository(box)
          .saveSwitch(SettingSwitch.demoMode, true);

      expect(
        HiveSettingsRepository(box).loadSwitch(SettingSwitch.demoMode),
        isTrue,
      );
    });

    test('premier lancement : en français, sans nom de joueur', () {
      final repository = HiveSettingsRepository(box);

      expect(repository.loadLanguage(), AppLanguage.french);
      expect(repository.loadPlayerName(), isEmpty);
    });

    test('relit la langue et le nom sauvegardés', () async {
      final repository = HiveSettingsRepository(box);
      await repository.saveLanguage(AppLanguage.tunisian);
      await repository.savePlayerName('Amira');

      final reopened = HiveSettingsRepository(box);
      expect(reopened.loadLanguage(), AppLanguage.tunisian);
      expect(reopened.loadPlayerName(), 'Amira');
    });
  });
}
