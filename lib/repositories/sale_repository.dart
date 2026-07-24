import '../core/utils/app_date_utils.dart';
import '../database/hive_database.dart';
import '../models/day_record.dart';
import '../models/sale_item.dart';

abstract class SaleRepository {
  /// Ventas del día actual (aún no finalizado).
  List<SaleItem> getCurrentSaleItems();

  Future<void> addSaleItem(SaleItem item);

  Future<void> removeSaleItem(String id);

  /// Cierra el día: mueve las ventas actuales al historial y
  /// limpia el registro del día en curso.
  Future<DayRecord> finalizeDay();

  List<DayRecord> getHistory();

  DayRecord? getHistoryDay(String dayKey);
}

class HiveSaleRepository implements SaleRepository {
  @override
  List<SaleItem> getCurrentSaleItems() {
    final list = HiveDatabase.currentSaleBox.values.toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  @override
  Future<void> addSaleItem(SaleItem item) async {
    await HiveDatabase.currentSaleBox.put(item.id, item);
  }

  @override
  Future<void> removeSaleItem(String id) async {
    await HiveDatabase.currentSaleBox.delete(id);
  }

  @override
  Future<DayRecord> finalizeDay() async {
    final items = HiveDatabase.currentSaleBox.values.toList();
    final now = DateTime.now();
    final key = AppDateUtils.dayKey(now);

    // Si ya existe un registro para hoy (por ejemplo, se finalizó
    // más de una vez en el mismo día), se acumulan los items.
    final existing = HiveDatabase.historyBox.get(key);
    final mergedItems = [...?existing?.items, ...items];

    final record = DayRecord(
      id: key,
      date: existing?.date ?? now,
      items: mergedItems,
      closedAt: now,
    );

    await HiveDatabase.historyBox.put(key, record);
    await HiveDatabase.currentSaleBox.clear();

    return record;
  }

  @override
  List<DayRecord> getHistory() {
    final list = HiveDatabase.historyBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  DayRecord? getHistoryDay(String dayKey) {
    return HiveDatabase.historyBox.get(dayKey);
  }
}
