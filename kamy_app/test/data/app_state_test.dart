import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';

void main() {
  test('refresh menyimpan state terbaru', () async {
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          return _stateResponse(streak: 4);
        }),
      ),
    );

    await controller.refresh();

    expect(controller.state?.streak, 4);
    expect(controller.state?.protect.remaining, 5);
    expect(controller.error, isNull);
    expect(controller.isLoading, isFalse);
  });

  test('refresh gagal tidak melempar dan menyimpan pesan error', () async {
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

    expect(controller.state, isNull);
    expect(controller.error, 'Server sedang gangguan.');
    expect(controller.isLoading, isFalse);
  });

  test('error dihapus saat refresh berikutnya berhasil', () async {
    var calls = 0;
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          calls += 1;
          if (calls == 1) {
            return http.Response(
              jsonEncode({'message': 'Gagal.'}),
              500,
              headers: {'content-type': 'application/json'},
            );
          }
          return _stateResponse(streak: 1);
        }),
      ),
    );

    await controller.refresh();
    expect(controller.error, 'Gagal.');

    await controller.refresh();

    expect(controller.error, isNull);
    expect(controller.state?.streak, 1);
  });

  test('addWord memperbarui state dari respons', () async {
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          expect(request.method, 'PUT');
          return _stateResponse(streak: 2);
        }),
      ),
    );

    await controller.addWord(
      date: '2026-12-13',
      word: const WordInput(
        language: 'Inggris',
        word: 'serendipity',
        meaning: 'kebetulan bahagia',
        example: 'I found serendipity.',
      ),
    );

    expect(controller.state?.streak, 2);
    expect(controller.error, isNull);
  });

  test('saveRangkai memperbarui state dari respons', () async {
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          expect(request.method, 'PUT');
          return _stateResponse(streak: 2);
        }),
      ),
    );

    await controller.saveRangkai(
      date: '2026-12-13',
      wordIds: const [1],
      story: 'Cerita.',
    );

    expect(controller.state?.streak, 2);
    expect(controller.error, isNull);
  });

  test('answerQuiz gagal tidak melempar dan mempertahankan state lama', () async {
    final controller = AppStateController(
      ApiClient(
        httpClient: MockClient((request) async {
          if (request.method == 'GET') {
            return _stateResponse(streak: 5);
          }
          return http.Response(
            jsonEncode({'message': 'Belum ada tes untuk hari ini.'}),
            422,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );
    await controller.refresh();

    await controller.answerQuiz(answer: 'serendipity');

    expect(controller.state?.streak, 5);
    expect(controller.error, 'Belum ada tes untuk hari ini.');
  });
}

http.Response _stateResponse({required int streak}) {
  return http.Response(
    jsonEncode({
      'date': '2026-12-13',
      'streak': streak,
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
}
