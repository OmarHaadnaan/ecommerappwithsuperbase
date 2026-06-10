/// App-wide constant values.
class AppConstants {
  const AppConstants._();

  static const String appName = 'MarketHub';

  /// Path to the app logo asset (splash, login, etc.).
  static const String logoAsset = 'assets/images/app_logo.png';

  /// Example Somali mobile number for form hints.
  static const String phoneHint = '+252 61 234 5678';

  /// Flat shipping fee applied at checkout (in the store currency).
  static const double shippingFee = 5.00;

  /// Free shipping threshold.
  static const double freeShippingThreshold = 100.00;

  static const String currencySymbol = '\$';

  /// Default responsive breakpoints.
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
}

/// Database table names (keeps queries free of magic strings).
class Tables {
  const Tables._();

  static const String users = 'users';
  static const String categories = 'categories';
  static const String products = 'products';
  static const String productImages = 'product_images';
  static const String cartItems = 'cart_items';
  static const String wishlists = 'wishlists';
  static const String orders = 'orders';
  static const String orderItems = 'order_items';
}

/// Order status values that mirror the database `order_status` enum.
class OrderStatus {
  const OrderStatus._();

  static const String pending = 'pending';
  static const String processing = 'processing';
  static const String delivered = 'delivered';
  static const String cancelled = 'cancelled';

  static const List<String> all = [pending, processing, delivered, cancelled];

  static String label(String status) {
    switch (status) {
      case pending:
        return 'Pending';
      case processing:
        return 'Processing';
      case delivered:
        return 'Delivered';
      case cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}
