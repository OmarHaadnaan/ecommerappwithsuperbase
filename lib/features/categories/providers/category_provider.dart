import 'package:ecommerce/models/category.dart';
import 'package:ecommerce/repositories/category_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(categoryRepositoryProvider).fetchCategories();
});
