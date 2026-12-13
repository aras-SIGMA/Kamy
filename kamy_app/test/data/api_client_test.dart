import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';

void main() {
  test('fetchState mengurai pustaka, protect, dan state Rangkai', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/state');

        return _jsonResponse(_stateJson());
      }),
    );

    final state = await client.fetchState();

    expect(state.date, '2026-12-13');
    expect(state.streak, 3);
    expect(state.protect.remaining, 2);
    expect(state.words.single.word, 'serendipity');
    expect(state.words.single.language, 'Inggris');
    expect(state.words.single.meaning, 'kebetulan bahagia');
    expect(state.words.single.example, 'I found serendipity.');
    expect(state.day?.story, 'Satu cerita.');
    expect(state.day?.wordIds, [1]);
    expect(state.day?.words.single.word, 'serendipity');
    expect(state.quiz?.prompt, 'I found ____.');
    expect(state.debts.single.example, 'I tried serendipity.');
    expect(state.archive.single.example, 'I saw serendipity.');
  });

  test('fetchState mengirim tanggal lokal perangkat sebagai header', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.headers['x-local-date'], '2026-12-14');
        return _jsonResponse(_stateJson());
      }),
      now: () => DateTime(2026, 12, 14, 1),
    );

    await client.fetchState();
  });

  test('fetchState menerima state kosong', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        return _jsonResponse(_emptyStateJson());
      }),
    );

    final state = await client.fetchState();

    expect(state.day, isNull);
    expect(state.quiz, isNull);
    expect(state.words, isEmpty);
    expect(state.debts, isEmpty);
    expect(state.archive, isEmpty);
    expect(state.protect.remaining, 5);
  });

  test('addWord mengirim satu kata ke PUT /days/{date}', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/days/2026-12-13');
        expect(request.headers['content-type'], 'application/json');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {
          'word': {
            'language': '日本語',
            'word': '偶然',
            'meaning': 'kebetulan',
            'example': '偶然に会った。',
          },
        });

        return _jsonResponse(_stateJson());
      }),
    );

    final state = await client.addWord(
      date: '2026-12-13',
      word: const WordInput(
        language: '日本語',
        word: '偶然',
        meaning: 'kebetulan',
        example: '偶然に会った。',
      ),
    );

    expect(state.date, '2026-12-13');
  });

  test('saveRangkai mengirim pilihan kata dan cerita ke PUT /days/{date}', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.path, '/api/days/2026-12-13');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {
          'word_ids': [1, 2],
          'story': 'Cerita dari dua kata.',
        });

        return _jsonResponse(_stateJson());
      }),
    );

    final state = await client.saveRangkai(
      date: '2026-12-13',
      wordIds: const [1, 2],
      story: 'Cerita dari dua kata.',
    );

    expect(state.day?.story, 'Satu cerita.');
  });

  test('answerQuiz mengirim jawaban ke POST /quiz/answer', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/quiz/answer');
        expect(jsonDecode(request.body), {'answer': 'serendipity'});
        return _jsonResponse(_stateJson());
      }),
    );

    final state = await client.answerQuiz(answer: 'serendipity');

    expect(state.quiz?.prompt, 'I found ____.');
  });

  test('error 422 memakai pesan dari server', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        return _jsonResponse(
          {'message': 'Belum ada tes untuk hari ini.'},
          statusCode: 422,
        );
      }),
    );

    await expectLater(
      client.answerQuiz(answer: 'serendipity'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Belum ada tes untuk hari ini.',
        ),
      ),
    );
  });

  test('respons bukan JSON menghasilkan ApiException', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        return http.Response('<html>error</html>', 200);
      }),
    );

    await expectLater(
      client.fetchState(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Respons API tidak valid.',
        ),
      ),
    );
  });

  test('gagal koneksi dibungkus ApiException', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        throw http.ClientException('Connection failed');
      }),
    );

    await expectLater(
      client.fetchState(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Tidak dapat terhubung ke server.',
        ),
      ),
    );
  });
}

http.Response _jsonResponse(Object body, {int statusCode = 200}) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

Map<String, dynamic> _emptyStateJson() {
  return {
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
  };
}

Map<String, dynamic> _stateJson() {
  return {
    'date': '2026-12-13',
    'streak': 3,
    'protect': {
      'month': '2026-12',
      'used': 3,
      'remaining': 2,
      'limit': 5,
    },
    'words': [
      {
        'id': 1,
        'added_on': '2026-12-13',
        'language': 'Inggris',
        'word': 'serendipity',
        'meaning': 'kebetulan bahagia',
        'example': 'I found serendipity.',
      },
    ],
    'day': {
      'date': '2026-12-13',
      'story': 'Satu cerita.',
      'word_ids': [1],
      'words': [
        {
          'id': 1,
          'added_on': '2026-12-13',
          'language': 'Inggris',
          'word': 'serendipity',
          'meaning': 'kebetulan bahagia',
          'example': 'I found serendipity.',
        },
      ],
    },
    'quiz': {
      'prompt': 'I found ____.',
      'source_date': '2026-12-13',
    },
    'debts': [
      {
        'word': 'serendipity',
        'example': 'I tried serendipity.',
        'source_date': '2026-12-10',
        'failed_on': '2026-12-12',
      },
    ],
    'archive': [
      {
        'word': 'serendipity',
        'example': 'I saw serendipity.',
        'source_date': '2026-12-01',
        'failed_on': '2026-12-02',
        'archived_on': '2026-12-05',
      },
    ],
  };
}
