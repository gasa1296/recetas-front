import 'api_client.dart';
import 'api_service.dart';
import '../models/profile.dart';

class AuthService {
  final IApiClient _api;

  AuthService({IApiClient? api}) : _api = api ?? ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _api.post('/auth/login', body: {
      'email': email,
      'password': password,
    });
    final data = response['data'];
    return {
      'token': data['token'] as String,
      'profile': Profile.fromJson(data['profile']),
    };
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await _api.post('/auth/register', body: data);
    final responseData = response['data'];
    return {
      'token': responseData['token'] as String,
      'profile': Profile.fromJson(responseData['profile']),
    };
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } finally {
      await _api.setToken(null);
    }
  }

  Future<Profile> getProfile() async {
    final response = await _api.get('/profile');
    return Profile.fromJson(response['data']);
  }

  Future<Profile> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.put('/profile', body: data);
    return Profile.fromJson(response['data']);
  }
}
