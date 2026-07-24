import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/suppliers_controller.dart';
import '../../models/supplier.dart';

Future<void> showSupplierFormDialog(
  BuildContext context,
  WidgetRef ref, {
  Supplier? existing,
}) {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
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
                existing == null ? 'Nuevo proveedor' : 'Editar proveedor',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre del proveedor'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingresa un nombre' : null,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration:
                    const InputDecoration(labelText: 'Teléfono (opcional)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: notesCtrl,
                decoration:
                    const InputDecoration(labelText: 'Observaciones (opcional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final controller = ref.read(suppliersControllerProvider.notifier);
                  if (existing == null) {
                    await controller.addSupplier(
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                      notes: notesCtrl.text,
                    );
                  } else {
                    await controller.updateSupplier(
                      existing,
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                      notes: notesCtrl.text,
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
