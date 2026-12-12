import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/profile.dart';
import '../services/api_client.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/auth_storage.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final IApiClient _api;
  final ISessionStorage _storage;
  StreamSubscription<void>? _unauthorizedSubscription;

  AuthProvider({
    AuthService? authService,
    IApiClient? api,
    ISessionStorage? storage,
  })  : _api = api ?? ApiService(),
        _storage = storage ?? SecureAuthStorage(),
        _authService = authService ?? AuthService(api: api ?? ApiService()) {
    _unauthorizedSubscription = ApiService.onUnauthorized.listen((_) {
      _handleUnauthorized();
    });
  }

  void _handleUnauthorized() {
    _token = null;
    _user = null;
    _isInitializing = false;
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
  bool _isInitializing = false;

  String? get token => _token;
  Profile? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get loading => _loading;
  bool get isInitializing => _isInitializing;
  bool get isInitialized => !_isInitializing;

  Future<void> tryAutoLogin() async {
    _isInitializing = true;
    try {
      final token = await _storage.getToken();
      final userJson = await _storage.getUserJson();

      if (token != null && token.isNotEmpty) {
        _token = token;
        await _api.setToken(token);
        if (userJson != null) {
          try {
            _user = Profile.fromJson(json.decode(userJson) as Map<String, dynamic>);
          } catch (_) {
            await _storage.clearUser();
          }
        }
        try {
          await fetchProfile();
        } catch (_) {
          // If token was invalidated remotely, onUnauthorized clears session;
          // if offline/transient error, keep redacted cached profile.
        }
      }
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  String _encodeRedactedUser(Profile profile) {
    final map = Map<String, dynamic>.from(profile.toJson());
    map.remove('saved_signature');
    return json.encode(map);
  }

  Future<void> login(String email, String password) async {
    _loading = true;
    notifyListeners();

    try {
      final result = await _authService.login(email, password);
      _token = result['token'] as String;
      _user = result['profile'] as Profile;

      await _api.setToken(_token);
      await _storage.saveUserJson(_encodeRedactedUser(_user!));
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
      await _storage.saveUserJson(_encodeRedactedUser(_user!));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (_) {
      // Garantiza cierre de sesión local incluso sin conectividad o con token expirado
    } finally {
      _token = null;
      _user = null;
      await _api.setToken(null);
      await _storage.clearSession();
      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    _loading = true;
    notifyListeners();

    try {
      _user = await _authService.updateProfile(data);
      await _storage.saveUserJson(_encodeRedactedUser(_user!));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfile() async {
    _user = await _authService.getProfile();
    await _storage.saveUserJson(_encodeRedactedUser(_user!));
    notifyListeners();
  }
}
