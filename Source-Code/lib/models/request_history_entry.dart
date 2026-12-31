import 'help_request.dart';

class RequestHistoryEntry {
  const RequestHistoryEntry({
    required this.id,
    required this.requestId,
    required this.status,
    required this.note,
    required this.actorName,
    required this.timestamp,
  });

  final String id;
  final String requestId;
  final RequestStatus status;
  final String note;
  final String actorName;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'status': status.name,
        'note': note,
        'actorName': actorName,
        'timestamp': timestamp.toIso8601String(),
      };

  factory RequestHistoryEntry.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final requestId = (json['requestId'] as String?)?.trim();
    if (id == null || id.isEmpty || requestId == null || requestId.isEmpty) {
      throw const FormatException('Invalid RequestHistoryEntry record');
    }

    return RequestHistoryEntry(
      id: id,
      requestId: requestId,
      status: RequestStatus.fromName(json['status'] as String?),
      note: (json['note'] as String?)?.trim() ?? 'Status updated',
      actorName: (json['actorName'] as String?)?.trim() ?? 'Community Member',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
