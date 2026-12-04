abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'YO_API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );
}
