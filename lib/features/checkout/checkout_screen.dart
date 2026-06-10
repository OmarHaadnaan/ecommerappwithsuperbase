import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/utils/formatters.dart';
import 'package:ecommerce/core/utils/validators.dart';
import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/features/cart/providers/cart_provider.dart';
import 'package:ecommerce/features/orders/providers/order_provider.dart';
import 'package:ecommerce/repositories/order_repository.dart';
import 'package:ecommerce/widgets/app_snackbar.dart';
import 'package:ecommerce/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _notes = TextEditingController();
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _name = TextEditingController(text: user?.fullName ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserProvider)?.id;
    final items = ref.read(cartControllerProvider).valueOrNull ?? [];
    if (userId == null || items.isEmpty) return;

    setState(() => _placing = true);
    try {
      await ref.read(orderRepositoryProvider).placeOrder(
            userId: userId,
            items: items,
            fullName: _name.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim(),
            city: _city.text.trim(),
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            shippingFee: ref.read(cartShippingProvider),
          );
      ref.invalidate(cartControllerProvider);
      ref.invalidate(userOrdersProvider);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => _OrderSuccessDialog(),
      );
      if (mounted) context.go('/orders');
    } on AppFailure catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = ref.watch(cartControllerProvider).valueOrNull ?? [];
    final subtotal = ref.watch(cartSubtotalProvider);
    final shipping = ref.watch(cartShippingProvider);
    final total = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Shipping details',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            AppTextField(
              controller: _name,
              label: 'Full name',
              prefixIcon: Icons.person_outline,
              validator: (v) => Validators.required(v, field: 'Full name'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _phone,
              label: 'Phone number',
              hint: AppConstants.phoneHint,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _address,
              label: 'Address',
              prefixIcon: Icons.location_on_outlined,
              validator: (v) => Validators.required(v, field: 'Address'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _city,
              label: 'City',
              prefixIcon: Icons.location_city_outlined,
              validator: (v) => Validators.required(v, field: 'City'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _notes,
              label: 'Notes (optional)',
              hint: 'Delivery instructions...',
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Text('Order summary',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product?.title ?? 'Product'}  ×${item.quantity}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Text(Formatters.price(item.lineTotal),
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  const Divider(),
                  _row(theme, 'Subtotal', Formatters.price(subtotal)),
                  const SizedBox(height: 6),
                  _row(theme, 'Shipping fee',
                      shipping == 0 ? 'Free' : Formatters.price(shipping)),
                  const Divider(),
                  _row(theme, 'Total', Formatters.price(total), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (_placing || items.isEmpty) ? null : _placeOrder,
              child: _placing
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : Text('Place order • ${Formatters.price(total)}'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value,
      {bool bold = false}) {
    final style = bold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}

class _OrderSuccessDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: Colors.green.withValues(alpha: 0.15),
              child: const Icon(Icons.check_rounded,
                  size: 40, color: Colors.green),
            ),
            const SizedBox(height: 16),
            Text('Order placed!',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'Thank you for your purchase. You can track it in your orders.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('View orders'),
            ),
          ],
        ),
      ),
    );
  }
}
