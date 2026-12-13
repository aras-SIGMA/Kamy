import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';
import 'package:kamy_app/screens/rangkai_screen.dart';

void main() {
  testWidgets('Rangkai menampilkan pilihan kata, cerita, dan tes', (
    tester,
  ) async {
    final controller = _controller();
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RangkaiScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('screen-rangkai')), findsOneWidget);
    expect(find.byKey(const Key('word-option-1')), findsOneWidget);
    expect(find.byKey(const Key('field-story')), findsOneWidget);
    expect(find.byKey(const Key('save-story')), findsOneWidget);
    expect(find.byKey(const Key('quiz-section')), findsOneWidget);
    expect(find.text('Saya menemukan ____.'), findsOneWidget);
    expect(find.byKey(const Key('field-answer')), findsOneWidget);
    expect(find.byKey(const Key('submit-answer')), findsOneWidget);
  });

  testWidgets('Rangkai menyimpan cerita dari kata yang dipilih', (
    tester,
  ) async {
    Map<String, dynamic>? sentBody;
    final controller = _controller(onPut: (body) => sentBody = body);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RangkaiScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('word-option-1')));
    await tester.enterText(
      find.byKey(const Key('field-story')),
      'Saya menemukan serendipity.',
    );
    await tester.tap(find.byKey(const Key('save-story')));
    await tester.pumpAndSettle();

    expect(sentBody, {
      'word_ids': [1],
      'story': 'Saya menemukan serendipity.',
    });
    expect(find.text('Cerita tersimpan.'), findsOneWidget);
  });

  testWidgets('Rangkai mengirim jawaban dengan konfirmasi netral', (
    tester,
  ) async {
    Map<String, dynamic>? answerBody;
    final controller = _controller(
      onAnswer: (body) => answerBody = body,
    );
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RangkaiScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('field-answer')), 'serendipity');
    await tester.ensureVisible(find.byKey(const Key('submit-answer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submit-answer')));
    await tester.pumpAndSettle();

    expect(answerBody, {'answer': 'serendipity'});
    expect(find.text('Jawaban dikirim.'), findsOneWidget);
  });

  testWidgets('Rangkai menghapus pesan sukses lama saat cerita gagal', (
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
                jsonEncode({'message': 'Gagal menyimpan cerita.'}),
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
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RangkaiScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('word-option-1')));
    await tester.enterText(find.byKey(const Key('field-story')), 'Cerita.');
    await tester.tap(find.byKey(const Key('save-story')));
    await tester.pumpAndSettle();
    expect(find.text('Cerita tersimpan.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('save-story')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-story')));
    await tester.pumpAndSettle();

    expect(find.text('Cerita tersimpan.'), findsNothing);
    await tester.drag(
      find.byKey(const Key('screen-rangkai')),
      const Offset(0, 1000),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal menyimpan cerita.'), findsOneWidget);
  });

  testWidgets('Rangkai menghapus konfirmasi lama saat jawaban gagal', (
    tester,
  ) async {
    var answers = 0;
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          if (request.url.path == '/api/quiz/answer') {
            answers += 1;
            if (answers == 2) {
              return http.Response(
                jsonEncode({'message': 'Gagal mengirim jawaban.'}),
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
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RangkaiScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    Future<void> submit() async {
      await tester.enterText(find.byKey(const Key('field-answer')), 'serendipity');
      await tester.ensureVisible(find.byKey(const Key('submit-answer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('submit-answer')));
      await tester.pumpAndSettle();
    }

    await submit();
    expect(find.text('Jawaban dikirim.'), findsOneWidget);

    await submit();
    expect(find.text('Jawaban dikirim.'), findsNothing);
    await tester.drag(
      find.byKey(const Key('screen-rangkai')),
      const Offset(0, 1000),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal mengirim jawaban.'), findsOneWidget);
  });

  testWidgets('Rangkai menampilkan keadaan kosong', (tester) async {
    final controller = _controller(empty: true);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RangkaiScreen(controller: controller))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada kata untuk dirangkai.'), findsOneWidget);
    expect(find.text('Simpan cerita untuk membuka tes.'), findsOneWidget);
  });
}

AppStateController _controller({
  bool empty = false,
  void Function(Map<String, dynamic>)? onPut,
  void Function(Map<String, dynamic>)? onAnswer,
}) {
  return AppStateController(
    ApiClient(
      httpClient: MockClient((request) async {
        if (request.method == 'PUT') {
          onPut?.call(jsonDecode(request.body) as Map<String, dynamic>);
        }
        if (request.url.path == '/api/quiz/answer') {
          onAnswer?.call(jsonDecode(request.body) as Map<String, dynamic>);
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
    'protect': {'month': '2026-12', 'used': 0, 'remaining': 5, 'limit': 5},
    'words': [
      {
        'id': 1,
        'added_on': '2026-12-13',
        'language': 'Inggris',
        'word': 'serendipity',
        'meaning': 'kebetulan bahagia',
        'example': 'I found serendipity.',
      },
      {
        'id': 2,
        'added_on': '2026-12-13',
        'language': '日本語',
        'word': '偶然',
        'meaning': 'kebetulan',
        'example': '偶然に会った。',
      },
    ],
    'day': null,
    'quiz': {
      'word': 'serendipity',
      'prompt': 'Saya menemukan ____.',
      'source_date': '2026-12-13',
    },
    'debts': [],
    'archive': [],
  };
}
