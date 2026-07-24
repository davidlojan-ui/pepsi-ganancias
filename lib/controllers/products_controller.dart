import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import 'core_providers.dart';

class ProductsController extends StateNotifier<List<Product>> {
  final ProductRepository _repository;

  ProductsController(this._repository) : super([]) {
    _load();
  }

  void _load() {
    state = _repository.getAll();
  }

  Future<void> addProduct({
    required String name,
    required double clientPrice,
    required double wholesalePrice,
  }) async {
    final now = DateTime.now();
    final product = Product(
      id: IdGenerator.generate(),
      name: name.trim(),
      clientPrice: clientPrice,
      wholesalePrice: wholesalePrice,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.save(product);
    _load();
  }

  Future<void> updateProduct(
    Product product, {
    required String name,
    required double clientPrice,
    required double wholesalePrice,
  }) async {
    final updated = product.copyWith(
      name: name.trim(),
      clientPrice: clientPrice,
      wholesalePrice: wholesalePrice,
    );
    await _repository.save(updated);
    _load();
  }

  Future<void> deleteProduct(String id) async {
    await _repository.delete(id);
    _load();
  }

  List<Product> search(String query) {
    if (query.trim().isEmpty) return state;
    final q = query.toLowerCase();
    return state.where((p) => p.name.toLowerCase().contains(q)).toList();
  }
}

final productsControllerProvider =
    StateNotifierProvider<ProductsController, List<Product>>((ref) {
  return ProductsController(ref.watch(productRepositoryProvider));
});
