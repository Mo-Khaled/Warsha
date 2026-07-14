import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

/// Must be a top-level function — FCM requires this exact signature for
/// background/terminated message handling.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase auto-initializes itself in the background isolate from the
  // app's own google-services.json. Nothing else to do here yet since the
  // backend doesn't send actionable data payloads to act on while
  // backgrounded — the OS shows the notification payload on its own.
}

/// Client-side FCM wiring: requests notification permission, retrieves the
/// device token, and shows/dispatches incoming pushes while the app is
/// foregrounded, backgrounded, or freshly launched from a tapped push.
///
/// Registering the token with the backend and actually triggering sends are
/// a Railway backend follow-up (see [registerToken]) — this service is
/// ready for it, but no pushes will be delivered until that exists.
class PushNotificationService {
  PushNotificationService._();
  static final instance = PushNotificationService._();

  static const _channelId = 'warsha_default_channel';
  static const _channel = AndroidNotificationChannel(
    _channelId,
    'Warsha Notifications',
    description: 'Booking updates and workshop alerts',
    importance: Importance.high,
  );

  final _localNotifications = FlutterLocalNotificationsPlugin();
  GoRouter? _router;
  bool _initialized = false;

  /// Initializes Firebase itself. Safe to call even before a Firebase
  /// project/config file exists — fails open so the rest of the app keeps
  /// working while Firebase setup is pending.
  Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('Firebase not configured yet — push notifications disabled: $e');
    }
  }

  /// Requests permission and wires up foreground/tap handlers so
  /// notification taps can deep-link into the app via [router]. No-op if
  /// [initializeFirebase] never managed to initialize Firebase.
  Future<void> initialize(GoRouter router) async {
    if (_initialized || Firebase.apps.isEmpty) return;
    _initialized = true;
    _router = router;

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    await _initLocalNotifications();

    final token = await messaging.getToken();
    if (token != null) await registerToken(token);
    messaging.onTokenRefresh.listen(registerToken);

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) _handleNotificationTap(initialMessage);
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.isNotEmpty) _router?.push(route);
      },
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  // FCM shows a system-tray notification automatically in the
  // background/terminated states, but not while the app is foregrounded on
  // Android — that case is shown manually via flutter_local_notifications.
  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: message.data['route'] as String?,
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    final route = message.data['route'];
    if (route is String && route.isNotEmpty) _router?.push(route);
  }

  /// TODO(backend): send [token] to the Railway backend once a device-token
  /// endpoint exists there, so it can call FCM's send API to actually
  /// deliver pushes. Not wired up yet — logged for now so the token is
  /// visible during development.
  Future<void> registerToken(String token) async {
    debugPrint('FCM token ready for backend registration: $token');
  }
}
