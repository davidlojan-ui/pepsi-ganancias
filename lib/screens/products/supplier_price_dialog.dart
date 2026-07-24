import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/suppliers_controller.dart';
import '../../controllers/supplier_prices_controller.dart';
import '../../models/supplier.dart';
import '../../models/supplier_price.dart';

Future<void> showSupplierPriceDialog(
  BuildContext context,
  WidgetRef ref, {
  required String productId,
  SupplierPrice? existing,
}) {
  final suppliers = ref.read(suppliersControllerProvider);
  final priceCtrl = TextEditingController(
      text: existing?.purchasePrice.toStringAsFixed(2) ?? '');
  final formKey = GlobalKey<FormState>();

  Supplier? selected = existing == null
      ? null
      : suppliers.where((s) => s.id == existing.supplierId).firstOrNull;

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? 'Agregar proveedor' : 'Editar precio de compra',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  if (existing == null)
                    DropdownButtonFormField<Supplier>(
                      value: selected,
                      decoration: const InputDecoration(labelText: 'Proveedor'),
                      items: suppliers
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                          .toList(),
                      onChanged: (v) => setState(() => selected = v),
                      validator: (v) => v == null ? 'Selecciona un proveedor' : null,
                    )
                  else
                    Text(
                      selected?.name ?? '',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio de compra',
                      prefixText: '\$ ',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Ingresa un precio';
                      final parsed = double.tryParse(v.replaceAll(',', '.'));
                      if (parsed == null || parsed < 0) return 'Precio inválido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      if (selected == null) return;
                      final price =
                          double.parse(priceCtrl.text.replaceAll(',', '.'));
                      await ref
                          .read(supplierPricesControllerProvider.notifier)
                          .setPrice(
                            productId: productId,
                            supplierId: selected!.id,
                            purchasePrice: price,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

extension _FirstOrNullExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
