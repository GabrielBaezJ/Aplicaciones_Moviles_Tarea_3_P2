class ProductModel {
  final String id;
  final String nombre;
  final double precio;
  const ProductModel(this.id, this.nombre, this.precio);

  factory ProductModel.fromMap(String id, Map<String, dynamic> data) {
    final nombre = data['nombre'];
    final precio = data['precio'];
    if (nombre is! String ||
        nombre.trim().isEmpty ||
        precio is! num ||
        !precio.isFinite ||
        precio < 0) {
      throw const FormatException('Producto con nombre o precio inválido');
    }
    return ProductModel(id, nombre, precio.toDouble());
  }
}
