import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_constants.dart';
import '../models/app_settings.dart';
import '../models/day_record.dart';
import '../models/product.dart';
import '../models/sale_item.dart';
import '../models/supplier.dart';
import '../models/supplier_price.dart';
import 'adapters/app_settings_adapter.dart';
import 'adapters/customer_type_adapter.dart';
import 'adapters/day_record_adapter.dart';
import 'adapters/product_adapter.dart';
import 'adapters/sale_item_adapter.dart';
import 'adapters/supplier_adapter.dart';
import 'adapters/supplier_price_adapter.dart';

/// Punto único de inicialización de la base de datos local (Hive).
/// Toda la información vive en el dispositivo: no hay servidores,
/// no hay internet, no hay cuentas.
class HiveDatabase {
  HiveDatabase._();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(SupplierAdapter());
    Hive.registerAdapter(SupplierPriceAdapter());
    Hive.registerAdapter(CustomerTypeAdapter());
    Hive.registerAdapter(SaleItemAdapter());
    Hive.registerAdapter(DayRecordAdapter());
    Hive.registerAdapter(AppSettingsAdapter());

    await Future.wait([
      Hive.openBox<Product>(HiveBoxes.products),
      Hive.openBox<Supplier>(HiveBoxes.suppliers),
      Hive.openBox<SupplierPrice>(HiveBoxes.supplierPrices),
      Hive.openBox<SaleItem>(HiveBoxes.currentSale),
      Hive.openBox<DayRecord>(HiveBoxes.history),
      Hive.openBox<AppSettings>(HiveBoxes.settings),
    ]);

    // Crea la configuración inicial si es la primera vez que se abre la app.
    final settingsBox = Hive.box<AppSettings>(HiveBoxes.settings);
    if (!settingsBox.containsKey(AppConstants.settingsKey)) {
      await settingsBox.put(AppConstants.settingsKey, AppSettings.initial());
    }

    _initialized = true;
  }

  static Box<Product> get productsBox => Hive.box<Product>(HiveBoxes.products);

  static Box<Supplier> get suppliersBox => Hive.box<Supplier>(HiveBoxes.suppliers);

  static Box<SupplierPrice> get supplierPricesBox =>
      Hive.box<SupplierPrice>(HiveBoxes.supplierPrices);

  static Box<SaleItem> get currentSaleBox => Hive.box<SaleItem>(HiveBoxes.currentSale);

  static Box<DayRecord> get historyBox => Hive.box<DayRecord>(HiveBoxes.history);

  static Box<AppSettings> get settingsBox => Hive.box<AppSettings>(HiveBoxes.settings);

  /// Elimina absolutamente todos los datos locales (usado desde
  /// Configuración > "Eliminar toda la información").
  static Future<void> wipeAll() async {
    await productsBox.clear();
    await suppliersBox.clear();
    await supplierPricesBox.clear();
    await currentSaleBox.clear();
    await historyBox.clear();
    await settingsBox.clear();
    await settingsBox.put(AppConstants.settingsKey, AppSettings.initial());
  }
}
