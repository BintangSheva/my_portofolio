import 'package:flutter/foundation.dart';

import '../services/api_client.dart';
import '../services/token_storage.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required this.tokenStorage,
    required this.apiClient,
  }) {
    apiClient.onUnauthorized = handleUnauthorized;
  }

  final TokenStorage tokenStorage;
  final ApiClient apiClient;

  bool _isInitialized = false;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _displayName;
  String? _errorMessage;

  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get displayName => _displayName;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    final token = await tokenStorage.getToken();
    _displayName = await tokenStorage.getDisplayName();
    _isAuthenticated = token != null && token.isNotEmpty;
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        '/api/auth/login',
        body: {
          'email': email.trim(),
          'password': password,
        },
        requiresAuth: false,
      );

      if (response is! Map<String, dynamic>) {
        _errorMessage = 'Respons login dari server tidak valid.';
        return false;
      }

      final token = response['token']?.toString().trim() ?? '';
      if (token.isEmpty) {
        _errorMessage = 'Token tidak ditemukan pada respons login.';
        return false;
      }

      await tokenStorage.saveToken(token);

      final user = response['user'];
      if (user is Map<String, dynamic>) {
        final name = user['name']?.toString().trim() ?? '';
        if (name.isNotEmpty) {
          await tokenStorage.saveDisplayName(name);
          _displayName = name;
        }
      }

      _isAuthenticated = true;
      _errorMessage = null;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal melakukan login. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout({String? message}) async {
    await tokenStorage.clear();
    _isAuthenticated = false;
    _displayName = null;
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> handleUnauthorized(String message) async {
    if (!_isAuthenticated && _errorMessage == message) return;
    await tokenStorage.clear();
    _isAuthenticated = false;
    _displayName = null;
    _errorMessage = message;
    notifyListeners();
  }
}
