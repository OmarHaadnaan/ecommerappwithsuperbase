import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/app_user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (AppConfig.useMockBackend) {
    return ref.watch(mockProfileRepositoryProvider);
  }
  return SupabaseProfileRepository(ref.watch(supabaseClientProvider));
});

abstract class ProfileRepository {
  Future<AppUser> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
    String? profileImage,
  });
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AppUser> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
    String? profileImage,
  }) async {
    try {
      final payload = <String, dynamic>{
        'full_name': fullName,
        'phone': phone,
      };
      if (profileImage != null) {
        payload['profile_image'] = profileImage;
      }
      final data = await _client
          .from(Tables.users)
          .update(payload)
          .eq('id', userId)
          .select()
          .single();
      return AppUser.fromJson(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
