import 'dart:convert';
import 'dart:io';
import 'api_client.dart';

export 'api_client.dart' show ApiException;

/// ---------------------------------------------------------------------
/// LIVE BACKEND MODE
/// ---------------------------------------------------------------------
/// This is a thin wrapper around [ApiClient] that talks to the real
/// CrossCheck Go backend (see /backend in the project root). It keeps
/// the exact same method names/signatures every screen and provider in
/// this app already calls, so no screen needed to change — only where
/// the data comes from.
///
/// There is no mock/in-memory data here anymore. If the backend isn't
/// reachable (wrong AppConfig.baseUrl, backend not running, etc.) every
/// call below will throw an [ApiException] the same way a failed HTTP
/// request always did.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  final ApiClient _client = ApiClient();

  // ---------------------------------------------------------------------
  // Session (SharedPreferences-backed, so login persists app restarts)
  // ---------------------------------------------------------------------
  Future<void> saveSession(String token, Map<String, dynamic> user) =>
      _client.saveSession(token, user);

  Future<void> clearSession() => _client.clearSession();

  Future<Map<String, dynamic>?> get storedUser => _client.savedUser;

  Future<void> updateStoredUser(Map<String, dynamic> user) =>
      _client.updateStoredUser(user);

  // ---------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------
  Future<Map<String, dynamic>> register(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/auth/register', body: body));

  Future<Map<String, dynamic>> login(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/auth/login', body: body));

  Future<Map<String, dynamic>> forgot(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/auth/forgot', body: body));

  // ---------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------
  Future<Map<String, dynamic>> profile() async =>
      Map<String, dynamic>.from(await _client.get('/profile'));

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.put('/profile', body: body));

  // ---------------------------------------------------------------------
  // Dashboard
  // ---------------------------------------------------------------------
  Future<Map<String, dynamic>> dashboard() async =>
      Map<String, dynamic>.from(await _client.get('/dashboard'));

  // ---------------------------------------------------------------------
  // Candidates
  // ---------------------------------------------------------------------
  Future<List<dynamic>> candidates({String search = '', String risk = ''}) async {
    final params = <String, String>{};
    if (search.isNotEmpty) params['search'] = search;
    if (risk.isNotEmpty) params['risk'] = risk;
    final query = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    return List<dynamic>.from(await _client.get('/candidates$query'));
  }

  Future<Map<String, dynamic>> candidate(String id) async =>
      Map<String, dynamic>.from(await _client.get('/candidates/$id'));

  Future<Map<String, dynamic>> createCandidate(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/candidates', body: body));

  Future<Map<String, dynamic>> updateCandidate(String id, Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.put('/candidates/$id', body: body));

  Future<void> deleteCandidate(String id) => _client.delete('/candidates/$id');

  Future<Map<String, dynamic>> verify(String id, Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/candidates/$id/verify', body: body));

  Future<Map<String, dynamic>> hire(String id) async =>
      Map<String, dynamic>.from(await _client.post('/candidates/$id/hire'));

  Future<Map<String, dynamic>> verifyOffer(String id, Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/candidates/$id/verify-offer', body: body));

  Future<Map<String, dynamic>> uploadDocument(String id, String type, File file) async {
    final bytes = await file.readAsBytes();
    final result = await _client.uploadFile(
      '/candidates/$id/documents',
      bytes: bytes,
      filename: file.path.split(Platform.pathSeparator).last,
      fields: {'type': type},
    );
    return Map<String, dynamic>.from(result);
  }

  // ---------------------------------------------------------------------
  // Reports
  // ---------------------------------------------------------------------
  Future<List<int>> report(String id) async {
    final result = await _client.get('/candidates/$id/report');
    if (result is List<int>) return result;
    // The client only returns raw bytes when the response wasn't JSON;
    // if we somehow got JSON back, fall back to encoding it so callers
    // that expect bytes still get something sensible.
    return utf8.encode(jsonEncode(result));
  }

  // ---------------------------------------------------------------------
  // Notifications / Audit
  // ---------------------------------------------------------------------
  Future<List<dynamic>> notifications() async =>
      List<dynamic>.from(await _client.get('/notifications'));

  Future<List<dynamic>> audits() async =>
      List<dynamic>.from(await _client.get('/audit'));

  // ---------------------------------------------------------------------
  // Admin
  // ---------------------------------------------------------------------
  Future<List<dynamic>> users() async =>
      List<dynamic>.from(await _client.get('/admin/users'));

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _client.post('/admin/users', body: body));
}
