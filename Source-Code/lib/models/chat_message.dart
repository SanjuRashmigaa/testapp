class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.requestId,
    required this.offerId,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String requestId;
  final String offerId;
  final String senderId;
  final String senderName;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'offerId': offerId,
        'senderId': senderId,
        'senderName': senderName,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final requestId = (json['requestId'] as String?)?.trim();
    final offerId = (json['offerId'] as String?)?.trim();
    final body = (json['body'] as String?)?.trim();

    if (id == null ||
        id.isEmpty ||
        requestId == null ||
        requestId.isEmpty ||
        offerId == null ||
        offerId.isEmpty ||
        body == null ||
        body.isEmpty) {
      throw const FormatException('Invalid ChatMessage record');
    }

    return ChatMessage(
      id: id,
      requestId: requestId,
      offerId: offerId,
      senderId: (json['senderId'] as String?)?.trim() ?? 'neighbor',
      senderName: (json['senderName'] as String?)?.trim() ?? 'Neighbor',
      body: body,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
