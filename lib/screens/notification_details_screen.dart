import 'package:flutter/material.dart';

import '../models/notification_data.dart';

class NotificationDetailsScreen extends StatelessWidget {
  const NotificationDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data =
        ModalRoute.of(context)!.settings.arguments as NotificationData?;

    return Scaffold(
      appBar: AppBar(title: const Text('Notification Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: data == null
            ? const Text('Нет данных уведомления')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Title: ${data.title ?? "-"}'),
                  const SizedBox(height: 8),
                  Text('Body: ${data.body ?? "-"}'),
                  const SizedBox(height: 8),
                  Text('Route: ${data.route ?? "-"}'),
                  const SizedBox(height: 8),
                  Text('Item ID: ${data.itemId ?? "-"}'),
                  const SizedBox(height: 16),
                  const Text('RAW payload:'),
                  const SizedBox(height: 8),
                  Text(data.raw.toString()),
                ],
              ),
      ),
    );
  }
}