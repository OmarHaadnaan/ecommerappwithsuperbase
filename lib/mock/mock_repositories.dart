import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/models/app_user.dart';
import 'package:ecommerce/models/cart_item.dart';
import 'package:ecommerce/models/category.dart';
import 'package:ecommerce/models/order.dart';
import 'package:ecommerce/models/order_item.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/models/wishlist_item.dart';
import 'package:ecommerce/repositories/admin_repository.dart';
import 'package:ecommerce/repositories/auth_repository.dart';
import 'package:ecommerce/repositories/cart_repository.dart';
import 'package:ecommerce/repositories/category_repository.dart';
import 'package:ecommerce/repositories/order_repository.dart';
import 'package:ecommerce/repositories/product_repository.dart';
import 'package:ecommerce/repositories/profile_repository.dart';
import 'package:ecommerce/repositories/storage_repository.dart';
import 'package:ecommerce/repositories/wishlist_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Single shared in-memory backend used by every mock repository so that the
/// cart, wishlist, orders and product catalog stay consistent during a session.
final mockBackendProvider = Provider<MockBackend>((ref) => MockBackend());

final mockAuthRepositoryProvider = Provider<AuthRepository>(
    (ref) => MockAuthRepository(ref.watch(mockBackendProvider)));
final mockProductRepositoryProvider = Provider<ProductRepository>(
    (ref) => MockProductRepository(ref.watch(mockBackendProvider)));
final mockCategoryRepositoryProvider = Provider<CategoryRepository>(
    (ref) => MockCategoryRepository(ref.watch(mockBackendProvider)));
final mockCartRepositoryProvider = Provider<CartRepository>(
    (ref) => MockCartRepository(ref.watch(mockBackendProvider)));
final mockWishlistRepositoryProvider = Provider<WishlistRepository>(
    (ref) => MockWishlistRepository(ref.watch(mockBackendProvider)));
final mockOrderRepositoryProvider = Provider<OrderRepository>(
    (ref) => MockOrderRepository(ref.watch(mockBackendProvider)));
final mockProfileRepositoryProvider = Provider<ProfileRepository>(
    (ref) => MockProfileRepository(ref.watch(mockBackendProvider)));
final mockStorageRepositoryProvider =
    Provider<StorageRepository>((ref) => MockStorageRepository());
final mockAdminRepositoryProvider = Provider<AdminRepository>(
    (ref) => MockAdminRepository(ref.watch(mockBackendProvider)));

/// In-memory data store with seed data.
class MockBackend {
  MockBackend() {
    _seed();
  }

  final _rand = Random();
  final _authController = StreamController<void>.broadcast();

  final List<Category> categories = [];
  final List<Product> products = [];
  final List<CartItem> cart = [];
  final List<WishlistItem> wishlist = [];
  final List<OrderModel> orders = [];

  /// Auto-logged-in demo user (admin) so the app opens straight to Home and
  /// every feature — including the admin panel — is explorable immediately.
  AppUser? currentUser = const AppUser(
    id: 'demo-user-0001',
    fullName: 'Demo User',
    email: 'demo@shopverse.app',
    phone: '+252 61 000 0100',
    isAdmin: true,
  );

  Stream<void> get authChanges => _authController.stream;
  void notifyAuth() => _authController.add(null);

  String uid() {
    const chars = '0123456789abcdef';
    String seg(int n) =>
        List.generate(n, (_) => chars[_rand.nextInt(16)]).join();
    return '${seg(8)}-${seg(4)}-${seg(4)}-${seg(4)}-${seg(12)}';
  }

  Product? productById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _seed() {
    final now = DateTime.now();
    Category cat(String name, String image) =>
        Category(id: uid(), name: name, image: image, createdAt: now);

    final electronics = cat('Electronics',
        'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400');
    final fashion = cat('Fashion',
        'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400');
    final shoes = cat('Shoes',
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400');
    final books = cat('Books',
        'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400');
    final home = cat('Home',
        'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400');
    final sports = cat('Sports',
        'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=400');

    categories.addAll([electronics, fashion, shoes, books, home, sports]);

    var index = 0;
    Product prod({
      required String title,
      required String description,
      required double price,
      double? discount,
      required int stock,
      required Category category,
      required double rating,
      required int reviews,
      bool featured = false,
      required int sales,
      required List<String> images,
    }) {
      final p = Product(
        id: uid(),
        title: title,
        description: description,
        price: price,
        discountPrice: discount,
        stock: stock,
        categoryId: category.id,
        categoryName: category.name,
        rating: rating,
        reviewsCount: reviews,
        isFeatured: featured,
        salesCount: sales,
        images: images,
        createdAt: now.subtract(Duration(hours: index++)),
      );
      return p;
    }

    products.addAll([
      prod(
        title: 'Wireless Headphones',
        description:
            'Noise-cancelling over-ear headphones with 30 hours of battery life and plush memory-foam ear cups.',
        price: 129.99,
        discount: 99.99,
        stock: 40,
        category: electronics,
        rating: 4.6,
        reviews: 132,
        featured: true,
        sales: 320,
        images: const [
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600',
          'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=600',
        ],
      ),
      prod(
        title: 'Smart Watch Pro',
        description:
            'Fitness tracking, heart-rate monitoring and a bright AMOLED display. Water resistant to 50m.',
        price: 199.00,
        discount: 169.00,
        stock: 25,
        category: electronics,
        rating: 4.4,
        reviews: 88,
        featured: true,
        sales: 210,
        images: const [
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
        ],
      ),
      prod(
        title: 'Mirrorless Camera',
        description:
            '24MP mirrorless camera with 4K video and interchangeable lens mount. Perfect for creators.',
        price: 749.00,
        stock: 12,
        category: electronics,
        rating: 4.8,
        reviews: 64,
        sales: 95,
        images: const [
          'https://images.unsplash.com/photo-1502920917128-1aa500764cbd?w=600',
        ],
      ),
      prod(
        title: 'Classic Denim Jacket',
        description:
            'Timeless unisex denim jacket with a regular fit and durable stitching.',
        price: 79.50,
        stock: 60,
        category: fashion,
        rating: 4.2,
        reviews: 54,
        sales: 140,
        images: const [
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=600',
        ],
      ),
      prod(
        title: 'Cotton T-Shirt',
        description:
            'Soft 100% organic cotton tee. Breathable, pre-shrunk and available in everyday colours.',
        price: 24.99,
        discount: 18.99,
        stock: 200,
        category: fashion,
        rating: 4.1,
        reviews: 310,
        featured: true,
        sales: 520,
        images: const [
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
        ],
      ),
      prod(
        title: 'Running Sneakers',
        description:
            'Lightweight breathable sneakers with responsive cushioning for daily runs.',
        price: 89.99,
        discount: 69.99,
        stock: 35,
        category: shoes,
        rating: 4.7,
        reviews: 201,
        featured: true,
        sales: 410,
        images: const [
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
          'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=600',
        ],
      ),
      prod(
        title: 'Leather Boots',
        description:
            'Handcrafted full-grain leather boots with a cushioned insole and rugged outsole.',
        price: 149.00,
        stock: 18,
        category: shoes,
        rating: 4.5,
        reviews: 77,
        sales: 130,
        images: const [
          'https://images.unsplash.com/photo-1520639888713-7851133b1ed0?w=600',
        ],
      ),
      prod(
        title: 'The Art of Code',
        description:
            'A best-selling book on writing clean, maintainable software. Paperback, 320 pages.',
        price: 32.00,
        discount: 25.60,
        stock: 80,
        category: books,
        rating: 4.9,
        reviews: 412,
        sales: 600,
        images: const [
          'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600',
        ],
      ),
      prod(
        title: 'Ceramic Table Lamp',
        description:
            'Minimalist ceramic lamp with a linen shade. Adds a warm glow to any room.',
        price: 59.00,
        stock: 45,
        category: home,
        rating: 4.3,
        reviews: 39,
        sales: 88,
        images: const [
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=600',
        ],
      ),
      prod(
        title: 'Scented Soy Candle',
        description:
            'Hand-poured soy candle with notes of sandalwood and vanilla. 45-hour burn time.',
        price: 19.99,
        discount: 14.99,
        stock: 120,
        category: home,
        rating: 4.6,
        reviews: 156,
        featured: true,
        sales: 300,
        images: const [
          'https://images.unsplash.com/photo-1602874801006-e26c4c5b5d63?w=600',
        ],
      ),
      prod(
        title: 'Yoga Mat',
        description:
            'Non-slip eco-friendly yoga mat with extra cushioning and a carry strap.',
        price: 39.99,
        stock: 70,
        category: sports,
        rating: 4.4,
        reviews: 98,
        sales: 240,
        images: const [
          'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=600',
        ],
      ),
      prod(
        title: 'Adjustable Dumbbells',
        description:
            'Space-saving adjustable dumbbell set from 5–52.5 lbs with quick weight selection.',
        price: 299.00,
        discount: 259.00,
        stock: 0,
        category: sports,
        rating: 4.7,
        reviews: 143,
        sales: 175,
        images: const [
          'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=600',
        ],
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Mock repositories
// ---------------------------------------------------------------------------

Future<T> _delay<T>(T value) =>
    Future.delayed(const Duration(milliseconds: 250), () => value);

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._db);
  final MockBackend _db;

  @override
  Stream<void> get authChanges => _db.authChanges;

  @override
  Future<AppUser?> currentProfile() => _delay(_db.currentUser);

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _delay(null);
    final isAdmin = email.toLowerCase().contains('admin');
    _db.currentUser = AppUser(
      id: _db.currentUser?.id ?? 'demo-user-0001',
      fullName: isAdmin ? 'Admin User' : 'Demo User',
      email: email.trim(),
      phone: '+252 61 000 0100',
      isAdmin: isAdmin || (_db.currentUser?.isAdmin ?? false),
    );
    _db.notifyAuth();
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _delay(null);
    _db.currentUser = AppUser(
      id: _db.uid(),
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      isAdmin: email.toLowerCase().contains('admin'),
      createdAt: DateTime.now(),
    );
    _db.notifyAuth();
  }

  @override
  Future<void> signOut() async {
    await _delay(null);
    _db.currentUser = null;
    _db.cart.clear();
    _db.wishlist.clear();
    _db.notifyAuth();
  }

  @override
  Future<void> resetPassword(String email) => _delay(null);

  @override
  Future<void> changePassword(String newPassword) => _delay(null);
}

class MockProductRepository implements ProductRepository {
  MockProductRepository(this._db);
  final MockBackend _db;

  @override
  Future<List<Product>> fetchProducts({
    String? categoryId,
    String? search,
    int limit = 50,
  }) async {
    var list = [..._db.products];
    if (categoryId != null) {
      list = list.where((p) => p.categoryId == categoryId).toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      list = list.where((p) => p.title.toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) =>
        (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return _delay(list.take(limit).toList());
  }

  @override
  Future<List<Product>> fetchFeatured({int limit = 10}) =>
      _delay(_db.products.where((p) => p.isFeatured).take(limit).toList());

  @override
  Future<List<Product>> fetchNewArrivals({int limit = 10}) async {
    final list = [..._db.products]..sort((a, b) =>
        (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return _delay(list.take(limit).toList());
  }

  @override
  Future<List<Product>> fetchBestSellers({int limit = 10}) async {
    final list = [..._db.products]
      ..sort((a, b) => b.salesCount.compareTo(a.salesCount));
    return _delay(list.take(limit).toList());
  }

  @override
  Future<Product> fetchProductById(String id) async {
    final product = _db.productById(id);
    if (product == null) throw Exception('Product not found');
    return _delay(product);
  }

  String? _categoryName(String? id) {
    if (id == null) return null;
    for (final c in _db.categories) {
      if (c.id == id) return c.name;
    }
    return null;
  }

  @override
  Future<Product> createProduct({
    required String title,
    required String description,
    required double price,
    double? discountPrice,
    required int stock,
    String? categoryId,
    bool isFeatured = false,
    List<String> imageUrls = const [],
  }) async {
    final product = Product(
      id: _db.uid(),
      title: title,
      description: description,
      price: price,
      discountPrice: discountPrice,
      stock: stock,
      categoryId: categoryId,
      categoryName: _categoryName(categoryId),
      isFeatured: isFeatured,
      images: imageUrls,
      createdAt: DateTime.now(),
    );
    _db.products.insert(0, product);
    return _delay(product);
  }

  @override
  Future<Product> updateProduct({
    required String id,
    required String title,
    required String description,
    required double price,
    double? discountPrice,
    required int stock,
    String? categoryId,
    bool isFeatured = false,
    List<String>? imageUrls,
  }) async {
    final i = _db.products.indexWhere((p) => p.id == id);
    if (i == -1) throw Exception('Product not found');
    final existing = _db.products[i];
    final updated = existing.copyWith(
      title: title,
      description: description,
      price: price,
      discountPrice: discountPrice,
      stock: stock,
      categoryId: categoryId,
      categoryName: _categoryName(categoryId),
      isFeatured: isFeatured,
      images: imageUrls ?? existing.images,
    );
    _db.products[i] = updated;
    return _delay(updated);
  }

  @override
  Future<void> deleteProduct(String id) async {
    _db.products.removeWhere((p) => p.id == id);
    _db.cart.removeWhere((c) => c.productId == id);
    _db.wishlist.removeWhere((w) => w.productId == id);
    return _delay(null);
  }
}

class MockCategoryRepository implements CategoryRepository {
  MockCategoryRepository(this._db);
  final MockBackend _db;

  @override
  Future<List<Category>> fetchCategories() async {
    final list = [..._db.categories]
      ..sort((a, b) => a.name.compareTo(b.name));
    return _delay(list);
  }

  @override
  Future<Category> createCategory({
    required String name,
    String? image,
  }) async {
    final category = Category(
        id: _db.uid(), name: name, image: image, createdAt: DateTime.now());
    _db.categories.add(category);
    return _delay(category);
  }

  @override
  Future<Category> updateCategory({
    required String id,
    required String name,
    String? image,
  }) async {
    final i = _db.categories.indexWhere((c) => c.id == id);
    if (i == -1) throw Exception('Category not found');
    final updated = _db.categories[i].copyWith(name: name, image: image);
    _db.categories[i] = updated;
    return _delay(updated);
  }

  @override
  Future<void> deleteCategory(String id) async {
    _db.categories.removeWhere((c) => c.id == id);
    return _delay(null);
  }
}

class MockCartRepository implements CartRepository {
  MockCartRepository(this._db);
  final MockBackend _db;

  @override
  Future<List<CartItem>> fetchCart(String userId) => _delay([..._db.cart]);

  @override
  Future<void> addToCart({
    required String userId,
    required String productId,
    int quantity = 1,
  }) async {
    final i = _db.cart.indexWhere((c) => c.productId == productId);
    if (i == -1) {
      _db.cart.add(CartItem(
        id: _db.uid(),
        userId: userId,
        productId: productId,
        quantity: quantity,
        product: _db.productById(productId),
      ));
    } else {
      _db.cart[i] =
          _db.cart[i].copyWith(quantity: _db.cart[i].quantity + quantity);
    }
    return _delay(null);
  }

  @override
  Future<void> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) return removeItem(cartItemId);
    final i = _db.cart.indexWhere((c) => c.id == cartItemId);
    if (i != -1) _db.cart[i] = _db.cart[i].copyWith(quantity: quantity);
    return _delay(null);
  }

  @override
  Future<void> removeItem(String cartItemId) async {
    _db.cart.removeWhere((c) => c.id == cartItemId);
    return _delay(null);
  }

  @override
  Future<void> clearCart(String userId) async {
    _db.cart.clear();
    return _delay(null);
  }
}

class MockWishlistRepository implements WishlistRepository {
  MockWishlistRepository(this._db);
  final MockBackend _db;

  @override
  Future<List<WishlistItem>> fetchWishlist(String userId) =>
      _delay([..._db.wishlist]);

  @override
  Future<void> add({
    required String userId,
    required String productId,
  }) async {
    final exists = _db.wishlist.any((w) => w.productId == productId);
    if (!exists) {
      _db.wishlist.add(WishlistItem(
        id: _db.uid(),
        userId: userId,
        productId: productId,
        product: _db.productById(productId),
      ));
    }
    return _delay(null);
  }

  @override
  Future<void> remove({
    required String userId,
    required String productId,
  }) async {
    _db.wishlist.removeWhere((w) => w.productId == productId);
    return _delay(null);
  }
}

class MockOrderRepository implements OrderRepository {
  MockOrderRepository(this._db);
  final MockBackend _db;

  @override
  Future<OrderModel> placeOrder({
    required String userId,
    required List<CartItem> items,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    String? notes,
    required double shippingFee,
  }) async {
    final orderId = _db.uid();
    final subtotal =
        items.fold<double>(0, (sum, item) => sum + item.lineTotal);
    final orderItems = items
        .map((item) => OrderItem(
              id: _db.uid(),
              orderId: orderId,
              productId: item.productId,
              quantity: item.quantity,
              price: item.product?.effectivePrice ?? 0,
              product: item.product,
            ))
        .toList();
    final order = OrderModel(
      id: orderId,
      userId: userId,
      fullName: fullName,
      phone: phone,
      shippingAddress: address,
      city: city,
      notes: notes,
      shippingFee: shippingFee,
      totalAmount: subtotal + shippingFee,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      items: orderItems,
    );
    _db.orders.insert(0, order);
    _db.cart.clear();
    return _delay(order);
  }

  @override
  Future<OrderModel> fetchOrderById(String id) async {
    final order = _db.orders.firstWhere((o) => o.id == id);
    return _delay(order);
  }

  @override
  Future<List<OrderModel>> fetchUserOrders(String userId) =>
      _delay([..._db.orders]);

  @override
  Future<List<OrderModel>> fetchAllOrders({String? status}) async {
    var list = [..._db.orders];
    if (status != null) {
      list = list.where((o) => o.status == status).toList();
    }
    return _delay(list);
  }

  @override
  Future<void> updateStatus({
    required String orderId,
    required String status,
  }) async {
    final i = _db.orders.indexWhere((o) => o.id == orderId);
    if (i != -1) _db.orders[i] = _db.orders[i].copyWith(status: status);
    return _delay(null);
  }
}

class MockProfileRepository implements ProfileRepository {
  MockProfileRepository(this._db);
  final MockBackend _db;

  @override
  Future<AppUser> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
    String? profileImage,
  }) async {
    final current = _db.currentUser ??
        AppUser(id: userId, fullName: fullName, email: '');
    final updated = current.copyWith(
      fullName: fullName,
      phone: phone,
      profileImage: profileImage ?? current.profileImage,
    );
    _db.currentUser = updated;
    return _delay(updated);
  }
}

class MockStorageRepository implements StorageRepository {
  @override
  Future<String> uploadFile({
    required String bucket,
    required File file,
    String? folder,
  }) async {
    // No real upload in demo mode — return a deterministic placeholder image.
    final seed = DateTime.now().millisecondsSinceEpoch;
    return _delay('https://picsum.photos/seed/$seed/600');
  }
}

class MockAdminRepository implements AdminRepository {
  MockAdminRepository(this._db);
  final MockBackend _db;

  @override
  Future<AdminStats> fetchStats() async {
    final revenue = _db.orders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold<double>(0, (sum, o) => sum + o.totalAmount);
    return _delay(AdminStats(
      totalProducts: _db.products.length,
      totalOrders: _db.orders.length,
      totalUsers: 128 + (_db.currentUser != null ? 1 : 0),
      revenue: revenue,
    ));
  }
}
