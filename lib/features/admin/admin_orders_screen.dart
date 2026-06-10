import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/utils/formatters.dart';
import 'package:ecommerce/features/admin/providers/admin_provider.dart';
import 'package:ecommerce/models/order.dart';
import 'package:ecommerce/repositories/order_repository.dart';
import 'package:ecommerce/widgets/app_snackbar.dart';
import 'package:ecommerce/widgets/order_status_chip.dart';
import 'package:ecommerce/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = <String?>[null, ...OrderStatus.all];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manage Orders'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final t in tabs)
                Tab(text: t == null ? 'All' : OrderStatus.label(t)),
            ],
          ),
        ),
        body: TabBarView(
          children: [for (final t in tabs) _OrdersTab(status: t)],
        ),
      ),
    );
  }
}

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab({required this.status});
  final String? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(adminOrdersProvider(status));
    return ordersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(adminOrdersProvider(status)),
      ),
      data: (orders) {
        if (orders.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders',
            message: 'Orders will appear here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(adminOrdersProvider(status)),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _AdminOrderCard(order: orders[i]),
          ),
        );
      },
    );
  }
}

class _AdminOrderCard extends ConsumerWidget {
  const _AdminOrderCard({required this.order});
  final OrderModel order;

  Future<void> _updateStatus(
      BuildContext context, WidgetRef ref, String newStatus) async {
    try {
      await ref
          .read(orderRepositoryProvider)
          .updateStatus(orderId: order.id, status: newStatus);
      for (final s in <String?>[null, ...OrderStatus.all]) {
        ref.invalidate(adminOrdersProvider(s));
      }
      ref.invalidate(adminStatsProvider);
      if (context.mounted) {
        showAppSnackBar(context, 'Status updated to ${OrderStatus.label(newStatus)}');
      }
    } on AppFailure catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(Formatters.orderRef(order.id),
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('${order.fullName ?? ''} • ${order.phone ?? ''}',
              style: theme.textTheme.bodySmall),
          if (order.shippingAddress != null)
            Text('${order.shippingAddress}, ${order.city ?? ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
          if (order.createdAt != null)
            Text(Formatters.dateTime(order.createdAt!),
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
          const Divider(height: 20),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${item.product?.title ?? 'Product'}  ×${item.quantity}  —  ${Formatters.price(item.lineTotal)}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              Text(Formatters.price(order.totalAmount),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  )),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: DropdownButtonFormField<String>(
              initialValue: order.status,
              decoration: const InputDecoration(
                labelText: 'Update status',
                isDense: true,
              ),
              items: [
                for (final s in OrderStatus.all)
                  DropdownMenuItem(
                      value: s, child: Text(OrderStatus.label(s))),
              ],
              onChanged: (value) {
                if (value != null && value != order.status) {
                  _updateStatus(context, ref, value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
