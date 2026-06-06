class AppNotification {
  final int? id;
  final String title;
  final String body;
  final String type;
  final String createdAt;
  final int isRead;
  final String? payload;

  AppNotification({
    this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = 0,
    this.payload,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int?,
      title: json['title'] as String,
      body: json['body'] as String,
      type: json['type'] as String,
      createdAt: json['createdAt'] as String,
      isRead: json['isRead'] as int,
      payload: json['payload'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'createdAt': createdAt,
      'isRead': isRead,
      'payload': payload,
    };
  }

  AppNotification copyWith({
    int? id,
    String? title,
    String? body,
    String? type,
    String? createdAt,
    int? isRead,
    String? payload,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      payload: payload ?? this.payload,
    );
  }
}
