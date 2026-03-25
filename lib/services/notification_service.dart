import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../models/notification_data.dart';
import 'app_logger.dart';
import 'installation_service.dart';
import 'local_notifications_service.dart';
import 'notification_settings_service.dart';
import 'token_repository.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.log('Background message received: ${message.messageId}');
  AppLogger.logMap('Background data', message.data);
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final LocalNotificationsService _localNotificationsService =
      LocalNotificationsService();
  final NotificationSettingsService _settingsService =
      NotificationSettingsService();
  final InstallationService _installationService = InstallationService();
  final TokenRepository _tokenRepository = TokenRepository();

  Future<void> init() async {
    await _requestPermissions();

    await _localNotificationsService.init(
      onTap: (payload) {
        AppLogger.logMap('Local notification tapped', payload);
        _handlePayload(payload);
      },
    );

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _saveCurrentToken();
    _listenTokenRefresh();

    _listenForegroundMessages();
    _listenNotificationTapFromBackground();
    await _handleInitialMessage();
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    AppLogger.log('Permission status: ${settings.authorizationStatus}');
  }

  Future<void> _saveCurrentToken() async {
    final token = await _messaging.getToken();
    if (token == null) {
      AppLogger.log('FCM token is null');
      return;
    }

    final installationId = await _installationService.getInstallationId();
    await _tokenRepository.saveToken(
      installationId: installationId,
      token: token,
    );

    AppLogger.log('FCM token saved: $token');
  }

  void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      final installationId = await _installationService.getInstallationId();
      await _tokenRepository.saveToken(
        installationId: installationId,
        token: newToken,
      );
      AppLogger.log('FCM token refreshed and saved: $newToken');
    });
  }

  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      AppLogger.log('Foreground message received: ${message.messageId}');
      AppLogger.logMap('Foreground data', message.data);

      final enabled = await _settingsService.isEnabled();
      if (!enabled) {
        AppLogger.log('Notifications disabled locally. Skip showing.');
        return;
      }

      final title =
          message.notification?.title ?? message.data['title']?.toString() ?? 'No title';
      final body =
          message.notification?.body ?? message.data['body']?.toString() ?? 'No body';

      final payload = <String, dynamic>{
        ...message.data,
        'title': title,
        'body': body,
      };

      await _localNotificationsService.show(
        id: Random().nextInt(100000),
        title: title,
        body: body,
        payload: payload,
      );
    });
  }

  void _listenNotificationTapFromBackground() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      AppLogger.log('Notification opened from background: ${message.messageId}');
      AppLogger.logMap('OpenedApp data', message.data);

      final payload = <String, dynamic>{
        ...message.data,
        'title': message.notification?.title ?? message.data['title'],
        'body': message.notification?.body ?? message.data['body'],
      };

      _handlePayload(payload);
    });
  }

  Future<void> _handleInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage == null) return;

    AppLogger.log('App opened from terminated via notification');
    AppLogger.logMap('InitialMessage data', initialMessage.data);

    final payload = <String, dynamic>{
      ...initialMessage.data,
      'title': initialMessage.notification?.title ?? initialMessage.data['title'],
      'body': initialMessage.notification?.body ?? initialMessage.data['body'],
    };

    _handlePayload(payload);
  }

  void _handlePayload(Map<String, dynamic> payload) {
    final data = NotificationData.fromMap(payload);
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    // Deep link по itemId имеет приоритет
    if (data.itemId != null && data.itemId!.isNotEmpty) {
      navigator.pushNamed('/item', arguments: data.itemId);
      return;
    }

    navigator.pushNamed('/notification-details', arguments: data);
  }

  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    AppLogger.log('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    AppLogger.log('Unsubscribed from topic: $topic');
  }
}