import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'login.dart';

// 1. Background worker (Catches notifications when the app is closed)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase securely for Web or Mobile
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: "AIzaSyDtesGEMaXiDGp6rsrAixV5Ko2vjm5GZTI",
        authDomain: "smarttabungproject.firebaseapp.com",
        databaseURL: "https://smarttabungproject-default-rtdb.asia-southeast1.firebasedatabase.app/",
        projectId: "smarttabungproject",
        storageBucket: "smarttabungproject.firebasestorage.app",
        messagingSenderId: "979997914652",
        appId: "1:979997914652:web:d719cd4270f665b64b11d9",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  // Register the background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
    setupPushNotifications();
  }

  // 3. Setup Permissions & Foreground Listener
  void setupPushNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request notification permissions from the user
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    // 4. Foreground Listener: Shows the green pop-up if the app is OPEN
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: Color(0xFF0D4D3D),
              title: Text(message.notification!.title ?? "Alert", style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold)),
              content: Text(message.notification!.body ?? "New Message", style: TextStyle(color: Colors.white)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('OK', style: TextStyle(color: Color(0xFFF4D03F)))
                )
              ],
            )
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Tabung',
      theme: ThemeData(
        primaryColor: Color(0xFF0D4D3D),
      ),
      home: LoginPage(), // Opens the login screen first
    );
  }
}