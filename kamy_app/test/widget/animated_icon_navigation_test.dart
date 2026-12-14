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
import 'package:lordicon/lordicon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('pindah tab tidak membuat controller ikon baru', (tester) async {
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
    final preferences = PreferencesController();
    await preferences.load();

    await tester.pumpWidget(
      KamyApp(stateController: state, preferencesController: preferences),
    );
    await tester.pumpAndSettle();

    final before = tester
        .widget<IconViewer>(
          find.descendant(
            of: find.byKey(const Key('tab-icon-home')),
            matching: find.byType(IconViewer),
          ),
        )
        .controller;

    await tester.tap(find.byKey(const Key('nav-vocabulary')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-home')));
    await tester.pumpAndSettle();

    final after = tester
        .widget<IconViewer>(
          find.descendant(
            of: find.byKey(const Key('tab-icon-home')),
            matching: find.byType(IconViewer),
          ),
        )
        .controller;

    expect(identical(before, after), isTrue);
  });
}
