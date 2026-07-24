import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../models/app_settings.dart';

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = HiveTypeIds.appSettings;

  @override
  AppSettings read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    final rawMap = (fields[1] as Map?) ?? {};
    return AppSettings(
      currencySymbol: fields[0] as String,
      lastSupplierByProduct: rawMap.map(
        (key, value) => MapEntry(key as String, value as String),
      ),
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.currencySymbol)
      ..writeByte(1)
      ..write(obj.lastSupplierByProduct);
  }
}
