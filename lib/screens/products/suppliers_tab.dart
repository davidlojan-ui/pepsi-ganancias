import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/suppliers_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/supplier.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import 'supplier_form_dialog.dart';

class SuppliersTab extends ConsumerWidget {
  const SuppliersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(suppliersControllerProvider);

    return Scaffold(
      body: suppliers.isEmpty
          ? const EmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'Sin proveedores',
              subtitle: 'Agrega tu primer proveedor con el botón +',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: suppliers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => _SupplierTile(supplier: suppliers[i]),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showSupplierFormDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SupplierTile extends ConsumerWidget {
  final Supplier supplier;

  const _SupplierTile({required this.supplier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: supplier.phone != null || supplier.notes != null
            ? Text(
                [
                  if (supplier.phone != null) supplier.phone!,
                  if (supplier.notes != null) supplier.notes!,
                ].join(' · '),
                style: const TextStyle(fontSize: 13),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () =>
                  showSupplierFormDialog(context, ref, existing: supplier),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Eliminar proveedor',
                  message:
                      '¿Eliminar "${supplier.name}"? Se quitarán también sus precios de compra.',
                  confirmLabel: 'Eliminar',
                  danger: true,
                );
                if (confirmed) {
                  await ref
                      .read(suppliersControllerProvider.notifier)
                      .deleteSupplier(supplier.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
