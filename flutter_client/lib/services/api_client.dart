import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    required this.tokenStorage,
    http.Client? httpClient,
    this.onUnauthorized,
  }) : _httpClient = httpClient ?? http.Client();

  static const Duration _timeout = Duration(seconds: 15);

  final TokenStorage tokenStorage;
  final http.Client _httpClient;
  Future<void> Function(String message)? onUnauthorized;

  Future<dynamic> get(String path, {bool requiresAuth = true}) async {
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _send(
      () => _httpClient.get(AppConfig.uri(path), headers: headers),
      requiresAuth: requiresAuth,
    );
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      hasJsonBody: true,
    );
    return _send(
      () => _httpClient.post(
        AppConfig.uri(path),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final headers = await _buildHeaders(
      requiresAuth: requiresAuth,
      hasJsonBody: true,
    );
    return _send(
      () => _httpClient.put(
        AppConfig.uri(path),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<dynamic> delete(
    String path, {
    bool requiresAuth = true,
  }) async {
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _send(
      () => _httpClient.delete(AppConfig.uri(path), headers: headers),
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, String>> _buildHeaders({
    required bool requiresAuth,
    bool hasJsonBody = false,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (hasJsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (requiresAuth) {
      final token = await tokenStorage.getToken();
      if (token == null || token.isEmpty) {
        await _handleUnauthorized(
          'Sesi tidak ditemukan. Silakan login kembali.',
        );
        throw const ApiException(
          'Sesi tidak ditemukan. Silakan login kembali.',
          statusCode: 401,
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    required bool requiresAuth,
  }) async {
    http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke server habis waktu. Silakan coba lagi.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Gagal terhubung ke server. Periksa jaringan dan alamat API.',
        isNetworkError: true,
      );
    } catch (_) {
      throw const ApiException(
        'Terjadi gangguan jaringan saat menghubungi server.',
        isNetworkError: true,
      );
    }

    final decoded = _tryDecodeJson(response.body);
    final serverMessage = _extractServerMessage(decoded);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    if (response.statusCode == 401) {
      final msg = serverMessage ??
          'Sesi berakhir atau token tidak valid. Silakan login kembali.';
      if (requiresAuth) {
        await _handleUnauthorized(msg);
      }
      throw ApiException(msg, statusCode: 401);
    }

    if (response.statusCode == 400) {
      throw ApiException(
        serverMessage ?? 'Permintaan tidak valid (400).',
        statusCode: 400,
      );
    }

    if (response.statusCode == 403) {
      throw ApiException(
        serverMessage ?? 'Akses ditolak (403).',
        statusCode: 403,
      );
    }

    if (response.statusCode == 404) {
      throw ApiException(
        serverMessage ?? 'Data tidak ditemukan (404).',
        statusCode: 404,
      );
    }

    throw ApiException(
      serverMessage ?? 'Terjadi gangguan pada server (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Future<void> _handleUnauthorized(String message) async {
    await tokenStorage.clear();
    final callback = onUnauthorized;
    if (callback != null) {
      await callback(message);
    }
  }

  dynamic _tryDecodeJson(String body) {
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  String? _extractServerMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  void dispose() {
    _httpClient.close();
  }
}
