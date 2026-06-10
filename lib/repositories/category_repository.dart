import 'package:ecommerce/core/config/app_config.dart';
import 'package:ecommerce/core/constants/app_constants.dart';
import 'package:ecommerce/core/error/failure.dart';
import 'package:ecommerce/core/providers/supabase_providers.dart';
import 'package:ecommerce/mock/mock_repositories.dart';
import 'package:ecommerce/models/category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  if (AppConfig.useMockBackend) {
    return ref.watch(mockCategoryRepositoryProvider);
  }
  return SupabaseCategoryRepository(ref.watch(supabaseClientProvider));
});

abstract class CategoryRepository {
  Future<List<Category>> fetchCategories();
  Future<Category> createCategory({required String name, String? image});
  Future<Category> updateCategory({
    required String id,
    required String name,
    String? image,
  });
  Future<void> deleteCategory(String id);
}

class SupabaseCategoryRepository implements CategoryRepository {
  SupabaseCategoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Category>> fetchCategories() async {
    try {
      final data = await _client
          .from(Tables.categories)
          .select()
          .order('name', ascending: true);
      return (data as List)
          .map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<Category> createCategory({
    required String name,
    String? image,
  }) async {
    try {
      final data = await _client
          .from(Tables.categories)
          .insert({'name': name, 'image': image})
          .select()
          .single();
      return Category.fromJson(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<Category> updateCategory({
    required String id,
    required String name,
    String? image,
  }) async {
    try {
      final data = await _client
          .from(Tables.categories)
          .update({'name': name, 'image': image})
          .eq('id', id)
          .select()
          .single();
      return Category.fromJson(data);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _client.from(Tables.categories).delete().eq('id', id);
    } catch (e) {
      throw AppFailure.from(e);
    }
  }
}
