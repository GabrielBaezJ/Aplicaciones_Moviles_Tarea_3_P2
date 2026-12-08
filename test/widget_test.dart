import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pry_cafeteria/models/product_model.dart';
import 'package:pry_cafeteria/views/login_view.dart';
import 'package:pry_cafeteria/widgets/product_card.dart';

void main() {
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
