import 'dart:io';

import 'package:ecommerce/core/config/supabase_config.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/utils/validators.dart';
import 'package:ecommerce/features/admin/providers/admin_provider.dart';
import 'package:ecommerce/features/categories/providers/category_provider.dart';
import 'package:ecommerce/features/products/providers/product_provider.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/repositories/product_repository.dart';
import 'package:ecommerce/repositories/storage_repository.dart';
import 'package:ecommerce/widgets/app_network_image.dart';
import 'package:ecommerce/widgets/app_snackbar.dart';
import 'package:ecommerce/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class AdminProductFormScreen extends ConsumerStatefulWidget {
  const AdminProductFormScreen({super.key, this.product});

  final Product? product;

  bool get isEditing => product != null;

  @override
  ConsumerState<AdminProductFormScreen> createState() =>
      _AdminProductFormScreenState();
}

class _AdminProductFormScreenState
    extends ConsumerState<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _discount;
  late final TextEditingController _stock;

  String? _categoryId;
  bool _isFeatured = false;
  bool _saving = false;

  /// Existing (already uploaded) image urls.
  late List<String> _existingImages;

  /// Newly picked local files awaiting upload.
  final List<File> _newImages = [];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _title = TextEditingController(text: p?.title ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p?.price.toString() ?? '');
    _discount = TextEditingController(
        text: p?.discountPrice?.toString() ?? '');
    _stock = TextEditingController(text: p?.stock.toString() ?? '');
    _categoryId = p?.categoryId;
    _isFeatured = p?.isFeatured ?? false;
    _existingImages = List<String>.from(p?.images ?? const []);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _discount.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() => _newImages.addAll(picked.map((x) => File(x.path))));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final storage = ref.read(storageRepositoryProvider);
      final uploaded = <String>[];
      for (final file in _newImages) {
        uploaded.add(await storage.uploadFile(
          bucket: SupabaseConfig.productImagesBucket,
          file: file,
        ));
      }
      final imageUrls = [..._existingImages, ...uploaded];

      final repo = ref.read(productRepositoryProvider);
      final price = double.parse(_price.text.trim());
      final discount = _discount.text.trim().isEmpty
          ? null
          : double.tryParse(_discount.text.trim());
      final stock = int.tryParse(_stock.text.trim()) ?? 0;

      if (widget.isEditing) {
        await repo.updateProduct(
          id: widget.product!.id,
          title: _title.text.trim(),
          description: _description.text.trim(),
          price: price,
          discountPrice: discount,
          stock: stock,
          categoryId: _categoryId,
          isFeatured: _isFeatured,
          imageUrls: imageUrls,
        );
      } else {
        await repo.createProduct(
          title: _title.text.trim(),
          description: _description.text.trim(),
          price: price,
          discountPrice: discount,
          stock: stock,
          categoryId: _categoryId,
          isFeatured: _isFeatured,
          imageUrls: imageUrls,
        );
      }

      ref.invalidate(adminProductsProvider);
      ref.invalidate(featuredProductsProvider);
      ref.invalidate(newArrivalsProvider);
      if (!mounted) return;
      showAppSnackBar(context,
          widget.isEditing ? 'Product updated' : 'Product created');
      context.pop();
    } on AppFailure catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Product' : 'New Product'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ImagePickerRow(
              existing: _existingImages,
              picked: _newImages,
              onAdd: _pickImages,
              onRemoveExisting: (url) =>
                  setState(() => _existingImages.remove(url)),
              onRemovePicked: (file) =>
                  setState(() => _newImages.remove(file)),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _title,
              label: 'Title',
              validator: (v) => Validators.required(v, field: 'Title'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _description,
              label: 'Description',
              maxLines: 4,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _price,
                    label: 'Price',
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    validator: (v) =>
                        Validators.positiveNumber(v, field: 'price'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _discount,
                    label: 'Discount price',
                    hint: 'Optional',
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _stock,
              label: 'Stock',
              keyboardType: TextInputType.number,
              validator: (v) => Validators.positiveNumber(v, field: 'stock'),
            ),
            const SizedBox(height: 16),
            categories.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const Text('Failed to load categories'),
              data: (items) => DropdownButtonFormField<String>(
                initialValue: items.any((c) => c.id == _categoryId)
                    ? _categoryId
                    : null,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in items)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Featured product'),
              subtitle: const Text('Show on the home featured section'),
              value: _isFeatured,
              onChanged: (v) => setState(() => _isFeatured = v),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : Text(widget.isEditing ? 'Save changes' : 'Create product'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerRow extends StatelessWidget {
  const _ImagePickerRow({
    required this.existing,
    required this.picked,
    required this.onAdd,
    required this.onRemoveExisting,
    required this.onRemovePicked,
  });

  final List<String> existing;
  final List<File> picked;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemoveExisting;
  final ValueChanged<File> onRemovePicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined),
                  SizedBox(height: 6),
                  Text('Add', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          for (final url in existing)
            _Thumb(
              child: AppNetworkImage(url: url, width: 100, height: 100),
              onRemove: () => onRemoveExisting(url),
            ),
          for (final file in picked)
            _Thumb(
              child: Image.file(file,
                  width: 100, height: 100, fit: BoxFit.cover),
              onRemove: () => onRemovePicked(file),
            ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.child, required this.onRemove});
  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: child,
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: const CircleAvatar(
                radius: 11,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
