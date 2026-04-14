import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/inventory_page.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('BACKGROUND handler fired');
  debugPrint('Background message id: ${message.messageId}');
  debugPrint('Background data: ${message.data}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String permissionStatus = 'Checking...';
  String fcmToken = 'No token yet';
  String lastHandler = 'None yet';
  String lastTitle = 'No message yet';
  String lastBody = 'Waiting for notification...';
  String lastData = '{}';

  @override
  void initState() {
    super.initState();
    setupFCM();
  }

  Future<void> setupFCM() async {
    final messaging = FirebaseMessaging.instance;

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await messaging.getToken();

    debugPrint('Permission status: ${settings.authorizationStatus}');
    debugPrint('FCM Token: $token');

    if (!mounted) return;

    setState(() {
      permissionStatus = settings.authorizationStatus.toString();
      fcmToken = token ?? 'Token was null';
    });

    await _checkInitialMessage();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FOREGROUND handler fired');
      _applyMessage('onMessage', message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('BACKGROUND TAP handler fired');
      _applyMessage('onMessageOpenedApp', message);
    });
  }

  Future<void> _checkInitialMessage() async {
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('TERMINATED handler fired');
      _applyMessage('getInitialMessage', initialMessage);
    }
  }

  void _applyMessage(String handlerName, RemoteMessage message) {
    if (!mounted) return;

    setState(() {
      lastHandler = handlerName;
      lastTitle = message.notification?.title ?? 'No title';
      lastBody = message.notification?.body ?? 'No body';
      lastData = message.data.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.blueGrey.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Permission: $permissionStatus'),
                  const SizedBox(height: 8),
                  Text('FCM Token: $fcmToken'),
                  const SizedBox(height: 12),
                  Text('Last handler: $lastHandler'),
                  const SizedBox(height: 8),
                  Text('Last title: $lastTitle'),
                  const SizedBox(height: 8),
                  Text('Last body: $lastBody'),
                  const SizedBox(height: 8),
                  Text('Last data: $lastData'),
                ],
              ),
            ),
            const Expanded(child: InventoryPage()),
          ],
        ),
      ),
    );
  }
}