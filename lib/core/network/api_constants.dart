// API Constants
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://serviko-backend-3ai7.onrender.com',
  );
  static const String adminApiKey = String.fromEnvironment(
    'ADMIN_API_KEY',
    defaultValue: 'serviko',
  );

  // Endpoints
  static const String categories = '/api/v1/categories';
  static const String categoryRequests = '/api/v1/category-requests';
  static const String providers = '/api/v1/providers';
}
