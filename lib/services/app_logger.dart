import 'package:flutter/foundation.dart';

class AppLogger {
  static void log(String message) {
    debugPrint('[NOTIFICATION_LOG] $message');
  }

  static void logMap(String title, Map<String, dynamic> data) {
    debugPrint('[NOTIFICATION_LOG] $title => $data');
  }
}