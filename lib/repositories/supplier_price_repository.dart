import '../core/utils/id_generator.dart';
import '../database/hive_database.dart';
import '../models/supplier_price.dart';

abstract class SupplierPriceRepository {
  /// Todas las relaciones producto-proveedor para un producto dado.
  List<SupplierPrice> getByProduct(String productId);

  SupplierPrice? getByProductAndSupplier(String productId, String supplierId);

  /// Crea o actualiza el precio de compra de un proveedor para un producto.
  Future<void> upsert({
    required String productId,
    required String supplierId,
    required double purchasePrice,
  });

  Future<void> delete(String id);
}

class HiveSupplierPriceRepository implements SupplierPriceRepository {
  @override
  List<SupplierPrice> getByProduct(String productId) {
    return HiveDatabase.supplierPricesBox.values
        .where((sp) => sp.productId == productId)
        .toList();
  }

  @override
  SupplierPrice? getByProductAndSupplier(String productId, String supplierId) {
    try {
      return HiveDatabase.supplierPricesBox.values.firstWhere(
        (sp) => sp.productId == productId && sp.supplierId == supplierId,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> upsert({
    required String productId,
    required String supplierId,
    required double purchasePrice,
  }) async {
    final existing = getByProductAndSupplier(productId, supplierId);
    if (existing != null) {
      final updated = existing.copyWith(purchasePrice: purchasePrice);
      await HiveDatabase.supplierPricesBox.put(updated.id, updated);
    } else {
      final created = SupplierPrice(
        id: IdGenerator.generate(),
        productId: productId,
        supplierId: supplierId,
        purchasePrice: purchasePrice,
        updatedAt: DateTime.now(),
      );
      await HiveDatabase.supplierPricesBox.put(created.id, created);
    }
  }

  @override
  Future<void> delete(String id) async {
    await HiveDatabase.supplierPricesBox.delete(id);
  }
}
