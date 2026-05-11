class AppNotification {
  final int    id;
  final String type;
  final String title;
  final String body;
  final bool   isRead;
  final String createdAt;
  final Map<String, dynamic>? meta;

  AppNotification({
    required this.id, required this.type,
    required this.title, required this.body,
    required this.isRead, required this.createdAt,
    this.meta,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id:        j['id'],
    type:      j['type'] ?? '',
    title:     j['title'] ?? '',
    body:      j['body'] ?? '',
    isRead:    j['isRead'] ?? false,
    createdAt: j['createdAt'] ?? '',
    meta:      j['meta'],
  );
}
