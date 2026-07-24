import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/day_record.dart';
import '../../models/sale_item.dart';

class DayRecordAdapter extends TypeAdapter<DayRecord> {
  @override
  final int typeId = HiveTypeIds.dayRecord;

  @override
  DayRecord read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return DayRecord(
      id: fields[0] as String,
      date: DateTime.fromMillisecondsSinceEpoch(fields[1] as int),
      items: (fields[2] as List).cast<SaleItem>(),
      closedAt: DateTime.fromMillisecondsSinceEpoch(fields[3] as int),
    );
  }

  @override
  void write(BinaryWriter writer, DayRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date.millisecondsSinceEpoch)
      ..writeByte(2)
      ..write(obj.items)
      ..writeByte(3)
      ..write(obj.closedAt.millisecondsSinceEpoch);
  }
}
