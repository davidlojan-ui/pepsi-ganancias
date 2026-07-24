/// Tipo de cliente para una venta: define qué precio del producto
/// se utiliza (cliente normal o mayorista).
enum CustomerType { cliente, mayorista }

extension CustomerTypeLabel on CustomerType {
  String get label {
    switch (this) {
      case CustomerType.cliente:
        return 'Cliente';
      case CustomerType.mayorista:
        return 'Mayorista';
    }
  }
}
