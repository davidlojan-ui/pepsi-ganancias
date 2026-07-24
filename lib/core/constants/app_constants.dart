/// Nombres de las cajas (boxes) de Hive.
/// Centralizados aquí para evitar strings mágicos repetidos por la app.
class HiveBoxes {
  HiveBoxes._();

  static const String products = 'box_products';
  static const String suppliers = 'box_suppliers';
  static const String supplierPrices = 'box_supplier_prices';
  static const String currentSale = 'box_current_sale';
  static const String history = 'box_history';
  static const String settings = 'box_settings';
}

/// typeId únicos para cada TypeAdapter de Hive (deben ser estables:
/// nunca reutilizar un mismo número para dos modelos distintos).
class HiveTypeIds {
  HiveTypeIds._();

  static const int product = 0;
  static const int supplier = 1;
  static const int supplierPrice = 2;
  static const int customerType = 3;
  static const int saleItem = 4;
  static const int dayRecord = 5;
  static const int appSettings = 6;
}

class AppConstants {
  AppConstants._();

  static const String appName = 'Pepsi Ganancias';

  /// Clave fija bajo la cual se guarda el único registro de configuración.
  static const String settingsKey = 'app_settings_singleton';

  static const String defaultCurrencySymbol = '\$';
}
