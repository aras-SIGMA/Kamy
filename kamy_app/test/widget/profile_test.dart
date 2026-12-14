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

  testWidgets('Tema, aksen, ukuran teks, dan bahasa diatur lewat popup', (
    tester,
  ) async {
    final controller = PreferencesController();
    await controller.load();

    await _pumpProfile(tester, controller);

    await _tapKey(tester, const Key('profile-theme'));
    expect(find.byKey(const Key('theme-dialog')), findsOneWidget);
    await _tapKey(tester, const Key('theme-switch'));
    expect(controller.preferences.theme, AppThemePreference.dark);
    await _tapKey(tester, const Key('close-theme'));

    await _tapKey(tester, const Key('profile-accent'));
    expect(find.byKey(const Key('accent-dialog')), findsOneWidget);
    await _tapKey(tester, const Key('accent-mint'));
    expect(controller.preferences.accent, AccentPreference.lime);
    final preview = tester.widget<Container>(
      find.byKey(const Key('accent-preview')),
    );
    expect(
      (preview.decoration! as BoxDecoration).color,
      const Color(0xFFFFA21A),
    );
    await _tapKey(tester, const Key('apply-accent'));
    expect(controller.preferences.accent, AccentPreference.mint);

    await _tapKey(tester, const Key('profile-text-scale'));
    expect(find.byKey(const Key('text-scale-dialog')), findsOneWidget);
    expect(
      _fontSizeOf(tester, const Key('text-scale-sample-small')),
      closeTo(13.5, 0.01),
    );
    expect(
      _fontSizeOf(tester, const Key('text-scale-sample-normal')),
      closeTo(15, 0.01),
    );
    expect(
      _fontSizeOf(tester, const Key('text-scale-sample-large')),
      closeTo(17.25, 0.01),
    );
    expect(
      _fontSizeOf(tester, const Key('text-scale-preview')),
      closeTo(15, 0.01),
    );
    await _tapKey(tester, const Key('text-scale-large'));
    expect(controller.preferences.textScale, 1.15);
    expect(
      _fontSizeOf(tester, const Key('text-scale-preview')),
      closeTo(17.25, 0.01),
    );
    await _tapKey(tester, const Key('close-text-scale'));

    await _tapKey(tester, const Key('profile-locale'));
    expect(find.byKey(const Key('locale-dialog')), findsOneWidget);
    expect(controller.preferences.locale, LocalePreference.indonesian);
    await _tapKey(tester, const Key('locale-switch'));
    expect(controller.preferences.locale, LocalePreference.english);
    await _tapKey(tester, const Key('close-locale'));
  });

  testWidgets('Avatar dan informasi data dibuka lewat popup', (tester) async {
    final controller = PreferencesController();
    await controller.load();

    await _pumpProfile(tester, controller);

    await _tapKey(tester, const Key('profile-avatar'));
    expect(find.byKey(const Key('avatar-dialog')), findsOneWidget);
    await _tapKey(tester, const Key('avatar-leaf'));
    expect(controller.preferences.avatar, 'leaf');

    await _tapKey(tester, const Key('profile-data'));
    expect(find.byKey(const Key('data-dialog')), findsOneWidget);
  });

  testWidgets('Profil memakai header terpusat dan kartu ringkasan frosted', (
    tester,
  ) async {
    final controller = PreferencesController();
    await controller.load();

    await _pumpProfile(tester, controller);

    final title = tester.widget<Text>(find.byKey(const Key('profile-title')));
    expect(title.data, 'Profil');
    expect(find.byKey(const Key('profile-header-edit')), findsOneWidget);
    expect(find.byKey(const Key('profile-header-settings')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('profile-summary')),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(find.text('INFORMASI PROFIL'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('DATA'), 300);
    expect(find.text('DATA'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const Key('profile-title')),
      -300,
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('profile-header-edit'));
    expect(find.byKey(const Key('name-dialog')), findsOneWidget);
    await _tapKey(tester, const Key('close-name'));

    await _tapKey(tester, const Key('profile-header-settings'));
    expect(find.byKey(const Key('theme-dialog')), findsOneWidget);
  });
}

Future<void> _pumpProfile(
  WidgetTester tester,
  PreferencesController controller,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: ProfileScreen(controller: controller)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

double _fontSizeOf(WidgetTester tester, Key key) {
  final text = tester.widget<Text>(find.byKey(key));
  return text.style?.fontSize ?? 0;
}
