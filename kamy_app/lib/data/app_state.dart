import 'package:flutter/foundation.dart';

import 'api_client.dart';

class WordInput {
  const WordInput({
    required this.language,
    required this.word,
    required this.meaning,
    required this.example,
  });

  final String language;
  final String word;
  final String meaning;
  final String example;

  Map<String, dynamic> toJson() {
    return {
      'language': language,
      'word': word,
      'meaning': meaning,
      'example': example,
    };
  }
}

class WordSnapshot {
  const WordSnapshot({
    required this.id,
    required this.addedOn,
    required this.language,
    required this.word,
    required this.meaning,
    required this.example,
  });

  final int id;
  final String addedOn;
  final String language;
  final String word;
  final String meaning;
  final String example;

  factory WordSnapshot.fromJson(Map<String, dynamic> json) {
    return WordSnapshot(
      id: _readInt(json, 'id'),
      addedOn: _readString(json, 'added_on'),
      language: _readString(json, 'language'),
      word: _readString(json, 'word'),
      meaning: _readString(json, 'meaning'),
      example: _readString(json, 'example'),
    );
  }
}

class ProtectSnapshot {
  const ProtectSnapshot({
    required this.month,
    required this.used,
    required this.remaining,
    required this.limit,
  });

  final String month;
  final int used;
  final int remaining;
  final int limit;

  factory ProtectSnapshot.fromJson(Map<String, dynamic> json) {
    return ProtectSnapshot(
      month: _readString(json, 'month'),
      used: _readInt(json, 'used'),
      remaining: _readInt(json, 'remaining'),
      limit: _readInt(json, 'limit'),
    );
  }
}

class DaySnapshot {
  const DaySnapshot({
    required this.date,
    required this.story,
    required this.wordIds,
    required this.words,
  });

  final String date;
  final String story;
  final List<int> wordIds;
  final List<WordSnapshot> words;

  factory DaySnapshot.fromJson(Map<String, dynamic> json) {
    return DaySnapshot(
      date: _readString(json, 'date'),
      story: _readOptionalString(json, 'story'),
      wordIds: _readIntList(json, 'word_ids'),
      words: _readList(json, 'words')
          .map((item) => WordSnapshot.fromJson(_readObject(item, 'words[]')))
          .toList(growable: false),
    );
  }
}

class QuizSnapshot {
  const QuizSnapshot({
    required this.prompt,
    required this.sourceDate,
  });

  final String prompt;
  final String sourceDate;

  factory QuizSnapshot.fromJson(Map<String, dynamic> json) {
    return QuizSnapshot(
      prompt: _readString(json, 'prompt'),
      sourceDate: _readString(json, 'source_date'),
    );
  }
}

class DebtSnapshot {
  const DebtSnapshot({
    required this.word,
    required this.example,
    required this.sourceDate,
    required this.failedOn,
  });

  final String word;
  final String example;
  final String sourceDate;
  final String failedOn;

  factory DebtSnapshot.fromJson(Map<String, dynamic> json) {
    return DebtSnapshot(
      word: _readString(json, 'word'),
      example: _readString(json, 'example'),
      sourceDate: _readString(json, 'source_date'),
      failedOn: _readString(json, 'failed_on'),
    );
  }
}

class ArchivedDebtSnapshot {
  const ArchivedDebtSnapshot({
    required this.word,
    required this.example,
    required this.sourceDate,
    required this.failedOn,
    required this.archivedOn,
  });

  final String word;
  final String example;
  final String sourceDate;
  final String failedOn;
  final String archivedOn;

  factory ArchivedDebtSnapshot.fromJson(Map<String, dynamic> json) {
    return ArchivedDebtSnapshot(
      word: _readString(json, 'word'),
      example: _readString(json, 'example'),
      sourceDate: _readString(json, 'source_date'),
      failedOn: _readString(json, 'failed_on'),
      archivedOn: _readString(json, 'archived_on'),
    );
  }
}

class AppState {
  const AppState({
    required this.date,
    required this.streak,
    required this.protect,
    required this.words,
    required this.day,
    required this.quiz,
    required this.debts,
    required this.archive,
  });

  final String date;
  final int streak;
  final ProtectSnapshot protect;
  final List<WordSnapshot> words;
  final DaySnapshot? day;
  final QuizSnapshot? quiz;
  final List<DebtSnapshot> debts;
  final List<ArchivedDebtSnapshot> archive;

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      date: _readString(json, 'date'),
      streak: _readInt(json, 'streak'),
      protect: ProtectSnapshot.fromJson(_readObject(json['protect'], 'protect')),
      words: _readList(json, 'words')
          .map((item) => WordSnapshot.fromJson(_readObject(item, 'words[]')))
          .toList(growable: false),
      day: json['day'] == null
          ? null
          : DaySnapshot.fromJson(_readObject(json['day'], 'day')),
      quiz: json['quiz'] == null
          ? null
          : QuizSnapshot.fromJson(_readObject(json['quiz'], 'quiz')),
      debts: _readList(json, 'debts')
          .map((item) => DebtSnapshot.fromJson(_readObject(item, 'debts[]')))
          .toList(growable: false),
      archive: _readList(json, 'archive')
          .map(
            (item) =>
                ArchivedDebtSnapshot.fromJson(_readObject(item, 'archive[]')),
          )
          .toList(growable: false),
    );
  }
}

class AppStateController extends ChangeNotifier {
  AppStateController(this._apiClient);

  final ApiClient _apiClient;

  AppState? _state;
  String? _error;
  bool _isLoading = false;

  AppState? get state => _state;
  String? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> refresh() {
    return _run(_apiClient.fetchState);
  }

  Future<void> addWord({
    required String date,
    required WordInput word,
  }) {
    return _run(() {
      return _apiClient.addWord(date: date, word: word);
    });
  }

  Future<void> saveRangkai({
    required String date,
    required List<int> wordIds,
    required String story,
  }) {
    return _run(() {
      return _apiClient.saveRangkai(
        date: date,
        wordIds: wordIds,
        story: story,
      );
    });
  }

  Future<void> answerQuiz({required String answer}) {
    return _run(() {
      return _apiClient.answerQuiz(answer: answer);
    });
  }

  Future<void> _run(Future<AppState> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _state = await action();
    } on ApiException catch (exception) {
      _error = exception.message;
    } catch (_) {
      _error = 'Terjadi kesalahan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

String _readString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw FormatException('$key harus berupa teks.');
  }
  return value;
}

String _readOptionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return '';
  }
  return _readString(json, key);
}

int _readInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('$key harus berupa bilangan.');
  }
  return value;
}

List<int> _readIntList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! List<dynamic>) {
    throw FormatException('$key harus berupa daftar.');
  }
  return value
      .map((item) {
        if (item is! int) {
          throw FormatException('$key harus berupa daftar bilangan.');
        }
        return item;
      })
      .toList(growable: false);
}

List<dynamic> _readList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! List<dynamic>) {
    throw FormatException('$key harus berupa daftar.');
  }
  return value;
}

Map<String, dynamic> _readObject(Object? value, String label) {
  if (value is! Map<String, dynamic>) {
    throw FormatException('$label harus berupa objek.');
  }
  return value;
}
