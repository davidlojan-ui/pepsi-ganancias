import '../core/utils/id_generator.dart';
import '../models/customer_type.dart';
import '../models/product.dart';
import '../models/sale_item.dart';
import '../models/supplier.dart';
import '../models/supplier_price.dart';

/// Servicio de negocio: calcula automáticamente compra, venta y
/// ganancia. El usuario nunca escribe precios a mano.
class SalesCalculatorService {
  /// Construye la línea de venta (SaleItem) a partir de los datos
  /// elegidos por el usuario: producto, proveedor, tipo de cliente
  /// y cantidad. Todo lo demás (precios y ganancias) se calcula aquí.
  SaleItem buildSaleItem({
    required Product product,
    required Supplier supplier,
    required SupplierPrice supplierPrice,
    required CustomerType customerType,
    required int quantity,
  }) {
    final salePrice = product.priceFor(customerType);
    final purchasePrice = supplierPrice.purchasePrice;

    return SaleItem(
      id: IdGenerator.generate(),
      productId: product.id,
      productName: product.name,
      supplierId: supplier.id,
      supplierName: supplier.name,
      customerType: customerType,
      quantity: quantity,
      purchasePrice: purchasePrice,
      salePrice: salePrice,
      timestamp: DateTime.now(),
    );
  }

  double totalProfit(List<SaleItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalProfit);
  }

  int totalQuantity(List<SaleItem> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}
