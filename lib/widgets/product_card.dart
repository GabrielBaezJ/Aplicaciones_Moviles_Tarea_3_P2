import 'package:flutter/material.dart';

import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onAdd;

  const ProductCard(this.product, {this.onAdd, super.key});

  IconData get _icon {
    final nombre = product.nombre.toLowerCase();
    if (nombre.contains('jugo') || nombre.contains('batido')) {
      return Icons.local_drink_outlined;
    }
    if (nombre.contains('té') || nombre.contains('chocolate')) {
      return Icons.emoji_food_beverage_outlined;
    }
    if (nombre.contains('caf') || nombre.contains('capuchino')) {
      return Icons.coffee_outlined;
    }
    return Icons.bakery_dining_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_icon, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nombre,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '\$${product.precio.toStringAsFixed(2)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (onAdd != null)
              IconButton.filled(
                tooltip: 'Agregar al carrito',
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
