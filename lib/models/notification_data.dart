class NotificationData {
  final String? title;
  final String? body;
  final String? itemId;
  final String? route;
  final Map<String, dynamic> raw;

  NotificationData({
    required this.title,
    required this.body,
    required this.itemId,
    required this.route,
    required this.raw,
  });

  factory NotificationData.fromMap(Map<String, dynamic> map) {
    return NotificationData(
      title: map['title']?.toString(),
      body: map['body']?.toString(),
      itemId: map['itemId']?.toString(),
      route: map['route']?.toString(),
      raw: Map<String, dynamic>.from(map),
    );
  }
}