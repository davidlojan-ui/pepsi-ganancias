import '../database/hive_database.dart';
import '../models/supplier.dart';

abstract class SupplierRepository {
  List<Supplier> getAll();
  Supplier? getById(String id);
  Future<void> save(Supplier supplier);
  Future<void> delete(String id);
}

class HiveSupplierRepository implements SupplierRepository {
  @override
  List<Supplier> getAll() {
    final list = HiveDatabase.suppliersBox.values.toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  @override
  Supplier? getById(String id) {
    try {
      return HiveDatabase.suppliersBox.values.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Supplier supplier) async {
    await HiveDatabase.suppliersBox.put(supplier.id, supplier);
  }

  @override
  Future<void> delete(String id) async {
    await HiveDatabase.suppliersBox.delete(id);
    final priceKeysToDelete = HiveDatabase.supplierPricesBox.values
        .where((sp) => sp.supplierId == id)
        .map((sp) => sp.id)
        .toList();
    for (final key in priceKeysToDelete) {
      await HiveDatabase.supplierPricesBox.delete(key);
    }
  }
}
