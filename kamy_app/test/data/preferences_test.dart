import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kamy_app/data/preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('preferensi awal memakai nilai default', () {
    final controller = PreferencesController();

    expect(controller.preferences.displayName, 'Kamu');
    expect(controller.preferences.theme, AppThemePreference.light);
    expect(controller.preferences.accent, AccentPreference.lime);
    expect(controller.preferences.textScale, 1.0);
    expect(controller.preferences.locale, LocalePreference.indonesian);
  });

  test('perubahan preferensi bertahan setelah controller dibuat ulang', () async {
    final first = PreferencesController();
    await first.load();

    await first.setDisplayName('Rani');
    await first.setAvatar('leaf');
    await first.setTheme(AppThemePreference.dark);
    await first.setAccent(AccentPreference.mint);
    await first.setTextScale(1.15);
    await first.setLocale(LocalePreference.indonesian);

    final restarted = PreferencesController();
    await restarted.load();

    expect(restarted.preferences.displayName, 'Rani');
    expect(restarted.preferences.avatar, 'leaf');
    expect(restarted.preferences.theme, AppThemePreference.dark);
    expect(restarted.preferences.accent, AccentPreference.mint);
    expect(restarted.preferences.textScale, 1.15);
    expect(restarted.preferences.locale, LocalePreference.indonesian);
  });

  test('nama kosong kembali ke default', () async {
    final controller = PreferencesController();
    await controller.load();

    await controller.setDisplayName('   ');

    expect(controller.preferences.displayName, 'Kamu');
  });

  test('nilai tersimpan yang tidak dikenal jatuh ke default', () async {
    SharedPreferences.setMockInitialValues({
      'theme': 'unknown',
      'accent': 'unknown',
      'text_scale': 99.0,
      'locale': 'unknown',
    });
    final controller = PreferencesController();
    await controller.load();

    expect(controller.preferences.theme, AppThemePreference.light);
    expect(controller.preferences.accent, AccentPreference.lime);
    expect(controller.preferences.textScale, 1.0);
    expect(controller.preferences.locale, LocalePreference.indonesian);
  });

  test('nilai locale lama "system" jatuh ke Indonesia', () async {
    SharedPreferences.setMockInitialValues({'locale': 'system'});
    final controller = PreferencesController();
    await controller.load();

    expect(controller.preferences.locale, LocalePreference.indonesian);
  });
}
