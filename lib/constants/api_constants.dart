class ApiConstants {
  static const String baseUrl =
      'http://10.0.2.2:8000/api'; // For Android emulator, use 10.0.2.2 instead of localhost

  // Authentication endpoints
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';
  static const String refreshToken = '$baseUrl/refresh';

  // User endpoints
  static const String userProfile = '$baseUrl/user/profile';
  static const String updateProfile = '$baseUrl/user/profile';

  // Product endpoints
  static const String products = '$baseUrl/products';
  static const String productDetail = '$baseUrl/products/'; // + id

  // Transaction endpoints
  static const String transactions = '$baseUrl/transactions';
  static const String transactionDetail = '$baseUrl/transactions/'; // + id
  static const String checkout = '$baseUrl/transactions/checkout';

  // Reports endpoints
  static const String dailyReport = '$baseUrl/reports/daily';
  static const String weeklyReport = '$baseUrl/reports/weekly';
  static const String monthlyReport = '$baseUrl/reports/monthly';

  // AI endpoints
  static const String recommendations = '$baseUrl/ai/recommendations';

  // Headers
  static const String contentType = 'application/json';
  static const String accept = 'application/json';
}

class AppConstants {
  static const String appName = 'Smart Kasir';
  static const String appVersion = '1.0.0';

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';

  // Database
  static const String dbName = 'cashier.db';
  static const int dbVersion = 1;
}

class ValidationConstants {
  static const int minPasswordLength = 6;
  static const int maxProductNameLength = 100;
  static const double minPrice = 0.0;
  static const int minStock = 0;
}
