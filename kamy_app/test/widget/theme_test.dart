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

    expect(app.theme!.brightness, Brightness.light);
    expect(app.theme!.colorScheme.primary, const Color(0xFFD7F56C));
    expect(app.theme!.scaffoldBackgroundColor, const Color(0xFFFAFBF5));
    expect(palette.bgBase, const Color(0xFFFAFBF5));
    expect(palette.surfaceRaised, const Color(0xFFFFFFFF));
    expect(palette.primary, const Color(0xFFD7F56C));
  });

  testWidgets('opsi gelap mengubah token ke palet gelap', (tester) async {
    SharedPreferences.setMockInitialValues({'theme': 'dark'});
    final preferences = PreferencesController();
    await preferences.load();

    await _pumpApp(tester, preferences: preferences);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final palette = app.theme!.extension<AppPalette>()!;

    expect(app.theme!.brightness, Brightness.dark);
    expect(app.theme!.scaffoldBackgroundColor, const Color(0xFF111111));
    expect(palette.bgBase, const Color(0xFF111111));
    expect(palette.surfaceRaised, const Color(0xFF262626));
    expect(palette.surfaceSubtle, const Color(0xFF1B1B1B));
    expect(palette.textPrimary, const Color(0xFFFFFFFF));
    expect(palette.textMuted, const Color(0xFF9A9A9A));
  });

  testWidgets('aksen mengubah warna primer', (tester) async {
    SharedPreferences.setMockInitialValues({'accent': 'mint'});
    final preferences = PreferencesController();
    await preferences.load();

    await _pumpApp(tester, preferences: preferences);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final palette = app.theme!.extension<AppPalette>()!;

    expect(app.theme!.colorScheme.primary, const Color(0xFFBFF0DE));
    expect(palette.primary, const Color(0xFFBFF0DE));
    expect(palette.textOnPrimary, const Color(0xFF111111));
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

  testWidgets('mengubah tema dari Profil langsung mengubah theme MaterialApp', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profil'));
    await tester.pumpAndSettle();
    final darkOption = find.byKey(const Key('theme-dark'));
    await tester.ensureVisible(darkOption);
    await tester.pumpAndSettle();
    await tester.tap(darkOption);
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme!.brightness, Brightness.dark);
    expect(
      app.theme!.extension<AppPalette>()!.bgBase,
      const Color(0xFF111111),
    );
  });

  test('token memenuhi kontras minimal 4,5:1', () {
    for (final palette in [AppPalette.light, AppPalette.dark]) {
      expect(_contrast(palette.textPrimary, palette.bgBase), greaterThanOrEqualTo(4.5));
      expect(_contrast(palette.textMuted, palette.bgBase), greaterThanOrEqualTo(4.5));
      expect(_contrast(palette.textOnPrimary, palette.primary), greaterThanOrEqualTo(4.5));
      expect(_contrast(palette.textOnPastel, palette.pastelLime), greaterThanOrEqualTo(4.5));
      expect(
        _contrast(palette.textMutedOnPastel, palette.pastelLime),
        greaterThanOrEqualTo(4.5),
      );
    }

    for (final accent in AccentPreference.values) {
      final theme = buildAppTheme(
        theme: AppThemePreference.light,
        accent: accent,
      );
      final palette = theme.extension<AppPalette>()!;
      expect(_contrast(palette.textOnPrimary, palette.primary), greaterThanOrEqualTo(4.5));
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

double _contrast(Color foreground, Color background) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}
