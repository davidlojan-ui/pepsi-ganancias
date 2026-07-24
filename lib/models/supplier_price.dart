/// Relación Producto-Proveedor: cada proveedor tiene su propio
/// precio de compra para cada producto. Editable en cualquier
/// momento sin afectar ventas ya registradas (esas conservan
/// los precios usados en su momento, ver [SaleItem]).
class SupplierPrice {
  final String id;
  final String productId;
  final String supplierId;
  double purchasePrice;
  DateTime updatedAt;

  SupplierPrice({
    required this.id,
    required this.productId,
    required this.supplierId,
    required this.purchasePrice,
    required this.updatedAt,
  });

  SupplierPrice copyWith({double? purchasePrice}) {
    return SupplierPrice(
      id: id,
      productId: productId,
      supplierId: supplierId,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      updatedAt: DateTime.now(),
    );
  }
}
