import 'package:flutter/material.dart';

import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onAdd;

  const ProductCard(this.product, {this.onAdd, super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(product.nombre),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('\$${product.precio.toStringAsFixed(2)}'),
          if (onAdd != null)
            IconButton(
              tooltip: 'Agregar al carrito',
              onPressed: onAdd,
              icon: const Icon(Icons.add_shopping_cart),
            ),
        ],
      ),
    ),
  );
}
