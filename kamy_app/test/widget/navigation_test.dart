import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kamy_app/app.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';
import 'package:kamy_app/data/preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('menampilkan empat tab dengan urutan baru', (tester) async {
    final controllers = _controllers();

    await tester.pumpWidget(
      KamyApp(
        stateController: controllers.state,
        preferencesController: controllers.preferences,
      ),
    );
    await tester.pumpAndSettle();

    for (final name in [
      'nav-home',
      'nav-vocabulary',
      'nav-rangkai',
      'nav-profile',
    ]) {
      expect(find.byKey(Key(name)), findsOneWidget);
    }
    expect(find.byKey(const Key('nav-add')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('frosted-nav')),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('screen-beranda')), findsOneWidget);
  });

  testWidgets('berpindah ke Profil saat tab ditekan', (tester) async {
    final controllers = _controllers();

    await tester.pumpWidget(
      KamyApp(
        stateController: controllers.state,
        preferencesController: controllers.preferences,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profil'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('screen-profil')), findsOneWidget);
    expect(find.byKey(const Key('screen-beranda')), findsNothing);
  });

  testWidgets('berpindah ke Kosakata saat tab ditekan', (tester) async {
    final controllers = _controllers();

    await tester.pumpWidget(
      KamyApp(
        stateController: controllers.state,
        preferencesController: controllers.preferences,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Kosakata'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('screen-kosakata')), findsOneWidget);
    expect(find.byKey(const Key('screen-profil')), findsNothing);
  });

  testWidgets('berpindah ke Rangkai saat tab ditekan', (tester) async {
    final controllers = _controllers();

    await tester.pumpWidget(
      KamyApp(
        stateController: controllers.state,
        preferencesController: controllers.preferences,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Rangkai'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('screen-rangkai')), findsOneWidget);
    expect(find.byKey(const Key('screen-kosakata')), findsNothing);
  });
}

({AppStateController state, PreferencesController preferences}) _controllers() {
  return (
    state: AppStateController(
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
    ),
    preferences: PreferencesController(),
  );
}
