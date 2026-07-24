import 'sale_item.dart';

/// Registro permanente de un día ya finalizado ("Finalizar día").
/// [id] es la clave del día (yyyy-MM-dd) y sirve como identificador
/// único dentro del historial.
class DayRecord {
  final String id;
  final DateTime date;
  final List<SaleItem> items;
  final DateTime closedAt;

  DayRecord({
    required this.id,
    required this.date,
    required this.items,
    required this.closedAt,
  });

  int get totalProducts => items.fold(0, (sum, item) => sum + item.quantity);

  double get totalProfit =>
      items.fold(0.0, (sum, item) => sum + item.totalProfit);
}
