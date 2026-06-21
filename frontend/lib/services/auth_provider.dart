import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  final _api = ApiService();
  final _storage = const FlutterSecureStorage();

  Map<String, dynamic>? _user;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Check stored token on app start
  Future<void> initialize() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    if (token != null) {
      try {
        final userData = await _storage.read(key: AppConstants.userKey);
        if (userData != null) {
          _user = jsonDecode(userData);
          notifyListeners();
        }
        // Validate token with server
        final response = await _api.getMe();
        _user = response['user'];
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(_user));
        notifyListeners();
      } catch (_) {
        await logout();
      }
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.register(name, email, password);
      await _saveSession(response);
      return true;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.login(email, password);
      await _saveSession(response);
      return true;
    } catch (e) {
      _error = _parseError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    _user = null;
    notifyListeners();
  }

  Future<void> _saveSession(Map<String, dynamic> response) async {
    final token = response['token'];
    _user = response['user'];
    await _storage.write(key: AppConstants.tokenKey, value: token);
    await _storage.write(key: AppConstants.userKey, value: jsonEncode(_user));
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e.toString().contains('409')) return 'Email already in use';
    if (e.toString().contains('401')) return 'Invalid email or password';
    if (e.toString().contains('SocketException')) return 'No internet connection';
    return 'Something went wrong. Please try again.';
  }
}
