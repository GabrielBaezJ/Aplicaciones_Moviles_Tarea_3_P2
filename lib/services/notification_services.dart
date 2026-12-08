import '../models/order_model.dart';

abstract interface class NotificationService {
  Future<void> sendOrderConfirmation(OrderModel order);
}

class NotificationServiceUnavailableException implements Exception {
  const NotificationServiceUnavailableException();

  @override
  String toString() => 'El servicio de notificaciones aún no está configurado.';
}

class NotificationServiceUnavailable implements NotificationService {
  @override
  Future<void> sendOrderConfirmation(OrderModel order) async {
    throw const NotificationServiceUnavailableException();
  }
}
