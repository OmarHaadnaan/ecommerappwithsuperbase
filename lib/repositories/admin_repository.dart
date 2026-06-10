import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  if (AppConfig.useMockBackend) return ref.watch(mockAdminRepositoryProvider);
  return SupabaseAdminRepository(ref.watch(supabaseClientProvider));
});

/// Aggregated metrics for the admin dashboard.
class AdminStats {
  const AdminStats({
    required this.totalProducts,
    required this.totalOrders,
    required this.totalUsers,
    required this.revenue,
  });

  final int totalProducts;
  final int totalOrders;
  final int totalUsers;
  final double revenue;
}

abstract class AdminRepository {
  Future<AdminStats> fetchStats();
}

class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AdminStats> fetchStats() async {
    try {
      final products =
          await _client.from(Tables.products).count(CountOption.exact);
      final orders =
          await _client.from(Tables.orders).count(CountOption.exact);
      final users = await _client.from(Tables.users).count(CountOption.exact);

      final revenueRows = await _client
          .from(Tables.orders)
          .select('total_amount')
          .neq('status', OrderStatus.cancelled);
      final revenue = (revenueRows as List).fold<double>(
        0,
        (sum, row) => sum + ((row['total_amount'] as num?)?.toDouble() ?? 0),
      );

      return AdminStats(
        totalProducts: products,
        totalOrders: orders,
        totalUsers: users,
        revenue: revenue,
      );
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
