import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';
import 'package:kamy_app/screens/vocabulary_screen.dart';

void main() {
  testWidgets('Kosakata menampilkan form, progres, protect, dan pustaka', (
    tester,
  ) async {
    final controller = _controller();
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: VocabularyScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('screen-kosakata')), findsOneWidget);
    expect(find.byKey(const Key('vocabulary-progress')), findsOneWidget);
    expect(find.textContaining('3 dari 5 kata hari ini'), findsOneWidget);
    expect(find.textContaining('Sisa protect 2 dari 5'), findsOneWidget);
    expect(find.byKey(const Key('field-language')), findsOneWidget);
    expect(find.byKey(const Key('field-word')), findsOneWidget);
    expect(find.byKey(const Key('field-meaning')), findsOneWidget);
    expect(find.byKey(const Key('field-example')), findsOneWidget);
    expect(find.byKey(const Key('save-word')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('screen-kosakata')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word-item-1')), findsOneWidget);
    expect(find.textContaining('serendipity'), findsWidgets);
  });

  testWidgets('Kosakata menyimpan satu kata lengkap', (tester) async {
    Map<String, dynamic>? sentBody;
    final controller = _controller(onPut: (body) => sentBody = body);

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: VocabularyScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('field-language')), '日本語');
    await tester.enterText(find.byKey(const Key('field-word')), '偶然');
    await tester.enterText(
      find.byKey(const Key('field-meaning')),
      'kebetulan',
    );
    await tester.enterText(
      find.byKey(const Key('field-example')),
      '偶然に会った。',
    );
    await tester.tap(find.byKey(const Key('save-word')));
    await tester.pumpAndSettle();

    expect(sentBody, {
      'word': {
        'language': '日本語',
        'word': '偶然',
        'meaning': 'kebetulan',
        'example': '偶然に会った。',
      },
    });
    expect(find.text('Kata tersimpan.'), findsOneWidget);
  });

  testWidgets('Kosakata menolak kolom yang belum lengkap', (tester) async {
    var called = false;
    final controller = _controller(onPut: (_) => called = true);

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: VocabularyScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('field-word')), '偶然');
    await tester.tap(find.byKey(const Key('save-word')));
    await tester.pumpAndSettle();

    expect(called, isFalse);
    expect(find.text('Lengkapi semua kolom.'), findsOneWidget);
  });

  testWidgets('Kosakata menghapus pesan sukses lama saat penyimpanan gagal', (
    tester,
  ) async {
    var puts = 0;
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          if (request.method == 'PUT') {
            puts += 1;
            if (puts == 2) {
              return http.Response(
                jsonEncode({'message': 'Gagal menyimpan.'}),
                422,
                headers: {'content-type': 'application/json'},
              );
            }
          }
          return http.Response(
            jsonEncode(_stateJson()),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: VocabularyScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    Future<void> fillAndSave() async {
      await tester.enterText(find.byKey(const Key('field-language')), 'Inggris');
      await tester.enterText(find.byKey(const Key('field-word')), 'alpha');
      await tester.enterText(find.byKey(const Key('field-meaning')), 'awal');
      await tester.enterText(find.byKey(const Key('field-example')), 'Alpha.');
      await tester.tap(find.byKey(const Key('save-word')));
      await tester.pumpAndSettle();
    }

    await fillAndSave();
    expect(find.text('Kata tersimpan.'), findsOneWidget);

    await fillAndSave();
    expect(find.text('Kata tersimpan.'), findsNothing);
    expect(find.textContaining('Gagal menyimpan.'), findsOneWidget);
  });

  testWidgets('Kosakata menampilkan keadaan kosong', (tester) async {
    final controller = _controller(empty: true);

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: VocabularyScreen(controller: controller))),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('screen-kosakata')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada kosakata.'), findsOneWidget);
    expect(find.textContaining('0 dari 5 kata hari ini'), findsOneWidget);
  });
}

AppStateController _controller({
  bool empty = false,
  void Function(Map<String, dynamic>)? onPut,
}) {
  return AppStateController(
    ApiClient(
      httpClient: MockClient((request) async {
        if (request.method == 'PUT') {
          onPut?.call(jsonDecode(request.body) as Map<String, dynamic>);
        }
        return http.Response(
          jsonEncode(empty ? _emptyStateJson() : _stateJson()),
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
    'streak': 1,
    'protect': {'month': '2026-12', 'used': 3, 'remaining': 2, 'limit': 5},
    'words': [
      for (var index = 1; index <= 3; index++)
        {
          'id': index,
          'added_on': '2026-12-13',
          'language': 'Inggris',
          'word': index == 1 ? 'serendipity' : 'word$index',
          'meaning': 'arti $index',
          'example': 'Contoh $index.',
        },
    ],
    'day': null,
    'quiz': null,
    'debts': [],
    'archive': [],
  };
}
