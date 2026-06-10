import 'dart:io';

import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  if (AppConfig.useMockBackend) {
    return ref.watch(mockStorageRepositoryProvider);
  }
  return SupabaseStorageRepository(ref.watch(supabaseClientProvider));
});

abstract class StorageRepository {
  Future<String> uploadFile({
    required String bucket,
    required File file,
    String? folder,
  });
}

/// Wraps Supabase Storage uploads and returns public URLs.
class SupabaseStorageRepository implements StorageRepository {
  SupabaseStorageRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String> uploadFile({
    required String bucket,
    required File file,
    String? folder,
  }) async {
    try {
      final dotIndex = file.path.lastIndexOf('.');
      final ext = dotIndex == -1 ? '' : file.path.substring(dotIndex);
      final name = '${DateTime.now().millisecondsSinceEpoch}'
          '_${file.hashCode.abs()}$ext';
      final path = folder == null ? name : '$folder/$name';
      await _client.storage.from(bucket).upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );
      return _client.storage.from(bucket).getPublicUrl(path);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
