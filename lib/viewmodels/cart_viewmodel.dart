import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartViewModel extends ChangeNotifier {
  final Map<String, CartItemModel> _items = {};

  List<CartItemModel> get items => List.unmodifiable(_items.values);
  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.cantidad);
  double get total => _items.values.fold(0, (sum, item) => sum + item.subtotal);

  void add(ProductModel product) {
    final current = _items[product.id];
    _items[product.id] = current == null
        ? CartItemModel.fromProduct(product)
        : current.copyWith(cantidad: current.cantidad + 1);
    notifyListeners();
  }

  void remove(String productId) {
    if (_items.remove(productId) != null) notifyListeners();
  }

  void increment(String productId) {
    final current = _items[productId];
    if (current == null) return;
    _items[productId] = current.copyWith(cantidad: current.cantidad + 1);
    notifyListeners();
  }

  void decrement(String productId) {
    final current = _items[productId];
    if (current == null) return;
    if (current.cantidad == 1) {
      _items.remove(productId);
    } else {
      _items[productId] = current.copyWith(cantidad: current.cantidad - 1);
    }
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
