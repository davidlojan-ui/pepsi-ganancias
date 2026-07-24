import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/sale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_date_utils.dart';
import '../../models/customer_type.dart';
import '../../models/sale_item.dart';
import '../../widgets/big_choice_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money_text.dart';
import 'add_sale_sheet.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(saleControllerProvider);
    final controller = ref.read(saleControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar ventas'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => _finalizeDay(context, ref),
              child: const Text('Finalizar día'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                BigChoiceButton(
                  label: 'Cliente',
                  icon: Icons.person_outline,
                  selected: controller.selectedCustomerType == CustomerType.cliente,
                  onTap: () => controller.setCustomerType(CustomerType.cliente),
                ),
                const SizedBox(width: 12),
                BigChoiceButton(
                  label: 'Mayorista',
                  icon: Icons.storefront_outlined,
                  selected: controller.selectedCustomerType == CustomerType.mayorista,
                  onTap: () => controller.setCustomerType(CustomerType.mayorista),
                ),
              ],
            ),
          ),
          _DaySummaryCard(items: items),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.point_of_sale_outlined,
                    title: 'Aún no hay ventas hoy',
                    subtitle: 'Presiona + para registrar tu primera venta',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _SaleItemTile(item: items[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddSaleSheet(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _finalizeDay(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(saleControllerProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Finalizar día',
      message:
          'Se guardará el resumen de hoy en el historial y se limpiará el registro actual. ¿Continuar?',
      confirmLabel: 'Finalizar',
    );
    if (!confirmed) return;
    await controller.finalizeDay();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Día finalizado y guardado en el historial')),
      );
    }
  }
}

class _DaySummaryCard extends StatelessWidget {
  final List<SaleItem> items;

  const _DaySummaryCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final totalQty = items.fold<int>(0, (s, i) => s + i.quantity);
    final totalProfit = items.fold<double>(0, (s, i) => s + i.totalProfit);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppDateUtils.longLabel(DateTime.now()),
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text('$totalQty productos vendidos',
                        style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Ganancia del día',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  MoneyText(
                    totalProfit,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.success),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaleItemTile extends ConsumerWidget {
  final SaleItem item;

  const _SaleItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          '${item.supplierName} · ${item.customerType.label} · x${item.quantity}',
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            MoneyText(
              item.totalProfit,
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.success),
            ),
            GestureDetector(
              onTap: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Eliminar venta',
                  message: '¿Eliminar esta venta de ${item.productName}?',
                  confirmLabel: 'Eliminar',
                  danger: true,
                );
                if (confirmed) {
                  await ref.read(saleControllerProvider.notifier).removeSale(item.id);
                }
              },
              child: const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('Eliminar',
                    style: TextStyle(fontSize: 12, color: AppColors.danger)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
