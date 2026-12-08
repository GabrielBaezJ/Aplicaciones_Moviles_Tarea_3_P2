import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import '../models/notification_model.dart';
import '../models/order_model.dart';

// Emulador Android: 10.0.2.2 apunta al localhost de la PC.
// Dispositivo físico: flutter run --dart-define=API_URL=http://<IP-de-la-PC>:3000
const apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:3000',
);

// Se ejecuta en segundo plano y con la app cerrada. El sistema muestra la
// notificación por sí solo porque el mensaje incluye el bloque "notification".
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Notificación en segundo plano: ${message.messageId}');
}

abstract interface class NotificationService {
  Future<void> sendOrderConfirmation(OrderModel order);
}

class NotificationApiException implements Exception {
  final String message;

  const NotificationApiException(this.message);

  @override
  String toString() => message;
}

class PushNotificationService implements NotificationService {
  static const _channel = AndroidNotificationChannel(
    'pedidos',
    'Pedidos',
    description: 'Confirmaciones de compra y cambios de estado del pedido',
    importance: Importance.max,
  );
  static const _timeout = Duration(seconds: 10);

  final FirebaseMessaging _messaging;
  final FirebaseAuth _auth;
  final http.Client _client;
  final _local = FlutterLocalNotificationsPlugin();
  final _received = StreamController<void>.broadcast();

  PushNotificationService({
    FirebaseMessaging? messaging,
    FirebaseAuth? auth,
    http.Client? client,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _client = client ?? http.Client();

  Stream<void> get onNotification => _received.stream;

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    FirebaseMessaging.onMessage.listen(_showInForeground);
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _received.add(null));
    _messaging.onTokenRefresh.listen(_saveToken);

    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      debugPrint('App abierta desde la notificación ${initial.messageId}');
    }
  }

  Future<void> registerDevice() async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    final token = await _messaging.getToken();
    if (token != null) await _saveToken(token);
  }

  @override
  Future<void> sendOrderConfirmation(OrderModel order) =>
      _post('/notificaciones/compra', {'pedidoId': order.id});

  Future<List<NotificationModel>> fetchNotifications() async {
    final response = await _client
        .get(_uri('/notificaciones'), headers: await _headers())
        .timeout(_timeout);
    _ensureSuccess(response);

    final data = json.decode(response.body) as List<dynamic>;
    return data
        .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // En primer plano Android no muestra el push, así que se usa una local.
  Future<void> _showInForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      await _local.show(
        message.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
    }
    _received.add(null);
  }

  Future<void> _saveToken(String token) async {
    if (_auth.currentUser == null) return;
    await _post('/tokens', {'token': token});
  }

  Future<void> _post(String path, Map<String, dynamic> body) async {
    final response = await _client
        .post(_uri(path), headers: await _headers(), body: json.encode(body))
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  Uri _uri(String path) => Uri.parse('$apiBaseUrl$path');

  Future<Map<String, String>> _headers() async {
    final idToken = await _auth.currentUser?.getIdToken();
    if (idToken == null) {
      throw const NotificationApiException('No hay una sesión activa.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $idToken',
    };
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NotificationApiException(
        'La API respondió con el código ${response.statusCode}.',
      );
    }
  }
}
