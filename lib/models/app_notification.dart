class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        message: message,
        time: time,
        isRead: isRead ?? this.isRead,
      );
}
