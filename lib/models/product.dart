import 'customer_type.dart';

/// Producto del catálogo. Solo contiene los precios de venta
/// (cliente y mayorista). El precio de compra NO vive aquí:
/// depende de cada proveedor (ver [SupplierPrice]).
class Product {
  final String id;
  String name;
  double clientPrice;
  double wholesalePrice;
  final DateTime createdAt;
  DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.clientPrice,
    required this.wholesalePrice,
    required this.createdAt,
    required this.updatedAt,
  });

  double priceFor(CustomerType type) {
    return type == CustomerType.cliente ? clientPrice : wholesalePrice;
  }

  Product copyWith({
    String? name,
    double? clientPrice,
    double? wholesalePrice,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      clientPrice: clientPrice ?? this.clientPrice,
      wholesalePrice: wholesalePrice ?? this.wholesalePrice,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
