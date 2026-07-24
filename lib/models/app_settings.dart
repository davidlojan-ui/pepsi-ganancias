/// Configuración general de la app. Existe un único registro
/// (singleton) guardado bajo [AppConstants.settingsKey].
class AppSettings {
  String currencySymbol;

  /// Último proveedor usado por cada producto (productId -> supplierId).
  /// Se usa para pre-seleccionar automáticamente el proveedor al
  /// registrar una nueva venta del mismo producto.
  Map<String, String> lastSupplierByProduct;

  AppSettings({
    required this.currencySymbol,
    Map<String, String>? lastSupplierByProduct,
  }) : lastSupplierByProduct = lastSupplierByProduct ?? {};

  factory AppSettings.initial() => AppSettings(currencySymbol: '\$');
}
