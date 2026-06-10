import 'package:ecommerce/core/utils/formatters.dart';
import 'package:ecommerce/features/admin/providers/admin_provider.dart';
import 'package:ecommerce/repositories/admin_repository.dart';
import 'package:ecommerce/widgets/section_header.dart';
import 'package:ecommerce/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(adminStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminStatsProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            stats.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(adminStatsProvider),
              ),
              data: (s) => _StatsGrid(stats: s),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 8, 0, 8),
              child: Text('Management',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            _ManageTile(
              icon: Icons.inventory_2_outlined,
              title: 'Products',
              subtitle: 'Create, edit and delete products',
              color: const Color(0xFF6C5CE7),
              onTap: () => context.push('/admin/products'),
            ),
            const SizedBox(height: 12),
            _ManageTile(
              icon: Icons.category_outlined,
              title: 'Categories',
              subtitle: 'Manage product categories',
              color: const Color(0xFF00B894),
              onTap: () => context.push('/admin/categories'),
            ),
            const SizedBox(height: 12),
            _ManageTile(
              icon: Icons.receipt_long_outlined,
              title: 'Orders',
              subtitle: 'View orders and update status',
              color: const Color(0xFFE17055),
              onTap: () => context.push('/admin/orders'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});
  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatData('Products', '${stats.totalProducts}',
          Icons.inventory_2_outlined, const Color(0xFF6C5CE7)),
      _StatData('Orders', '${stats.totalOrders}',
          Icons.shopping_bag_outlined, const Color(0xFF0984E3)),
      _StatData('Users', '${stats.totalUsers}', Icons.people_outline,
          const Color(0xFF00B894)),
      _StatData('Revenue', Formatters.price(stats.revenue),
          Icons.payments_outlined, const Color(0xFFE17055)),
    ];
    final columns = responsiveColumns(context);
    // Taller cards on phones so value + label don't overflow.
    final aspectRatio = columns >= 4 ? 1.65 : (columns == 3 ? 1.45 : 1.22);

    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: aspectRatio,
      children: [for (final c in cards) _StatCard(data: c)],
    );
  }
}

class _StatData {
  const _StatData(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});
  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, color: data.color, size: 22),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data.value,
              maxLines: 1,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageTile extends StatelessWidget {
  const _ManageTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
