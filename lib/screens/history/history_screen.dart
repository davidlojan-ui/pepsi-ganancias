import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/history_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_date_utils.dart';
import '../../models/day_record.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money_text.dart';
import 'day_detail_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      body: days.isEmpty
          ? const EmptyState(
              icon: Icons.calendar_month_outlined,
              title: 'Sin historial todavía',
              subtitle: 'Cuando finalices un día, aparecerá aquí',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: days.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => _DayTile(day: days[i]),
            ),
    );
  }
}

class _DayTile extends StatelessWidget {
  final DayRecord day;

  const _DayTile({required this.day});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          AppDateUtils.longLabel(day.date),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${day.totalProducts} productos vendidos',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        trailing: MoneyText(
          day.totalProfit,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.success),
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DayDetailScreen(day: day)),
          );
        },
      ),
    );
  }
}
