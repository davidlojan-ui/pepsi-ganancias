import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/customer_type.dart';
import '../../models/sale_item.dart';

class SaleItemAdapter extends TypeAdapter<SaleItem> {
  @override
  final int typeId = HiveTypeIds.saleItem;

  @override
  SaleItem read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return SaleItem(
      id: fields[0] as String,
      productId: fields[1] as String,
      productName: fields[2] as String,
      supplierId: fields[3] as String,
      supplierName: fields[4] as String,
      customerType: CustomerType.values[fields[5] as int],
      quantity: fields[6] as int,
      purchasePrice: (fields[7] as num).toDouble(),
      salePrice: (fields[8] as num).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(fields[9] as int),
    );
  }

  @override
  void write(BinaryWriter writer, SaleItem obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.supplierId)
      ..writeByte(4)
      ..write(obj.supplierName)
      ..writeByte(5)
      ..write(obj.customerType.index)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.purchasePrice)
      ..writeByte(8)
      ..write(obj.salePrice)
      ..writeByte(9)
      ..write(obj.timestamp.millisecondsSinceEpoch);
  }
}
