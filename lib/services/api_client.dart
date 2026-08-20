import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// Thrown whenever the backend returns a non-2xx response, carrying the
/// human-readable message the same way the React app's `api.js` did.
class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}

/// This is the Dart equivalent of `frontend/src/services/api.js`.
///
/// Responsibilities:
///  - remembers the JWT token (in SharedPreferences, the mobile version of
///    localStorage) and attaches it as `Authorization: Bearer <token>`
///  - builds the full URL from AppConfig.baseUrl + path
///  - decodes JSON responses, throws ApiException with a readable message
///    on failure, exactly like the web app's error handling did.
class ApiClient {
  static const _tokenKey = 'crosscheck_token';
  static const _userKey = 'crosscheck_user';

  Future<String?> get token async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<Map<String, dynamic>?> get savedUser async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// Updates just the cached user profile (e.g. after editing the profile
  /// screen) without touching the saved auth token.
  Future<void> updateStoredUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<Map<String, String>> _headers({bool json = true}) async {
    final t = await token;
    return {
      if (json) 'Content-Type': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  Uri _uri(String path) => Uri.parse('${AppConfig.baseUrl}$path');

  void _log(String label, Object? data) {
    if (AppConfig.debugLogging) {
      // ignore: avoid_print
      print('[CrossCheck API] $label: $data');
    }
  }

  dynamic _handle(http.Response res) {
    _log('status ${res.request?.url}', res.statusCode);
    if (res.statusCode == 204) return null;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String message = 'Request failed (${res.statusCode})';
      if (res.body.isNotEmpty) {
        try {
          final payload = jsonDecode(res.body);
          message = payload['message'] ?? payload['error'] ?? payload['detail'] ?? message;
        } catch (_) {
          message = res.body;
        }
      }
      throw ApiException(message, res.statusCode);
    }
    final contentType = res.headers['content-type'] ?? '';
    if (contentType.contains('application/json')) {
      if (res.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(res.bodyBytes));
    }
    return res.bodyBytes; // binary (e.g. PDF report)
  }

  Future<dynamic> get(String path) async {
    final res = await http.get(_uri(path), headers: await _headers());
    return _handle(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await http.post(_uri(path),
        headers: await _headers(), body: body == null ? null : jsonEncode(body));
    return _handle(res);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final res = await http.put(_uri(path),
        headers: await _headers(), body: body == null ? null : jsonEncode(body));
    return _handle(res);
  }

  Future<dynamic> delete(String path) async {
    final res = await http.delete(_uri(path), headers: await _headers());
    return _handle(res);
  }

  /// Multipart upload used for candidate documents.
  Future<dynamic> uploadFile(String path,
      {required List<int> bytes, required String filename, required Map<String, String> fields}) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.headers.addAll(await _headers(json: false));
    fields.forEach((key, value) => request.fields[key] = value);
    request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    return _handle(res);
  }
}
