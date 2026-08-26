import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_client.dart';

class AuthUser {
  final String username;
  final String role; // 'ADMIN', 'STAFF', 'STUDENT'
  final String? name;

  AuthUser({
    required this.username,
    required this.role,
    this.name,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      username: json['username'] ?? '',
      role: json['role'] ?? '',
      name: json['name'] ?? json['username'],
    );
  }
}

class AuthProvider with ChangeNotifier {
  AuthUser? _user;
  String? _access;
  String? _refresh;
  bool _isLoading = true;

  AuthUser? get user => _user;
  String? get access => _access;
  String? get refresh => _refresh;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _access != null && _access!.isNotEmpty;
  String? get role => _user?.role;

  AuthProvider() {
    initAuth();
  }

  Future<void> initAuth() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _access = prefs.getString('access');
    _refresh = prefs.getString('refresh');
    final storedRole = prefs.getString('user_role');
    final storedUsername = prefs.getString('username');
    final storedName = prefs.getString('user_name');

    if (storedRole != null && storedUsername != null) {
      _user = AuthUser(
        username: storedUsername,
        role: storedRole,
        name: storedName,
      );
    }

    if (_access != null && _access!.isNotEmpty) {
      // Rehydrate user from /me/ endpoint
      final response = await ApiClient.get('/me/');
      if (response.success && response.data != null && response.data['data'] != null) {
        final userData = response.data['data'];
        _user = AuthUser.fromJson(userData);
        await _saveUserToPrefs(_user!);
      } else if (response.statusCode == 401) {
        await logout();
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final response = await ApiClient.post('/login/', {
      'username': username,
      'password': password,
    });

    if (response.success && response.data != null) {
      final data = response.data;
      _access = data['access'];
      _refresh = data['refresh'];
      final roleStr = data['role'] ?? '';

      _user = AuthUser(
        username: username,
        role: roleStr,
      );

      await ApiClient.setTokens(_access!, _refresh!);
      await _saveUserToPrefs(_user!);

      // Fetch complete user profile from /me/
      final meResp = await ApiClient.get('/me/');
      if (meResp.success && meResp.data != null && meResp.data['data'] != null) {
        _user = AuthUser.fromJson(meResp.data['data']);
        await _saveUserToPrefs(_user!);
      }

      notifyListeners();
      return true;
    } else {
      throw Exception(response.message ?? 'Invalid credentials');
    }
  }

  Future<void> _saveUserToPrefs(AuthUser u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', u.role);
    await prefs.setString('username', u.username);
    if (u.name != null) {
      await prefs.setString('user_name', u.name!);
    }
  }

  Future<void> logout() async {
    if (_refresh != null && _refresh!.isNotEmpty) {
      try {
        await ApiClient.post('/logout/', {'refresh': _refresh});
      } catch (_) {}
    }

    await ApiClient.clearAuth();
    _user = null;
    _access = null;
    _refresh = null;
    notifyListeners();
  }
}
