import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Push Notifications HW'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Главный экран\n\n'
              'Проверьте Firebase Console и отправьте тестовое уведомление.\n'
              'Если в payload есть itemId — откроется экран Item.\n'
              'Иначе откроется Notification Details.',
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/settings'),
              child: const Text('Открыть настройки уведомлений'),
            ),
          ],
        ),
      ),
    );
  }
}