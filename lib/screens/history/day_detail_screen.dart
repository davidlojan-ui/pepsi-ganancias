import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_date_utils.dart';
import '../../models/day_record.dart';
import '../../models/sale_item.dart';
import '../../widgets/money_text.dart';

class DayDetailScreen extends StatelessWidget {
  final DayRecord day;

  const DayDetailScreen({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final items = [...day.items]..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Scaffold(
      appBar: AppBar(title: Text(AppDateUtils.longLabel(day.date))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Productos vendidos',
                              style: TextStyle(
                                  fontSize: 13, color: AppColors.textSecondary)),
                          Text('${day.totalProducts}',
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Ganancia total',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                        MoneyText(
                          day.totalProfit,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => _DaySaleItemTile(item: items[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySaleItemTile extends StatelessWidget {
  final SaleItem item;

  const _DaySaleItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(item.productName,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
                Text(AppDateUtils.timeLabel(item.timestamp),
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.supplierName} · ${item.customerType.label} · x${item.quantity}',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MiniStat(label: 'Compra', value: item.purchasePrice),
                _MiniStat(label: 'Venta', value: item.salePrice),
                _MiniStat(label: 'Ganancia u.', value: item.unitProfit),
                _MiniStat(
                  label: 'Total',
                  value: item.totalProfit,
                  highlight: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final double value;
  final bool highlight;

  const _MiniStat({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        MoneyText(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: highlight ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
