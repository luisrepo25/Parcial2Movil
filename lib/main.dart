import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:provider/provider.dart';
import 'package:smartsales_app/api/stripeConfig.dart';
import 'package:smartsales_app/firebase_options.dart';
import 'package:smartsales_app/provider/carritoProvider.dart';
import 'package:smartsales_app/provider/notificacionProvider.dart';
import 'package:smartsales_app/screen/client/homeScreen.dart';
import 'package:smartsales_app/services/notification_service.dart';
import 'provider/authProvider.dart';
import 'provider/catalogoProvider.dart';
import 'screen/auth/loginScreen.dart';

// Handler para notificaciones en background
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('📬 Mensaje en background: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Configurar handler de background
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Inicializar servicio de notificaciones
  await NotificationService.initialize();

  // Inicializar Stripe
  // IMPORTANTE: Configura tus claves en lib/api/stripeConfig.dart
  Stripe.publishableKey = StripeConfig.publishableKey;
  Stripe.merchantIdentifier = StripeConfig.merchantIdentifier;
  Stripe.urlScheme = StripeConfig.urlScheme;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CatalogoProvider()),
        ChangeNotifierProvider(create: (_) => NotificacionProvider()),
        ChangeNotifierProvider(create: (_) => CarritoProvider()),
      ],
      child: MaterialApp(
        title: 'SmartSales App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          // Puedes personalizar más el tema aquí
          appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        ),
        home: const LoginScreen(),
        // Aquí puedes definir tus rutas
        routes: {
          //   '/login': (context) => const LoginScreen(),
          '/home-cliente': (context) => HomeClientScreen(),
          //   '/admin': (context) => const AdminScreen(),
        },
      ),
    );
  }
}
