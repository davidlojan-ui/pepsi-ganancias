import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/customer_type.dart';

class CustomerTypeAdapter extends TypeAdapter<CustomerType> {
  @override
  final int typeId = HiveTypeIds.customerType;

  @override
  CustomerType read(BinaryReader reader) {
    final index = reader.readByte();
    return CustomerType.values[index];
  }

  @override
  void write(BinaryWriter writer, CustomerType obj) {
    writer.writeByte(obj.index);
  }
}
