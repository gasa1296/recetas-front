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
  final IAuthStorage _storage;
  StreamSubscription<void>? _unauthorizedSubscription;

  AuthProvider({
    AuthService? authService,
    IApiClient? api,
    IAuthStorage? storage,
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
    final token = await _storage.getToken();
    final userJson = await _storage.getUserJson();

    if (token != null && userJson != null) {
      _token = token;
      await _api.setToken(token);
      _user = Profile.fromJson(json.decode(userJson));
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
    } finally {
      _token = null;
      _user = null;
      await _api.setToken(null);
      await _storage.clearAll();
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
