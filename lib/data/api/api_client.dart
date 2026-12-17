import 'dart:convert';

import 'package:http/http.dart' as http;

// Base URL of the backend.
// Override with: flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Small HTTP wrapper around the Kasani Fish API.
class ApiClient {
  ApiClient({String? baseUrl}) : baseUrl = baseUrl ?? apiBaseUrl;

  static final ApiClient instance = ApiClient();

  final String baseUrl;
  String? token;

  /// App language sent as Accept-Language so API texts come translated.
  String language = 'en';

  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept-Language': language,
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path, Map<String, String>? query) {
    final Uri base = Uri.parse('$baseUrl$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final http.Response res = await _send(
      () => http.get(_uri(path, query), headers: _headers),
    );
    return _decode(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final http.Response res = await _send(
      () => http.post(
        _uri(path, null),
        headers: _headers,
        body: jsonEncode(body ?? {}),
      ),
    );
    return _decode(res);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final http.Response res = await _send(
      () => http.put(
        _uri(path, null),
        headers: _headers,
        body: jsonEncode(body ?? {}),
      ),
    );
    return _decode(res);
  }

  Future<dynamic> delete(String path) async {
    final http.Response res = await _send(
      () => http.delete(_uri(path, null), headers: _headers),
    );
    return _decode(res);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } catch (_) {
      throw ApiException(language == 'fr' ? 'Pas de connexion avec le serveur' : 'No connection with server');
    }
  }

  dynamic _decode(http.Response res) {
    final String text = utf8.decode(res.bodyBytes);
    final dynamic data = text.isEmpty ? null : jsonDecode(text);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;
    final String message = data is Map && data['error'] != null
        ? data['error'].toString()
        : (language == 'fr' ? 'Erreur du serveur' : 'Server error');
    throw ApiException(message, statusCode: res.statusCode);
  }
}