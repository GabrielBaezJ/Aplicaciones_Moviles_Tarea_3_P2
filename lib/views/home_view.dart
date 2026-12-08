import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/product_viewmodel.dart';
import '../widgets/app_menu.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';

class HomeView extends StatelessWidget {
  final UserModel user;

  const HomeView({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.local_cafe_rounded, color: colors.primary),
            const SizedBox(width: 8),
            const Text('Cafetería'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Carrito',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
            icon: Consumer<CartViewModel>(
              builder: (context, cart, child) => Badge(
                isLabelVisible: cart.itemCount > 0,
                label: Text('${cart.itemCount}'),
                child: child,
              ),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const AppMenu(),
        ],
      ),
      body: StreamBuilder(
        stream: context.read<ProductViewModel>().productos,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'No se pudo cargar el catálogo.',
            );
          }
          final products = snapshot.data;
          if (products == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'Aún no hay productos.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: products.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${user.email.split('@').first}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '¿Qué se te antoja hoy?',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                );
              }
              final product = products[index - 1];
              return ProductCard(
                product,
                onAdd: () {
                  context.read<CartViewModel>().add(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.nombre} agregado al carrito.'),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
