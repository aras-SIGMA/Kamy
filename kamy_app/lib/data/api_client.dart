import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_state.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    this.baseUrl = defaultBaseUrl,
    DateTime Function()? now,
  })  : _http = httpClient ?? http.Client(),
        _now = now ?? DateTime.now;

  static const defaultBaseUrl = 'http://localhost:8000/api';

  final http.Client _http;
  final DateTime Function() _now;
  final String baseUrl;

  Future<AppState> fetchState() {
    return _request('GET', '/state');
  }

  Future<AppState> addWord({
    required String date,
    required WordInput word,
  }) {
    return _request('PUT', '/days/$date', body: {'word': word.toJson()});
  }

  Future<AppState> saveRangkai({
    required String date,
    required List<int> wordIds,
    required String story,
  }) {
    return _request('PUT', '/days/$date', body: {
      'word_ids': wordIds,
      'story': story,
    });
  }

  Future<AppState> answerQuiz({required String answer}) {
    return _request('POST', '/quiz/answer', body: {'answer': answer});
  }

  Future<AppState> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json'
      ..headers['X-Local-Date'] = _formatLocalDate(_now());
    if (body != null) {
      request.body = jsonEncode(body);
    }

    late http.Response response;
    try {
      response = await http.Response.fromStream(await _http.send(request));
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung ke server.');
    }

    return _parse(response.body, response.statusCode);
  }

  String _formatLocalDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  AppState _parse(String body, int statusCode) {
    final decoded = _decode(body);

    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(_errorMessage(decoded, statusCode));
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Respons API tidak valid.');
    }

    try {
      return AppState.fromJson(decoded);
    } on FormatException {
      throw const ApiException('Respons API tidak valid.');
    }
  }

  Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const ApiException('Respons API tidak valid.');
    }
  }

  String _errorMessage(Object? decoded, int statusCode) {
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return 'Server gagal memproses permintaan ($statusCode).';
  }
}
