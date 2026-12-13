import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';
import 'package:kamy_app/screens/home_screen.dart';

void main() {
  testWidgets('Beranda menampilkan streak, progres, protect, utang, dan arsip', (
    tester,
  ) async {
    final controller = _controller();
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: HomeScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-streak')), findsOneWidget);
    expect(find.textContaining('Streak 4'), findsOneWidget);
    expect(find.byKey(const Key('home-progress')), findsOneWidget);
    expect(find.textContaining('2 dari 5 kata'), findsOneWidget);
    expect(find.textContaining('Sisa protect 3 dari 5'), findsOneWidget);
    expect(find.byKey(const Key('debts-section')), findsOneWidget);
    expect(find.byKey(const Key('archive-section')), findsOneWidget);

    await tester.tap(find.byKey(const Key('debts-section')));
    await tester.pumpAndSettle();
    expect(find.text('gamma'), findsWidgets);

    await tester.tap(find.byKey(const Key('archive-section')));
    await tester.pumpAndSettle();
    expect(find.text('delta'), findsWidgets);
  });

  testWidgets('Beranda menampilkan pesan error tanpa crash', (tester) async {
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({'message': 'Server sedang gangguan.'}),
            500,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: HomeScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-error')), findsOneWidget);
    expect(find.text('Server sedang gangguan.'), findsOneWidget);
    expect(find.textContaining('Streak'), findsNothing);
  });

  testWidgets('Beranda menampilkan keadaan kosong', (tester) async {
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode(_emptyStateJson()),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: HomeScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-empty')), findsOneWidget);
    expect(find.text('Belum ada kata tercatat hari ini.'), findsOneWidget);
  });
}

AppStateController _controller() {
  return AppStateController(
    ApiClient(
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode(_stateJson()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    ),
  );
}

Map<String, dynamic> _emptyStateJson() {
  return {
    'date': '2026-12-13',
    'streak': 0,
    'protect': {'month': '2026-12', 'used': 0, 'remaining': 5, 'limit': 5},
    'words': [],
    'day': null,
    'quiz': null,
    'debts': [],
    'archive': [],
  };
}

Map<String, dynamic> _stateJson() {
  return {
    'date': '2026-12-13',
    'streak': 4,
    'protect': {'month': '2026-12', 'used': 2, 'remaining': 3, 'limit': 5},
    'words': [
      {
        'id': 1,
        'added_on': '2026-12-13',
        'language': 'Inggris',
        'word': 'alpha',
        'meaning': 'awal',
        'example': 'Alpha example.',
      },
      {
        'id': 2,
        'added_on': '2026-12-13',
        'language': 'Inggris',
        'word': 'beta',
        'meaning': 'kedua',
        'example': 'Beta example.',
      },
    ],
    'day': null,
    'quiz': null,
    'debts': [
      {
        'word': 'gamma',
        'example': 'Gamma example.',
        'source_date': '2026-12-10',
        'failed_on': '2026-12-12',
      },
    ],
    'archive': [
      {
        'word': 'delta',
        'example': 'Delta example.',
        'source_date': '2026-12-01',
        'failed_on': '2026-12-02',
        'archived_on': '2026-12-05',
      },
    ],
  };
}
