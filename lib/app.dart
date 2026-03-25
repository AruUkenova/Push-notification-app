import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/item_screen.dart';
import 'screens/notification_details_screen.dart';
import 'screens/settings_screen.dart';
import 'services/notification_service.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Push Notifications HW',
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/notification-details': (_) => const NotificationDetailsScreen(),
        '/item': (_) => const ItemScreen(),
      },
    );
  }
}