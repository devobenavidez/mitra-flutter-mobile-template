import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Handler de mensajes en background (debe ser top-level y anotado).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Procesar la notificación en background (logging, badge, etc.).
  debugPrint('[push:bg] ${message.messageId}');
}

/// Cablea Firebase Cloud Messaging: permisos, token y handlers foreground/background.
/// El token se envía al backend tras el login (seam: llamar a registerToken).
class PushService {
  PushService() : _messaging = FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  Future<void> init() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _messaging.requestPermission();

    FirebaseMessaging.onMessage.listen((message) {
      // Mostrar notificación local / actualizar estado en foreground.
      debugPrint('[push:fg] ${message.notification?.title}');
    });
  }

  /// Token del dispositivo, para registrarlo en el backend asociado al usuario.
  Future<String?> deviceToken() => _messaging.getToken();
}
