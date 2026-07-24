import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/day_record.dart';
import '../repositories/sale_repository.dart';
import 'core_providers.dart';

class HistoryController extends StateNotifier<List<DayRecord>> {
  final SaleRepository _repository;

  HistoryController(this._repository) : super([]) {
    refresh();
  }

  void refresh() {
    state = _repository.getHistory();
  }
}

final historyControllerProvider =
    StateNotifierProvider<HistoryController, List<DayRecord>>((ref) {
  return HistoryController(ref.watch(saleRepositoryProvider));
});
