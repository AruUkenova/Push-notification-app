import 'package:flutter/material.dart';

import '../services/notification_settings_service.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final NotificationSettingsService _settingsService =
      NotificationSettingsService();

  bool _enabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final enabled = await _settingsService.isEnabled();
    setState(() {
      _enabled = enabled;
      _loading = false;
    });
  }

  Future<void> _toggle(bool value) async {
    await _settingsService.setEnabled(value);
    setState(() {
      _enabled = value;
    });

    if (value) {
      await NotificationService.instance.subscribeToTopic('general');
    } else {
      await NotificationService.instance.unsubscribeFromTopic('general');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки уведомлений')),
      body: SwitchListTile(
        title: const Text('Включить уведомления'),
        subtitle: const Text('Флаг хранится локально в SharedPreferences'),
        value: _enabled,
        onChanged: _toggle,
      ),
    );
  }
}