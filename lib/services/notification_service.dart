import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Inicializar notificaciones
  static Future<void> initialize() async {
    // Solicitar permisos
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      //crear variable de shared_preferences
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String? localStorageToken;

      print('✅ Permisos de notificaciones concedidos');

      // Obtener token FCM
      String? token = await _firebaseMessaging.getToken();
      print('📱 FCM Token: $token');
      // Guarda este token en tu backend para enviar notificaciones

      //guardar token en mi local_storage para luego enviarlo al backend
      if (token != null) {
        await prefs.setString('fcm_token', token);
      }

      // Configurar notificaciones locales
      await _initializeLocalNotifications();

      // Listeners de notificaciones
      _setupFirebaseListeners();
    }
  }

  // Configurar notificaciones locales
  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Manejar cuando el usuario toca la notificación
        print('Notificación tocada: ${response.payload}');
      },
    );

    // Crear canal de notificaciones Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Canal para notificaciones importantes',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // Configurar listeners de Firebase
  static void _setupFirebaseListeners() {
    // Cuando la app está en primer plano
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📬 Mensaje recibido en primer plano');
      _showLocalNotification(message);
    });

    // Cuando la app está en segundo plano y se abre con la notificación
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📬 App abierta desde notificación');
      _handleNotificationClick(message);
    });
  }

  // Mostrar notificación local cuando la app está en primer plano
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'Canal para notificaciones importantes',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Nueva notificación',
      message.notification?.body ?? '',
      notificationDetails,
      payload: message.data.toString(),
    );
  }

  // Manejar click en notificación
  static void _handleNotificationClick(RemoteMessage message) {
    // Navegar a una pantalla específica según los datos
    print('Datos de la notificación: ${message.data}');
    // Ejemplo: Navigator.pushNamed(context, '/pedidos');
  }

  // Obtener token FCM
  static Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  // Suscribirse a un topic
  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('✅ Suscrito al topic: $topic');
  }

  // Desuscribirse de un topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('❌ Desuscrito del topic: $topic');
  }
}

// Handler para notificaciones en background
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📬 Mensaje recibido en segundo plano: ${message.messageId}');
}
