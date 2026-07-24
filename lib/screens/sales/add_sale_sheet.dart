import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/products_controller.dart';
import '../../controllers/sale_controller.dart';
import '../../controllers/supplier_prices_controller.dart';
import '../../controllers/suppliers_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../models/customer_type.dart';
import '../../models/product.dart';
import '../../models/supplier.dart';
import '../../models/supplier_price.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money_text.dart';

/// Asistente rápido para registrar una venta:
/// Paso 3: elegir producto (con buscador)
/// Paso 4: elegir proveedor (solo los que venden ese producto,
///          con el último usado preseleccionado)
/// Paso 5: ingresar cantidad
/// Todo se calcula automáticamente al confirmar.
Future<void> showAddSaleSheet(BuildContext context, WidgetRef ref) async {
  final products = ref.read(productsControllerProvider);

  if (products.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Primero agrega productos en la pestaña Productos')),
    );
    return;
  }

  final product = await _pickProduct(context, products);
  if (product == null || !context.mounted) return;

  final pricesController = ref.read(supplierPricesControllerProvider.notifier);
  final prices = pricesController.forProduct(product.id);

  if (prices.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '"${product.name}" no tiene proveedores asignados. Agrégalos desde Productos.'),
      ),
    );
    return;
  }

  final suppliers = ref.read(suppliersControllerProvider);
  final saleController = ref.read(saleControllerProvider.notifier);
  final lastSupplierId = saleController.lastSupplierForProduct(product.id);

  final supplierPrice = await _pickSupplier(
    context,
    prices: prices,
    suppliers: suppliers,
    lastSupplierId: lastSupplierId,
  );
  if (supplierPrice == null || !context.mounted) return;

  final supplier = suppliers.firstWhere((s) => s.id == supplierPrice.supplierId);

  final quantity = await _pickQuantity(
    context,
    product: product,
    supplier: supplier,
    supplierPrice: supplierPrice,
    customerType: saleController.selectedCustomerType,
  );
  if (quantity == null || quantity <= 0 || !context.mounted) return;

  await saleController.registerSale(
    product: product,
    supplier: supplier,
    supplierPrice: supplierPrice,
    quantity: quantity,
  );
}

Future<Product?> _pickProduct(BuildContext context, List<Product> products) {
  return showModalBottomSheet<Product>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      String query = '';
      return StatefulBuilder(
        builder: (ctx, setState) {
          final filtered = query.trim().isEmpty
              ? products
              : products
                  .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
                  .toList();
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.75,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Selecciona un producto',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Buscar producto...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtered.isEmpty
                        ? const EmptyState(
                            icon: Icons.search_off,
                            title: 'Sin resultados',
                            subtitle: 'Intenta con otro nombre',
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (ctx, i) {
                              final p = filtered[i];
                              return ListTile(
                                title: Text(p.name,
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                onTap: () => Navigator.of(ctx).pop(p),
                              );
                            },
                          ),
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

Future<SupplierPrice?> _pickSupplier(
  BuildContext context, {
  required List<SupplierPrice> prices,
  required List<Supplier> suppliers,
  required String? lastSupplierId,
}) {
  // Ordena mostrando primero el último proveedor usado para este producto.
  final sorted = [...prices];
  if (lastSupplierId != null) {
    sorted.sort((a, b) {
      if (a.supplierId == lastSupplierId) return -1;
      if (b.supplierId == lastSupplierId) return 1;
      return 0;
    });
  }

  return showModalBottomSheet<SupplierPrice>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Selecciona el proveedor',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Solo se muestran proveedores de este producto',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.5,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sorted.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final sp = sorted[i];
                  final supplier = suppliers.firstWhere((s) => s.id == sp.supplierId);
                  final isLast = sp.supplierId == lastSupplierId;
                  return ListTile(
                    title: Text(supplier.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Row(
                      children: [
                        const Text('Compra: ', style: TextStyle(fontSize: 13)),
                        MoneyText(sp.purchasePrice, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                    trailing: isLast
                        ? const Chip(
                            label: Text('Último usado', style: TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          )
                        : null,
                    onTap: () => Navigator.of(ctx).pop(sp),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<int?> _pickQuantity(
  BuildContext context, {
  required Product product,
  required Supplier supplier,
  required SupplierPrice supplierPrice,
  required CustomerType customerType,
}) {
  final controller = TextEditingController(text: '1');
  final salePrice = product.priceFor(customerType);
  final unitProfit = salePrice - supplierPrice.purchasePrice;

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final qty = int.tryParse(controller.text) ?? 0;
          final totalProfit = unitProfit * qty;

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(product.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                Text('${supplier.name} · ${customerType.label}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _StepperButton(
                      icon: Icons.remove,
                      onTap: () {
                        final v = (int.tryParse(controller.text) ?? 1) - 1;
                        setState(() => controller.text = (v < 1 ? 1 : v).toString());
                      },
                    ),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: controller,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                        decoration: const InputDecoration(border: InputBorder.none),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    _StepperButton(
                      icon: Icons.add,
                      onTap: () {
                        final v = (int.tryParse(controller.text) ?? 0) + 1;
                        setState(() => controller.text = v.toString());
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _CalcRow(label: 'Compra', value: supplierPrice.purchasePrice),
                        _CalcRow(label: 'Venta', value: salePrice),
                        const Divider(height: 20),
                        _CalcRow(label: 'Ganancia unitaria', value: unitProfit),
                        _CalcRow(
                          label: 'Ganancia total',
                          value: totalProfit,
                          bold: true,
                          color: AppColors.success,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: qty > 0
                      ? () => Navigator.of(ctx).pop(qty)
                      : null,
                  child: const Text('Registrar venta'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon),
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  final Color? color;

  const _CalcRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: bold ? 15 : 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: bold ? AppColors.textPrimary : AppColors.textSecondary,
              )),
          MoneyText(
            value,
            style: TextStyle(
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
