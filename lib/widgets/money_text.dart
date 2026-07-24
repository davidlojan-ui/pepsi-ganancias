import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/settings_controller.dart';
import '../core/utils/currency_formatter.dart';

/// Muestra un monto formateado con la moneda configurada por el
/// usuario. Se actualiza automáticamente si la moneda cambia.
class MoneyText extends ConsumerWidget {
  final double value;
  final TextStyle? style;

  const MoneyText(this.value, {super.key, this.style});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(settingsControllerProvider).currencySymbol;
    return Text(CurrencyFormatter.format(value, symbol), style: style);
  }
}
