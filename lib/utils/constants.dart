class AppConstants {
  AppConstants._();

  /// Base URL for JSONPlaceholder API
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  /// API Endpoints
  static const String usersEndpoint = '/users';

  /// Returns the endpoint for a single user by [id]
  static String userByIdEndpoint(int id) => '/users/$id';
}
