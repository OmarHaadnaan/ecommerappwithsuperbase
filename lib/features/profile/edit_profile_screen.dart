import 'dart:io';

import 'package:ecommerce/core/config/supabase_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/utils/validators.dart';
import 'package:ecommerce/features/auth/providers/auth_provider.dart';
import 'package:ecommerce/repositories/profile_repository.dart';
import 'package:ecommerce/repositories/storage_repository.dart';
import 'package:ecommerce/widgets/app_network_image.dart';
import 'package:ecommerce/widgets/app_snackbar.dart';
import 'package:ecommerce/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  File? _pickedImage;
  bool _saving = false;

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
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _saving = true);
    try {
      String? imageUrl;
      if (_pickedImage != null) {
        imageUrl = await ref.read(storageRepositoryProvider).uploadFile(
              bucket: SupabaseConfig.avatarsBucket,
              file: _pickedImage!,
              folder: user.id,
            );
      }
      final updated = await ref.read(profileRepositoryProvider).updateProfile(
            userId: user.id,
            fullName: _name.text.trim(),
            phone: _phone.text.trim(),
            profileImage: imageUrl,
          );
      ref.read(authControllerProvider.notifier).setProfile(updated);
      if (!mounted) return;
      showAppSnackBar(context, 'Profile updated');
      context.pop();
    } on AppFailure catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    child: ClipOval(
                      child: SizedBox(
                        width: 104,
                        height: 104,
                        child: _pickedImage != null
                            ? Image.file(_pickedImage!, fit: BoxFit.cover)
                            : (user?.profileImage != null &&
                                    user!.profileImage!.isNotEmpty
                                ? AppNetworkImage(url: user.profileImage)
                                : const Icon(Icons.person, size: 52)),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: theme.colorScheme.primary,
                      child: IconButton(
                        iconSize: 18,
                        icon: Icon(Icons.camera_alt,
                            color: theme.colorScheme.onPrimary),
                        onPressed: _pickImage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            AppTextField(
              controller: _name,
              label: 'Full name',
              prefixIcon: Icons.person_outline,
              validator: (v) => Validators.required(v, field: 'Full name'),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _phone,
              label: 'Phone',
              hint: AppConstants.phoneHint,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Text('Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
