/// Proveedor de mercadería. Cada proveedor puede vender muchos
/// productos y tiene su propio precio de compra por producto
/// (ver [SupplierPrice]).
class Supplier {
  final String id;
  String name;
  String? phone;
  String? notes;
  final DateTime createdAt;

  Supplier({
    required this.id,
    required this.name,
    this.phone,
    this.notes,
    required this.createdAt,
  });

  Supplier copyWith({
    String? name,
    String? phone,
    String? notes,
  }) {
    return Supplier(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}
