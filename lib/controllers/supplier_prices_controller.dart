import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/supplier_price.dart';
import '../repositories/supplier_price_repository.dart';
import 'core_providers.dart';

/// Expone, para un producto dado, la lista de precios de compra
/// registrados por cada proveedor. Se reconstruye cada vez que se
/// invalida (por ejemplo, tras editar un precio).
class SupplierPricesController
    extends StateNotifier<Map<String, List<SupplierPrice>>> {
  final SupplierPriceRepository _repository;

  SupplierPricesController(this._repository) : super({});

  List<SupplierPrice> forProduct(String productId) {
    if (!state.containsKey(productId)) {
      final list = _repository.getByProduct(productId);
      state = {...state, productId: list};
    }
    return state[productId] ?? [];
  }

  Future<void> setPrice({
    required String productId,
    required String supplierId,
    required double purchasePrice,
  }) async {
    await _repository.upsert(
      productId: productId,
      supplierId: supplierId,
      purchasePrice: purchasePrice,
    );
    _refresh(productId);
  }

  Future<void> removePrice(String id, String productId) async {
    await _repository.delete(id);
    _refresh(productId);
  }

  void _refresh(String productId) {
    final list = _repository.getByProduct(productId);
    state = {...state, productId: list};
  }
}

final supplierPricesControllerProvider = StateNotifierProvider<
    SupplierPricesController, Map<String, List<SupplierPrice>>>((ref) {
  return SupplierPricesController(ref.watch(supplierPriceRepositoryProvider));
});
