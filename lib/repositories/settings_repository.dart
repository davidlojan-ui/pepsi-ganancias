import '../core/constants/app_constants.dart';
import '../database/hive_database.dart';
import '../models/app_settings.dart';

abstract class SettingsRepository {
  AppSettings get();
  Future<void> save(AppSettings settings);
  Future<void> setLastSupplierForProduct(String productId, String supplierId);
  String? getLastSupplierForProduct(String productId);
}

class HiveSettingsRepository implements SettingsRepository {
  @override
  AppSettings get() {
    return HiveDatabase.settingsBox.get(AppConstants.settingsKey) ??
        AppSettings.initial();
  }

  @override
  Future<void> save(AppSettings settings) async {
    await HiveDatabase.settingsBox.put(AppConstants.settingsKey, settings);
  }

  @override
  Future<void> setLastSupplierForProduct(
      String productId, String supplierId) async {
    final current = get();
    current.lastSupplierByProduct[productId] = supplierId;
    await save(current);
  }

  @override
  String? getLastSupplierForProduct(String productId) {
    return get().lastSupplierByProduct[productId];
  }
}
