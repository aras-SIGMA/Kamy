import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kamy_app/data/preferences.dart';
import 'package:kamy_app/screens/profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Profil menampilkan ringkasan dan nama disimpan lewat popup', (
    tester,
  ) async {
    final controller = PreferencesController();
    await controller.load();

    await _pumpProfile(tester, controller);

    for (final key in [
      const Key('profile-name'),
      const Key('profile-avatar'),
      const Key('profile-theme'),
      const Key('profile-accent'),
      const Key('profile-text-scale'),
      const Key('profile-locale'),
    ]) {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      expect(find.byKey(key), findsOneWidget);
    }
    expect(find.byKey(const Key('display-name-field')), findsNothing);

    await _tapKey(tester, const Key('profile-name'));
    expect(find.byKey(const Key('name-dialog')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('display-name-field')), 'Rani');
    await _tapKey(tester, const Key('save-name'));

    expect(find.byKey(const Key('name-dialog')), findsNothing);
    expect(find.text('Rani'), findsWidgets);

    final restarted = PreferencesController();
    await restarted.load();
    expect(restarted.preferences.displayName, 'Rani');
  });

  testWidgets('preferensi tema, aksen, ukuran teks, dan bahasa tersimpan', (
    tester,
  ) async {
    final controller = PreferencesController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfileScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('theme-dark'));
    await _tapKey(tester, const Key('accent-mint'));
    await _tapKey(tester, const Key('text-scale-large'));
    await _tapKey(tester, const Key('locale-indonesian'));

    expect(controller.preferences.theme, AppThemePreference.dark);
    expect(controller.preferences.accent, AccentPreference.mint);
    expect(controller.preferences.textScale, 1.15);
    expect(controller.preferences.locale, LocalePreference.indonesian);
  });

  testWidgets('avatar bisa dipilih', (tester) async {
    final controller = PreferencesController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfileScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('avatar-leaf'));

    expect(controller.preferences.avatar, 'leaf');
  });
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
