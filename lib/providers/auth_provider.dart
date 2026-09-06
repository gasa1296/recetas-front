import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ApiService _api = ApiService();
  StreamSubscription<void>? _unauthorizedSubscription;

  AuthProvider() {
    _unauthorizedSubscription = ApiService.onUnauthorized.listen((_) {
      _handleUnauthorized();
    });
  }

  void _handleUnauthorized() {
    _token = null;
    _user = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _unauthorizedSubscription?.cancel();
    super.dispose();
  }

  String? _token;
  Profile? _user;
  bool _loading = false;

  String? get token => _token;
  Profile? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get loading => _loading;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userJson = prefs.getString('auth_user');

    if (token != null && userJson != null) {
      _token = token;
      await _api.setToken(token);
      _user = Profile.fromJson(json.decode(userJson));
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _authService.login(email, password);
      _token = result['token'] as String;
      _user = result['profile'] as Profile;

      await _api.setToken(_token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user', json.encode(_user!.toJson()));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> register(Map<String, dynamic> data) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _authService.register(data);
      _token = result['token'] as String;
      _user = result['profile'] as Profile;

      await _api.setToken(_token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user', json.encode(_user!.toJson()));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      _token = null;
      _user = null;
      await _api.setToken(null);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_user');
      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    _loading = true;
    notifyListeners();

    try {
      _user = await _authService.updateProfile(data);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user', json.encode(_user!.toJson()));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfile() async {
    _user = await _authService.getProfile();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_user', json.encode(_user!.toJson()));
    notifyListeners();
  }
}
