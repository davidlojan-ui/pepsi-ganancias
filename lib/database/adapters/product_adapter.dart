import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/product.dart';

/// Adapter escrito a mano (sin build_runner) para persistir [Product]
/// en Hive. Cada campo se lee/escribe en un orden fijo por índice.
class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = HiveTypeIds.product;

  @override
  Product read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as String,
      name: fields[1] as String,
      clientPrice: (fields[2] as num).toDouble(),
      wholesalePrice: (fields[3] as num).toDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[5] as int),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.clientPrice)
      ..writeByte(3)
      ..write(obj.wholesalePrice)
      ..writeByte(4)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(5)
      ..write(obj.updatedAt.millisecondsSinceEpoch);
  }
}
