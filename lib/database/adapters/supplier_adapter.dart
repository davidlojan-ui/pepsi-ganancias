import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/supplier.dart';

class SupplierAdapter extends TypeAdapter<Supplier> {
  @override
  final int typeId = HiveTypeIds.supplier;

  @override
  Supplier read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return Supplier(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String?,
      notes: fields[3] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
    );
  }

  @override
  void write(BinaryWriter writer, Supplier obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.notes)
      ..writeByte(4)
      ..write(obj.createdAt.millisecondsSinceEpoch);
  }
}
