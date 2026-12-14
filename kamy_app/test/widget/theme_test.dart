import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kamy_app/app.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';
import 'package:kamy_app/data/preferences.dart';
import 'package:kamy_app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('tema default terang memakai token terang', (tester) async {
    await _pumpApp(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final palette = app.theme!.extension<AppPalette>()!;

    expect(app.title, 'Kamy');
    expect(find.text('Kamy'), findsOneWidget);
    expect(app.locale, const Locale('id'));
    expect(app.theme!.brightness, Brightness.light);
    expect(app.theme!.colorScheme.primary, const Color(0xFF2A63F5));
    expect(app.theme!.scaffoldBackgroundColor, const Color(0xFFF7F9FD));
    expect(palette.bgBase, const Color(0xFFF7F9FD));
    expect(palette.surfaceRaised, const Color(0xFFFFFFFF));
    expect(palette.primary, const Color(0xFF2A63F5));
  });

  testWidgets('nama aplikasi dan headline memakai Space Grotesk', (
    tester,
  ) async {
    final theme = buildAppTheme(
      theme: AppThemePreference.light,
      accent: AccentPreference.lime,
    );
    expect(theme.textTheme.headlineSmall?.fontFamily, 'Space Grotesk');

    await _pumpApp(tester);

    final title = find.text('Kamy');
    expect(
      DefaultTextStyle.of(tester.element(title)).style.fontFamily,
      'Space Grotesk',
    );
  });

  testWidgets('opsi gelap mengubah token ke palet gelap', (tester) async {
    SharedPreferences.setMockInitialValues({'theme': 'dark'});
    final preferences = PreferencesController();
    await preferences.load();

    await _pumpApp(tester, preferences: preferences);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final palette = app.theme!.extension<AppPalette>()!;

    expect(app.theme!.brightness, Brightness.dark);
    expect(app.theme!.scaffoldBackgroundColor, const Color(0xFF0F1428));
    expect(palette.bgBase, const Color(0xFF0F1428));
    expect(palette.surfaceRaised, const Color(0xFF1A2140));
    expect(palette.surfaceSubtle, const Color(0xFF151B33));
    expect(palette.textPrimary, const Color(0xFFFFFFFF));
    expect(palette.textMuted, const Color(0xFFA9B2D0));
  });

  testWidgets('aksen mengubah warna primer', (tester) async {
    SharedPreferences.setMockInitialValues({'accent': 'mint'});
    final preferences = PreferencesController();
    await preferences.load();

    await _pumpApp(tester, preferences: preferences);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final palette = app.theme!.extension<AppPalette>()!;

    expect(app.theme!.colorScheme.primary, const Color(0xFFFFA21A));
    expect(palette.primary, const Color(0xFFFFA21A));
    expect(palette.textOnPrimary, const Color(0xFF0B0E1C));
  });

  testWidgets('ukuran teks mengikuti preferensi', (tester) async {
    SharedPreferences.setMockInitialValues({'text_scale': 1.15});
    final preferences = PreferencesController();
    await preferences.load();

    await _pumpApp(tester, preferences: preferences);

    final mediaQuery = tester.widget<MediaQuery>(find.byType(MediaQuery).last);
    expect(mediaQuery.data.textScaler.scale(100), closeTo(115, 0.01));
  });

  testWidgets('bahasa tampilan mengikuti preferensi', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'indonesian'});
    final preferences = PreferencesController();
    await preferences.load();

    await _pumpApp(tester, preferences: preferences);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('id'));

    await preferences.setLocale(LocalePreference.english);
    await tester.pumpAndSettle();

    final updated = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(updated.locale, const Locale('en'));
  });

  testWidgets('toggle tema dari Profil langsung mengubah MaterialApp', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('profile-theme')),
      300,
    );
    await _tapKey(tester, const Key('profile-theme'));
    await _tapKey(tester, const Key('theme-switch'));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme!.brightness, Brightness.dark);
    expect(app.theme!.extension<AppPalette>()!.bgBase, const Color(0xFF0F1428));
  });

  test('token memenuhi kontras minimal 4,5:1', () {
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      expect(
        _contrast(palette.textPrimary, palette.bgBase),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.textMuted, palette.bgBase),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.textOnPrimary, palette.primary),
        greaterThanOrEqualTo(4.5),
      );
      for (final card in [
        palette.cardBlue,
        palette.cardOrange,
        palette.cardPurple,
        palette.cardTeal,
      ]) {
        expect(
          _contrast(palette.textOnPastel, card),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(palette.textMutedOnPastel, card),
          greaterThanOrEqualTo(4.5),
        );
      }
    }

    for (final accent in AccentPreference.values) {
      final theme = buildAppTheme(
        theme: AppThemePreference.light,
        accent: accent,
      );
      final palette = theme.extension<AppPalette>()!;
      expect(
        _contrast(palette.textOnPrimary, palette.primary),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  PreferencesController? preferences,
}) async {
  final state = AppStateController(
    ApiClient(
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'date': '2026-12-13',
            'streak': 0,
            'protect': {
              'month': '2026-12',
              'used': 0,
              'remaining': 5,
              'limit': 5,
            },
            'words': [],
            'day': null,
            'quiz': null,
            'debts': [],
            'archive': [],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    ),
  );

  await tester.pumpWidget(
    KamyApp(stateController: state, preferencesController: preferences),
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

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}
