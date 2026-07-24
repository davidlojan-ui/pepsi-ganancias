import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/products_controller.dart';
import '../../controllers/suppliers_controller.dart';
import '../../controllers/supplier_prices_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/product.dart';
import '../../models/supplier_price.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money_text.dart';
import 'product_form_dialog.dart';
import 'supplier_price_dialog.dart';

/// Detalle de un producto: permite editar sus precios de venta y
/// administrar el precio de compra de cada proveedor para este
/// producto específico (relación producto-proveedor).
class ProductDetailScreen extends ConsumerWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsControllerProvider);
    final current = products.firstWhere(
      (p) => p.id == product.id,
      orElse: () => product,
    );

    final suppliers = ref.watch(suppliersControllerProvider);
    ref.watch(supplierPricesControllerProvider);
    final pricesController = ref.read(supplierPricesControllerProvider.notifier);
    final prices = pricesController.forProduct(current.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                showProductFormDialog(context, ref, existing: current),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: 'Eliminar producto',
                message:
                    '¿Eliminar "${current.name}"? También se eliminarán sus precios de proveedor.',
                confirmLabel: 'Eliminar',
                danger: true,
              );
              if (confirmed) {
                await ref
                    .read(productsControllerProvider.notifier)
                    .deleteProduct(current.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _PriceLabel(label: 'Cliente', value: current.clientPrice),
                  ),
                  Container(width: 1, height: 40, color: AppColors.border),
                  Expanded(
                    child:
                        _PriceLabel(label: 'Mayorista', value: current.wholesalePrice),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Proveedores y precios de compra',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: suppliers.isEmpty
                    ? null
                    : () => showSupplierPriceDialog(
                          context,
                          ref,
                          productId: current.id,
                        ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Agregar'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (suppliers.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Primero crea proveedores en la pestaña "Proveedores".',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else if (prices.isEmpty)
            const EmptyState(
              icon: Icons.local_shipping_outlined,
              title: 'Sin proveedores asignados',
              subtitle: 'Agrega un proveedor y su precio de compra',
            )
          else
            ...prices.map((sp) => _SupplierPriceTile(
                  supplierPrice: sp,
                  productId: current.id,
                )),
        ],
      ),
    );
  }
}

class _PriceLabel extends StatelessWidget {
  final String label;
  final double value;

  const _PriceLabel({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        MoneyText(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _SupplierPriceTile extends ConsumerWidget {
  final SupplierPrice supplierPrice;
  final String productId;

  const _SupplierPriceTile({required this.supplierPrice, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(suppliersControllerProvider);
    final supplier = suppliers.where((s) => s.id == supplierPrice.supplierId);
    final name = supplier.isNotEmpty ? supplier.first.name : 'Proveedor eliminado';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Row(
          children: [
            const Text('Compra: ', style: TextStyle(fontSize: 13)),
            MoneyText(supplierPrice.purchasePrice, style: const TextStyle(fontSize: 13)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => showSupplierPriceDialog(
                context,
                ref,
                productId: productId,
                existing: supplierPrice,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20, color: AppColors.danger),
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Quitar proveedor',
                  message: '¿Quitar a "$name" de este producto?',
                  confirmLabel: 'Quitar',
                  danger: true,
                );
                if (confirmed) {
                  await ref
                      .read(supplierPricesControllerProvider.notifier)
                      .removePrice(supplierPrice.id, productId);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
