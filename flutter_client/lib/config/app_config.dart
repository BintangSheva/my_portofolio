class AppConfig {
  const AppConfig._();

  static const String rawApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000',
  );

  static String get apiBaseUrl => rawApiBaseUrl.endsWith('/')
      ? rawApiBaseUrl.substring(0, rawApiBaseUrl.length - 1)
      : rawApiBaseUrl;

  static Uri uri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$apiBaseUrl$normalizedPath');
  }
}
