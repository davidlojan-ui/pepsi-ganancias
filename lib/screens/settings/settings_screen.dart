import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/history_controller.dart';
import '../../controllers/products_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/suppliers_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/confirm_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _currencyOptions = <String, String>{
    '\$': 'Dólar / Peso (\$)',
    'S/': 'Sol peruano (S/)',
    'Q': 'Quetzal (Q)',
    'L': 'Lempira (L)',
    'C\$': 'Córdoba (C\$)',
    '₡': 'Colón (₡)',
    '€': 'Euro (€)',
    'Bs': 'Bolívar / Boliviano (Bs)',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final settingsController = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle('Moneda'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: DropdownButtonHideUnderline(
                child: DropdownButtonFormField<String>(
                  value: _currencyOptions.containsKey(settings.currencySymbol)
                      ? settings.currencySymbol
                      : null,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Símbolo de moneda',
                  ),
                  items: _currencyOptions.entries
                      .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) settingsController.setCurrency(v);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Respaldo de información'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file_outlined, color: AppColors.primary),
                  title: const Text('Exportar respaldo'),
                  subtitle: const Text('Guarda o comparte un archivo con toda tu información'),
                  onTap: () async {
                    try {
                      await settingsController.exportBackup();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('No se pudo exportar: $e')),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.download_outlined, color: AppColors.primary),
                  title: const Text('Importar respaldo'),
                  subtitle: const Text('Restaura la información desde un archivo .json'),
                  onTap: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Importar respaldo',
                      message:
                          'Esto reemplazará toda la información actual con la del archivo elegido. ¿Continuar?',
                      confirmLabel: 'Importar',
                    );
                    if (!confirmed) return;
                    try {
                      final ok = await settingsController.importBackup();
                      if (context.mounted) {
                        ref.invalidate(productsControllerProvider);
                        ref.invalidate(suppliersControllerProvider);
                        ref.read(historyControllerProvider.notifier).refresh();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok
                                ? 'Respaldo importado correctamente'
                                : 'Importación cancelada'),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('No se pudo importar: $e')),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle('Zona de riesgo'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: AppColors.danger),
              title: const Text('Eliminar toda la información',
                  style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
              subtitle: const Text('Borra productos, proveedores, ventas e historial'),
              onTap: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Eliminar todo',
                  message:
                      'Esta acción NO se puede deshacer. Se eliminará absolutamente toda la información guardada en el dispositivo. ¿Deseas continuar?',
                  confirmLabel: 'Eliminar todo',
                  danger: true,
                );
                if (!confirmed) return;
                await settingsController.wipeAllData();
                if (context.mounted) {
                  ref.invalidate(productsControllerProvider);
                  ref.invalidate(suppliersControllerProvider);
                  ref.read(historyControllerProvider.notifier).refresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Toda la información fue eliminada')),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Pepsi Ganancias · v1.0.0\nDatos guardados 100% en tu dispositivo',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
      ),
    );
  }
}
