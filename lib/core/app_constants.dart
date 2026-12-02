
class AppConstants {
  AppConstants._();

  static const String appName = 'ShopEasy';

  // Demo products API
  static const String baseUrl = 'https://dummyjson.com';

  static const String productsEndpoint = '/products';
  static const String categoriesEndpoint = '/products/categories';

  static const int productsPerPage = 20;
  static const int requestTimeoutSeconds = 20;

  static const double defaultPadding = 16;
  static const double cardRadius = 14;
  static const double buttonHeight = 50;

  static const String cartStorageKey = 'shopeasy_cart';
  static const String wishlistStorageKey = 'shopeasy_wishlist';
  static const String onboardingStorageKey =
      'shopeasy_onboarding_complete';
}
