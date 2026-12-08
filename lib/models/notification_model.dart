class NotificationModel {
  final String id;
  final String titulo;
  final String cuerpo;
  final String tipo;
  final String? pedidoId;
  final DateTime fecha;

  const NotificationModel({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.tipo,
    required this.fecha,
    this.pedidoId,
  });

  bool get esCompra => tipo == 'compra';

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final titulo = json['titulo'];
    final cuerpo = json['cuerpo'];
    final fecha = DateTime.tryParse('${json['fecha']}');
    if (id is! String || titulo is! String || cuerpo is! String) {
      throw const FormatException('Notificación con datos inválidos');
    }
    if (fecha == null) {
      throw const FormatException('Notificación con fecha inválida');
    }

    return NotificationModel(
      id: id,
      titulo: titulo,
      cuerpo: cuerpo,
      tipo: json['tipo'] is String ? json['tipo'] as String : 'estado',
      pedidoId: json['pedidoId'] is String ? json['pedidoId'] as String : null,
      fecha: fecha.toLocal(),
    );
  }
}
