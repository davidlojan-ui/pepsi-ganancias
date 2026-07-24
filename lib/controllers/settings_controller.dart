import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/hive_database.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';
import '../services/backup_service.dart';
import 'core_providers.dart';

class SettingsController extends StateNotifier<AppSettings> {
  final SettingsRepository _repository;
  final BackupService _backupService;

  SettingsController(this._repository, this._backupService)
      : super(AppSettings.initial()) {
    state = _repository.get();
  }

  Future<void> setCurrency(String symbol) async {
    state.currencySymbol = symbol;
    await _repository.save(state);
    state = _repository.get();
  }

  Future<String> exportBackup() => _backupService.exportBackup();

  Future<bool> importBackup() async {
    final success = await _backupService.importBackup();
    if (success) {
      state = _repository.get();
    }
    return success;
  }

  Future<void> wipeAllData() async {
    await HiveDatabase.wipeAll();
    state = _repository.get();
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
  return SettingsController(
    ref.watch(settingsRepositoryProvider),
    ref.watch(backupServiceProvider),
  );
});
