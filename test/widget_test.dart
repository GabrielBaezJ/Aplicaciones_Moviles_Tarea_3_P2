import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pry_cafeteria/models/cart_item_model.dart';
import 'package:pry_cafeteria/models/product_model.dart';
import 'package:pry_cafeteria/viewmodels/cart_viewmodel.dart';
import 'package:pry_cafeteria/views/login_view.dart';
import 'package:pry_cafeteria/widgets/product_card.dart';

void main() {
  test('El carrito suma unidades y actualiza subtotal y total', () {
    final cart = CartViewModel();
    final product = ProductModel('cafe-1', 'Café', 2.5);

    cart.add(product);
    cart.add(product);

    expect(cart.itemCount, 2);
    expect(cart.items.single.subtotal, 5);
    expect(cart.total, 5);

    cart.decrement(product.id);
    expect(cart.itemCount, 1);
    expect(cart.total, 2.5);

    cart.clear();
    expect(cart.items, isEmpty);
    expect(cart.total, 0);
  });

  test('El artículo de carrito conserva los datos del producto', () {
    final item = CartItemModel.fromProduct(ProductModel('te-1', 'Té', 1.75));

    expect(item.toMap(), {
      'productId': 'te-1',
      'nombre': 'Té',
      'precio': 1.75,
      'cantidad': 1,
    });
  });

  testWidgets('Permite alternar entre inicio de sesión y registro', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginView()));
    expect(find.text('Entrar'), findsOneWidget);
    await tester.tap(find.text('Crear cuenta'));
    await tester.pump();
    expect(find.text('Registrarme'), findsOneWidget);
  });
  testWidgets('Muestra nombre y precio del documento', (tester) async {
    final product = ProductModel.fromMap('1', {'nombre': 'Café', 'precio': 2});
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ProductCard(product))),
    );
    expect(find.text('Café'), findsOneWidget);
    expect(find.text(r'$2.00'), findsOneWidget);
  });
}
