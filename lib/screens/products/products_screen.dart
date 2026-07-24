import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/products_controller.dart';
import '../../models/product.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money_text.dart';
import 'product_detail_screen.dart';
import 'product_form_dialog.dart';
import 'suppliers_tab.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Productos'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Catálogo'),
              Tab(text: 'Proveedores'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CatalogTab(),
            SuppliersTab(),
          ],
        ),
      ),
    );
  }
}

class _CatalogTab extends ConsumerStatefulWidget {
  const _CatalogTab();

  @override
  ConsumerState<_CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends ConsumerState<_CatalogTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(productsControllerProvider.notifier);
    ref.watch(productsControllerProvider); // reconstruye al cambiar datos
    final products = controller.search(_query);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar producto...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Sin productos',
                    subtitle: 'Agrega tu primer producto con el botón +',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) => _ProductTile(product: products[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showProductFormDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;

  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              const Text('Cliente: ', style: TextStyle(fontSize: 13)),
              MoneyText(product.clientPrice, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 14),
              const Text('Mayorista: ', style: TextStyle(fontSize: 13)),
              MoneyText(product.wholesalePrice, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
            ),
          );
        },
      ),
    );
  }
}
