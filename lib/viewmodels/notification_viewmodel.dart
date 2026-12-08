import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../services/notification_services.dart';

class NotificationViewModel extends ChangeNotifier {
  final PushNotificationService service;
  late final StreamSubscription<UserModel?> _sessionSubscription;
  late final StreamSubscription<void> _notificationSubscription;

  List<NotificationModel> _notifications = const [];
  String? _userId;
  bool _loading = false;
  String? _error;

  NotificationViewModel(this.service, Stream<UserModel?> session) {
    _sessionSubscription = session.listen(_onSessionChanged);
    _notificationSubscription = service.onNotification.listen((_) => load());
  }

  List<NotificationModel> get notifications => _notifications;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;

    _loading = true;
    notifyListeners();
    try {
      final notifications = await service.fetchNotifications();
      if (_userId != userId) return;
      _notifications = List.unmodifiable(notifications);
      _error = null;
    } on Exception catch (error) {
      if (_userId != userId) return;
      debugPrint('No se pudieron cargar las notificaciones: $error');
      _error = 'No se pudieron cargar las notificaciones.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _onSessionChanged(UserModel? user) async {
    _userId = user?.uid;
    _notifications = const [];
    _error = null;
    notifyListeners();
    if (user == null) return;

    try {
      await service.registerDevice();
    } on Exception catch (error) {
      debugPrint('No se pudo registrar el token FCM: $error');
    }
    await load();
  }

  @override
  void dispose() {
    _sessionSubscription.cancel();
    _notificationSubscription.cancel();
    super.dispose();
  }
}
