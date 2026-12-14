import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kamy_app/data/api_client.dart';
import 'package:kamy_app/data/app_state.dart';
import 'package:kamy_app/screens/vocabulary_screen.dart';

void main() {
  testWidgets('Kosakata menampilkan daftar bahasa dan progres', (tester) async {
    final controller = _controller();
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('screen-kosakata')), findsOneWidget);
    expect(find.byKey(const Key('vocabulary-progress')), findsOneWidget);
    expect(find.textContaining('3 dari 5 kata hari ini'), findsOneWidget);
    expect(find.textContaining('Sisa protect 2 dari 5'), findsOneWidget);
    expect(find.byKey(const Key('language-card-Inggris')), findsOneWidget);
    expect(find.byKey(const Key('language-card-日本語')), findsOneWidget);
    expect(find.byKey(const Key('word-card-1')), findsNothing);
    expect(find.byKey(const Key('add-language')), findsOneWidget);
  });

  testWidgets('Ketuk bahasa menampilkan kartu dan modal detail', (
    tester,
  ) async {
    final controller = _controller();
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('language-card-Inggris'));

    expect(find.byKey(const Key('language-page-Inggris')), findsOneWidget);
    expect(find.byKey(const Key('word-card-1')), findsOneWidget);
    expect(find.textContaining('serendipity'), findsOneWidget);

    await _tapKey(tester, const Key('word-card-1'));

    expect(find.byKey(const Key('word-detail-dialog')), findsOneWidget);
    expect(_textOf(tester, const Key('detail-meaning')), 'arti 1');
    expect(_textOf(tester, const Key('detail-example')), 'Contoh 1.');

    await _tapKey(tester, const Key('close-detail'));
    expect(find.byKey(const Key('word-detail-dialog')), findsNothing);
  });

  testWidgets('Popup tambah kata memakai bahasa yang dipilih', (tester) async {
    Map<String, dynamic>? sentBody;
    final controller = _controller(onPut: (body) => sentBody = body);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('language-card-Inggris'));
    await _tapKey(tester, const Key('add-word'));

    expect(find.byKey(const Key('add-word-dialog')), findsOneWidget);
    expect(_fieldText(tester, const Key('field-language')), 'Inggris');

    await tester.enterText(find.byKey(const Key('field-word')), 'newbie');
    await tester.enterText(find.byKey(const Key('field-meaning')), 'pemula');
    await tester.enterText(
      find.byKey(const Key('field-example')),
      'I am a newbie.',
    );
    await _tapKey(tester, const Key('save-word'));

    expect(sentBody, {
      'word': {
        'language': 'Inggris',
        'word': 'newbie',
        'meaning': 'pemula',
        'example': 'I am a newbie.',
      },
    });
    expect(find.byKey(const Key('add-word-dialog')), findsNothing);
    expect(find.text('Kata tersimpan.'), findsOneWidget);
  });

  testWidgets('Bahasa baru bisa ditambahkan dari daftar', (tester) async {
    Map<String, dynamic>? sentBody;
    final controller = _controller(onPut: (body) => sentBody = body);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('add-language'));

    expect(_fieldText(tester, const Key('field-language')), isEmpty);

    await tester.enterText(find.byKey(const Key('field-language')), 'Spanish');
    await tester.enterText(find.byKey(const Key('field-word')), 'hola');
    await tester.enterText(find.byKey(const Key('field-meaning')), 'halo');
    await tester.enterText(
      find.byKey(const Key('field-example')),
      'Hola, amigo.',
    );
    await _tapKey(tester, const Key('save-word'));

    expect(sentBody, {
      'word': {
        'language': 'Spanish',
        'word': 'hola',
        'meaning': 'halo',
        'example': 'Hola, amigo.',
      },
    });
    expect(find.byKey(const Key('add-word-dialog')), findsNothing);
    expect(find.text('Kata tersimpan.'), findsOneWidget);
  });

  testWidgets('Kosakata menolak kolom yang belum lengkap', (tester) async {
    var called = false;
    final controller = _controller(onPut: (_) => called = true);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    await _tapKey(tester, const Key('add-language'));
    await tester.enterText(find.byKey(const Key('field-word')), '偶然');
    await _tapKey(tester, const Key('save-word'));

    expect(called, isFalse);
    expect(find.byKey(const Key('word-error')), findsOneWidget);
    expect(find.text('Lengkapi semua kolom.'), findsOneWidget);
  });

  testWidgets('Pesan sukses lama hilang saat penyimpanan gagal', (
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
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> fillAndSave(String word) async {
      await _tapKey(tester, const Key('add-language'));
      await tester.enterText(
        find.byKey(const Key('field-language')),
        'Inggris',
      );
      await tester.enterText(find.byKey(const Key('field-word')), word);
      await tester.enterText(find.byKey(const Key('field-meaning')), 'arti');
      await tester.enterText(find.byKey(const Key('field-example')), 'Contoh.');
      await _tapKey(tester, const Key('save-word'));
    }

    await fillAndSave('alpha');
    expect(find.text('Kata tersimpan.'), findsOneWidget);

    await _tapKey(tester, const Key('back-to-languages'));

    await fillAndSave('beta');
    expect(find.text('Kata tersimpan.'), findsNothing);
    expect(find.byKey(const Key('word-error')), findsOneWidget);
    expect(find.textContaining('Gagal menyimpan.'), findsOneWidget);
  });

  testWidgets('Kosakata menampilkan keadaan kosong', (tester) async {
    final controller = _controller(empty: true);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada kosakata.'), findsOneWidget);
    expect(find.textContaining('0 dari 5 kata hari ini'), findsOneWidget);
    expect(find.byKey(const Key('add-language')), findsOneWidget);
  });

  testWidgets('Teks kosakata memakai font Manrope', (tester) async {
    final controller = _controller();
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VocabularyScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      _fontFamilyOf(
        tester,
        find.text('Pilih bahasa untuk melihat kosakatanya.'),
      ),
      'Manrope',
    );

    await _tapKey(tester, const Key('language-card-Inggris'));

    expect(_fontFamilyOf(tester, find.text('serendipity')), 'Manrope');
    expect(_fontFamilyOf(tester, find.text('arti 1')), 'Manrope');

    await _tapKey(tester, const Key('word-card-1'));

    expect(
      _fontFamilyOf(tester, find.byKey(const Key('detail-meaning'))),
      'Manrope',
    );
    expect(
      _fontFamilyOf(tester, find.byKey(const Key('detail-example'))),
      'Manrope',
    );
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
      {
        'id': 4,
        'added_on': '2026-12-12',
        'language': '日本語',
        'word': '偶然',
        'meaning': 'kebetulan',
        'example': '偶然に会った。',
      },
    ],
    'day': null,
    'quiz': null,
    'debts': [],
    'archive': [],
  };
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String _fieldText(WidgetTester tester, Key key) {
  return tester.widget<TextField>(find.byKey(key)).controller?.text ?? '';
}

String? _textOf(WidgetTester tester, Key key) {
  return tester.widget<Text>(find.byKey(key)).data;
}

String? _fontFamilyOf(WidgetTester tester, Finder finder) {
  return tester.widget<Text>(finder).style?.fontFamily;
}
