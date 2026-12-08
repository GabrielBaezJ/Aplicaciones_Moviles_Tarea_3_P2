import 'package:flutter/material.dart';

import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  const ProductCard(this.product, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(product.nombre),
      trailing: Text('\$${product.precio.toStringAsFixed(2)}'),
    ),
  );
}
