import '../database/hive_database.dart';
import '../models/product.dart';

/// Contrato de acceso a datos de productos. Definido como interfaz
/// para poder cambiar la fuente de datos en el futuro (por ejemplo,
/// sincronización en la nube) sin tocar la capa de UI/controllers.
abstract class ProductRepository {
  List<Product> getAll();
  Product? getById(String id);
  Future<void> save(Product product);
  Future<void> delete(String id);
}

class HiveProductRepository implements ProductRepository {
  @override
  List<Product> getAll() {
    final list = HiveDatabase.productsBox.values.toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  @override
  Product? getById(String id) {
    try {
      return HiveDatabase.productsBox.values.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Product product) async {
    await HiveDatabase.productsBox.put(product.id, product);
  }

  @override
  Future<void> delete(String id) async {
    await HiveDatabase.productsBox.delete(id);
    // Limpia también las relaciones de precio de proveedor asociadas.
    final priceKeysToDelete = HiveDatabase.supplierPricesBox.values
        .where((sp) => sp.productId == id)
        .map((sp) => sp.id)
        .toList();
    for (final key in priceKeysToDelete) {
      await HiveDatabase.supplierPricesBox.delete(key);
    }
  }
}
