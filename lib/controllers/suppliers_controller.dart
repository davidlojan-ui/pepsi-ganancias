import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/id_generator.dart';
import '../models/supplier.dart';
import '../repositories/supplier_repository.dart';
import 'core_providers.dart';

class SuppliersController extends StateNotifier<List<Supplier>> {
  final SupplierRepository _repository;

  SuppliersController(this._repository) : super([]) {
    _load();
  }

  void _load() {
    state = _repository.getAll();
  }

  Future<void> addSupplier({
    required String name,
    String? phone,
    String? notes,
  }) async {
    final supplier = Supplier(
      id: IdGenerator.generate(),
      name: name.trim(),
      phone: (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
      notes: (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.save(supplier);
    _load();
  }

  Future<void> updateSupplier(
    Supplier supplier, {
    required String name,
    String? phone,
    String? notes,
  }) async {
    final updated = supplier.copyWith(
      name: name.trim(),
      phone: (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
      notes: (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
    );
    await _repository.save(updated);
    _load();
  }

  Future<void> deleteSupplier(String id) async {
    await _repository.delete(id);
    _load();
  }
}

final suppliersControllerProvider =
    StateNotifierProvider<SuppliersController, List<Supplier>>((ref) {
  return SuppliersController(ref.watch(supplierRepositoryProvider));
});
