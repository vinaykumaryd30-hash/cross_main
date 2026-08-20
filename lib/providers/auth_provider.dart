import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? user;
  bool initializing = true;

  final _api = ApiService.instance;

  AuthProvider() {
    _restore();
  }

  Future<void> _restore() async {
    final stored = await _api.storedUser;
    if (stored != null) user = AppUser.fromJson(stored);
    initializing = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final data = await _api.login({'email': email, 'password': password});
    await _api.saveSession(data['token'], Map<String, dynamic>.from(data['user']));
    user = AppUser.fromJson(Map<String, dynamic>.from(data['user']));
    notifyListeners();
  }

  Future<void> register(Map<String, dynamic> details) async {
    final data = await _api.register(details);
    await _api.saveSession(data['token'], Map<String, dynamic>.from(data['user']));
    user = AppUser.fromJson(Map<String, dynamic>.from(data['user']));
    notifyListeners();
  }

  Future<void> updateUser(AppUser next) async {
    await _api.updateStoredUser(next.toJson());
    user = next;
    notifyListeners();
  }

  Future<void> logout() async {
    await _api.clearSession();
    user = null;
    notifyListeners();
  }
}
