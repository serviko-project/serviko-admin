// API Constants
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://serviko-backend-3ai7.onrender.com',
  );

  // Set via --dart-define in local non-demo mode only
  static const String adminApiKey = String.fromEnvironment(
    'ADMIN_API_KEY',
    defaultValue: '',
  );

  // Endpoints
  static const String categories = '/api/v1/categories';
  static const String categoryRequests = '/api/v1/category-requests';
  static const String providers = '/api/v1/providers';
}
