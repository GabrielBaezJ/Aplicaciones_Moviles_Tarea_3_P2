import 'product_model.dart';

class CartItemModel {
  final String productId;
  final String nombre;
  final double precio;
  final int cantidad;

  const CartItemModel({
    required this.productId,
    required this.nombre,
    required this.precio,
    required this.cantidad,
  });

  double get subtotal => precio * cantidad;

  CartItemModel copyWith({int? cantidad}) => CartItemModel(
    productId: productId,
    nombre: nombre,
    precio: precio,
    cantidad: cantidad ?? this.cantidad,
  );

  factory CartItemModel.fromProduct(ProductModel product, {int cantidad = 1}) =>
      CartItemModel(
        productId: product.id,
        nombre: product.nombre,
        precio: product.precio,
        cantidad: cantidad,
      );

  factory CartItemModel.fromMap(Map<String, dynamic> data) {
    final productId = data['productId'];
    final nombre = data['nombre'];
    final precio = data['precio'];
    final cantidad = data['cantidad'];
    if (productId is! String ||
        productId.isEmpty ||
        nombre is! String ||
        nombre.trim().isEmpty ||
        precio is! num ||
        !precio.isFinite ||
        precio < 0 ||
        cantidad is! int ||
        cantidad < 1) {
      throw const FormatException('Artículo de pedido inválido');
    }

    return CartItemModel(
      productId: productId,
      nombre: nombre,
      precio: precio.toDouble(),
      cantidad: cantidad,
    );
  }

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'nombre': nombre,
    'precio': precio,
    'cantidad': cantidad,
  };
}
