import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../services/notification_services.dart';
import '../services/order_service.dart';

class OrderSubmission {
  final OrderModel order;
  final Object? notificationError;

  const OrderSubmission({required this.order, this.notificationError});
}

class OrderViewModel {
  final OrderService service;
  final NotificationService notifications;

  OrderViewModel(this.service, this.notifications);

  Stream<List<OrderModel>> watchOrders(String userId) =>
      service.watchOrders(userId);

  Future<OrderSubmission> submit({
    required String userId,
    required List<CartItemModel> items,
  }) async {
    final order = await service.createOrder(userId: userId, items: items);
    try {
      await notifications.sendOrderConfirmation(order);
      return OrderSubmission(order: order);
    } on Exception catch (error) {
      return OrderSubmission(order: order, notificationError: error);
    }
  }
}
