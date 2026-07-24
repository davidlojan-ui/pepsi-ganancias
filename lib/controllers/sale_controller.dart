import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/customer_type.dart';
import '../models/day_record.dart';
import '../models/product.dart';
import '../models/sale_item.dart';
import '../models/supplier.dart';
import '../models/supplier_price.dart';
import '../repositories/sale_repository.dart';
import '../repositories/settings_repository.dart';
import '../services/sales_calculator_service.dart';
import 'core_providers.dart';

class SaleController extends StateNotifier<List<SaleItem>> {
  final SaleRepository _saleRepository;
  final SettingsRepository _settingsRepository;
  final SalesCalculatorService _calculator;

  /// Tipo de cliente seleccionado actualmente para registrar la
  /// siguiente venta (Paso 1 del flujo).
  CustomerType selectedCustomerType = CustomerType.cliente;

  SaleController(this._saleRepository, this._settingsRepository, this._calculator)
      : super([]) {
    _load();
  }

  void _load() {
    state = _saleRepository.getCurrentSaleItems();
  }

  void setCustomerType(CustomerType type) {
    selectedCustomerType = type;
    // No necesita persistirse: es una preferencia de la sesión de registro.
    state = [...state];
  }

  String? lastSupplierForProduct(String productId) {
    return _settingsRepository.getLastSupplierForProduct(productId);
  }

  Future<void> registerSale({
    required Product product,
    required Supplier supplier,
    required SupplierPrice supplierPrice,
    required int quantity,
  }) async {
    final item = _calculator.buildSaleItem(
      product: product,
      supplier: supplier,
      supplierPrice: supplierPrice,
      customerType: selectedCustomerType,
      quantity: quantity,
    );
    await _saleRepository.addSaleItem(item);
    await _settingsRepository.setLastSupplierForProduct(product.id, supplier.id);
    _load();
  }

  Future<void> removeSale(String id) async {
    await _saleRepository.removeSaleItem(id);
    _load();
  }

  double get totalProfit => _calculator.totalProfit(state);

  int get totalQuantity => _calculator.totalQuantity(state);

  Future<DayRecord> finalizeDay() async {
    final record = await _saleRepository.finalizeDay();
    _load();
    return record;
  }
}

final saleControllerProvider =
    StateNotifierProvider<SaleController, List<SaleItem>>((ref) {
  return SaleController(
    ref.watch(saleRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(salesCalculatorServiceProvider),
  );
});
