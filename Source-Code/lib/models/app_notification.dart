enum NotificationType {
  newMessage('New Message'),
  offerAccepted('Offer Accepted');

  const NotificationType(this.label);

  final String label;

  static NotificationType fromName(String? raw) {
    return NotificationType.values.firstWhere(
      (t) => t.name == raw,
      orElse: () => NotificationType.newMessage,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.requestId,
    required this.offerId,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String requestId;
  final String offerId;
  final DateTime createdAt;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      requestId: requestId,
      offerId: offerId,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'body': body,
        'requestId': requestId,
        'offerId': offerId,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final title = (json['title'] as String?)?.trim();
    if (id == null || id.isEmpty || title == null || title.isEmpty) {
      throw const FormatException('Invalid AppNotification record');
    }

    return AppNotification(
      id: id,
      type: NotificationType.fromName(json['type'] as String?),
      title: title,
      body: (json['body'] as String?)?.trim() ?? '',
      requestId: (json['requestId'] as String?)?.trim() ?? '',
      offerId: (json['offerId'] as String?)?.trim() ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
