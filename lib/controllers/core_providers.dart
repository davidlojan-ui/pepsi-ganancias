import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/product_repository.dart';
import '../repositories/sale_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/supplier_price_repository.dart';
import '../repositories/supplier_repository.dart';
import '../services/backup_service.dart';
import '../services/sales_calculator_service.dart';

/// Instancias únicas (singletons) de repositorios y servicios,
/// inyectadas mediante Riverpod hacia los controllers/screens.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return HiveProductRepository();
});

final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  return HiveSupplierRepository();
});

final supplierPriceRepositoryProvider =
    Provider<SupplierPriceRepository>((ref) {
  return HiveSupplierPriceRepository();
});

final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  return HiveSaleRepository();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return HiveSettingsRepository();
});

final salesCalculatorServiceProvider = Provider<SalesCalculatorService>((ref) {
  return SalesCalculatorService();
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService();
});
