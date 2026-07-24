import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/products_controller.dart';
import '../../models/product.dart';

/// Formulario para crear o editar un producto. Solo pide nombre y
/// los dos precios de venta (cliente / mayorista), tal como pide el
/// negocio: sin precio de compra aquí.
Future<void> showProductFormDialog(
  BuildContext context,
  WidgetRef ref, {
  Product? existing,
}) {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final clientCtrl =
      TextEditingController(text: existing?.clientPrice.toStringAsFixed(2) ?? '');
  final wholesaleCtrl = TextEditingController(
      text: existing?.wholesalePrice.toStringAsFixed(2) ?? '');
  final formKey = GlobalKey<FormState>();

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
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
                existing == null ? 'Nuevo producto' : 'Editar producto',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre del producto'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingresa un nombre' : null,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: clientCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Precio Cliente',
                  prefixText: '\$ ',
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: wholesaleCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Precio Mayorista',
                  prefixText: '\$ ',
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final controller = ref.read(productsControllerProvider.notifier);
                  final clientPrice = double.parse(clientCtrl.text.replaceAll(',', '.'));
                  final wholesalePrice =
                      double.parse(wholesaleCtrl.text.replaceAll(',', '.'));
                  if (existing == null) {
                    await controller.addProduct(
                      name: nameCtrl.text,
                      clientPrice: clientPrice,
                      wholesalePrice: wholesalePrice,
                    );
                  } else {
                    await controller.updateProduct(
                      existing,
                      name: nameCtrl.text,
                      clientPrice: clientPrice,
                      wholesalePrice: wholesalePrice,
                    );
                  }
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
}

String? _validatePrice(String? v) {
  if (v == null || v.trim().isEmpty) return 'Ingresa un precio';
  final parsed = double.tryParse(v.replaceAll(',', '.'));
  if (parsed == null || parsed < 0) return 'Precio inválido';
  return null;
}
