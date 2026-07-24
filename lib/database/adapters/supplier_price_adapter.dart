import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/supplier_price.dart';

class SupplierPriceAdapter extends TypeAdapter<SupplierPrice> {
  @override
  final int typeId = HiveTypeIds.supplierPrice;

  @override
  SupplierPrice read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return SupplierPrice(
      id: fields[0] as String,
      productId: fields[1] as String,
      supplierId: fields[2] as String,
      purchasePrice: (fields[3] as num).toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
    );
  }

  @override
  void write(BinaryWriter writer, SupplierPrice obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.supplierId)
      ..writeByte(3)
      ..write(obj.purchasePrice)
      ..writeByte(4)
      ..write(obj.updatedAt.millisecondsSinceEpoch);
  }
}
