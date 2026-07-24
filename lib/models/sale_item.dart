import 'customer_type.dart';

/// Una línea de venta registrada. Guarda una "fotografía" de los
/// precios usados en el momento de la venta: si luego el proveedor
/// cambia su precio de compra o el producto cambia su precio de
/// venta, esta venta ya registrada NO se modifica.
class SaleItem {
  final String id;
  final String productId;
  final String productName;
  final String supplierId;
  final String supplierName;
  final CustomerType customerType;
  final int quantity;
  final double purchasePrice;
  final double salePrice;
  final DateTime timestamp;

  SaleItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.supplierId,
    required this.supplierName,
    required this.customerType,
    required this.quantity,
    required this.purchasePrice,
    required this.salePrice,
    required this.timestamp,
  });

  double get unitProfit => salePrice - purchasePrice;

  double get totalProfit => unitProfit * quantity;

  double get totalSale => salePrice * quantity;

  double get totalPurchase => purchasePrice * quantity;
}
