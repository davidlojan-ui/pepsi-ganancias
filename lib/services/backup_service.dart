import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/utils/app_date_utils.dart';
import '../database/hive_database.dart';
import '../models/app_settings.dart';
import '../models/customer_type.dart';
import '../models/day_record.dart';
import '../models/product.dart';
import '../models/sale_item.dart';
import '../models/supplier.dart';
import '../models/supplier_price.dart';

/// Exporta/Importa toda la información local en un único archivo
/// JSON legible. Pensado para respaldos manuales (no hay nube ni
/// sincronización automática).
class BackupService {
  static const String _backupVersion = '1';

  Map<String, dynamic> _exportData() {
    final products = HiveDatabase.productsBox.values
        .map((p) => {
              'id': p.id,
              'name': p.name,
              'clientPrice': p.clientPrice,
              'wholesalePrice': p.wholesalePrice,
              'createdAt': p.createdAt.toIso8601String(),
              'updatedAt': p.updatedAt.toIso8601String(),
            })
        .toList();

    final suppliers = HiveDatabase.suppliersBox.values
        .map((s) => {
              'id': s.id,
              'name': s.name,
              'phone': s.phone,
              'notes': s.notes,
              'createdAt': s.createdAt.toIso8601String(),
            })
        .toList();

    final supplierPrices = HiveDatabase.supplierPricesBox.values
        .map((sp) => {
              'id': sp.id,
              'productId': sp.productId,
              'supplierId': sp.supplierId,
              'purchasePrice': sp.purchasePrice,
              'updatedAt': sp.updatedAt.toIso8601String(),
            })
        .toList();

    final currentSale =
        HiveDatabase.currentSaleBox.values.map(_saleItemToJson).toList();

    final history = HiveDatabase.historyBox.values
        .map((d) => {
              'id': d.id,
              'date': d.date.toIso8601String(),
              'closedAt': d.closedAt.toIso8601String(),
              'items': d.items.map(_saleItemToJson).toList(),
            })
        .toList();

    final settings = HiveDatabase.settingsBox.values.isNotEmpty
        ? HiveDatabase.settingsBox.values.first
        : AppSettings.initial();

    return {
      'backupVersion': _backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'products': products,
      'suppliers': suppliers,
      'supplierPrices': supplierPrices,
      'currentSale': currentSale,
      'history': history,
      'settings': {
        'currencySymbol': settings.currencySymbol,
        'lastSupplierByProduct': settings.lastSupplierByProduct,
      },
    };
  }

  Map<String, dynamic> _saleItemToJson(SaleItem s) => {
        'id': s.id,
        'productId': s.productId,
        'productName': s.productName,
        'supplierId': s.supplierId,
        'supplierName': s.supplierName,
        'customerType': s.customerType.name,
        'quantity': s.quantity,
        'purchasePrice': s.purchasePrice,
        'salePrice': s.salePrice,
        'timestamp': s.timestamp.toIso8601String(),
      };

  SaleItem _saleItemFromJson(Map<String, dynamic> j) => SaleItem(
        id: j['id'] as String,
        productId: j['productId'] as String,
        productName: j['productName'] as String,
        supplierId: j['supplierId'] as String,
        supplierName: j['supplierName'] as String,
        customerType: CustomerType.values.firstWhere(
          (t) => t.name == j['customerType'],
          orElse: () => CustomerType.cliente,
        ),
        quantity: j['quantity'] as int,
        purchasePrice: (j['purchasePrice'] as num).toDouble(),
        salePrice: (j['salePrice'] as num).toDouble(),
        timestamp: DateTime.parse(j['timestamp'] as String),
      );

  /// Genera el archivo de respaldo y abre el diálogo para
  /// compartirlo/guardarlo (WhatsApp, Drive, almacenamiento, etc).
  Future<String> exportBackup() async {
    final data = _exportData();
    final jsonStr = const JsonEncoder.withIndent('  ').convert(data);

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'respaldo_pepsi_ganancias_${AppDateUtils.todayKey()}.json';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonStr);

    await Share.shareXFiles([XFile(file.path)],
        text: 'Respaldo de Pepsi Ganancias');

    return file.path;
  }

  /// Permite elegir un archivo .json de respaldo y restaura toda
  /// la información (reemplaza los datos actuales).
  Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final data = jsonDecode(content) as Map<String, dynamic>;

    await HiveDatabase.productsBox.clear();
    for (final raw in (data['products'] as List? ?? [])) {
      final j = raw as Map<String, dynamic>;
      final product = Product(
        id: j['id'] as String,
        name: j['name'] as String,
        clientPrice: (j['clientPrice'] as num).toDouble(),
        wholesalePrice: (j['wholesalePrice'] as num).toDouble(),
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
      await HiveDatabase.productsBox.put(product.id, product);
    }

    await HiveDatabase.suppliersBox.clear();
    for (final raw in (data['suppliers'] as List? ?? [])) {
      final j = raw as Map<String, dynamic>;
      final supplier = Supplier(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String?,
        notes: j['notes'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
      await HiveDatabase.suppliersBox.put(supplier.id, supplier);
    }

    await HiveDatabase.supplierPricesBox.clear();
    for (final raw in (data['supplierPrices'] as List? ?? [])) {
      final j = raw as Map<String, dynamic>;
      final sp = SupplierPrice(
        id: j['id'] as String,
        productId: j['productId'] as String,
        supplierId: j['supplierId'] as String,
        purchasePrice: (j['purchasePrice'] as num).toDouble(),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
      await HiveDatabase.supplierPricesBox.put(sp.id, sp);
    }

    await HiveDatabase.currentSaleBox.clear();
    for (final raw in (data['currentSale'] as List? ?? [])) {
      final item = _saleItemFromJson(raw as Map<String, dynamic>);
      await HiveDatabase.currentSaleBox.put(item.id, item);
    }

    await HiveDatabase.historyBox.clear();
    for (final raw in (data['history'] as List? ?? [])) {
      final j = raw as Map<String, dynamic>;
      final record = DayRecord(
        id: j['id'] as String,
        date: DateTime.parse(j['date'] as String),
        closedAt: DateTime.parse(j['closedAt'] as String),
        items: (j['items'] as List)
            .map((it) => _saleItemFromJson(it as Map<String, dynamic>))
            .toList(),
      );
      await HiveDatabase.historyBox.put(record.id, record);
    }

    final settingsJson = data['settings'] as Map<String, dynamic>?;
    if (settingsJson != null) {
      final settings = AppSettings(
        currencySymbol: settingsJson['currencySymbol'] as String? ?? '\$',
        lastSupplierByProduct:
            (settingsJson['lastSupplierByProduct'] as Map?)?.map(
          (k, v) => MapEntry(k as String, v as String),
        ),
      );
      await HiveDatabase.settingsBox.clear();
      await HiveDatabase.settingsBox.put('app_settings_singleton', settings);
    }

    return true;
  }
}
