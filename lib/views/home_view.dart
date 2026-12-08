import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/product_viewmodel.dart';
import '../widgets/app_menu.dart';
import '../widgets/product_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cafetería'), actions: const [AppMenu()]),
    body: StreamBuilder(
      stream: context.read<ProductViewModel>().productos,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Center(child: Text('No se pudo cargar el catálogo.'));
        final products = snapshot.data;
        if (products == null)
          return const Center(child: CircularProgressIndicator());
        if (products.isEmpty)
          return const Center(child: Text('Aún no hay productos.'));
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (_, i) => ProductCard(products[i]),
        );
      },
    ),
  );
}
