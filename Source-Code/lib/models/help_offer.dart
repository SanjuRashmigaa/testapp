enum OfferStatus {
  offered('Offered'),
  accepted('Accepted'),
  declined('Declined'),
  completed('Completed'),
  withdrawn('Withdrawn');

  const OfferStatus(this.label);

  final String label;

  static OfferStatus fromName(String? raw) {
    return OfferStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => OfferStatus.offered,
    );
  }
}

class HelpOffer {
  const HelpOffer({
    required this.id,
    required this.requestId,
    required this.helperId,
    required this.helperName,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String requestId;
  final String helperId;
  final String helperName;
  final String message;
  final OfferStatus status;
  final DateTime createdAt;

  HelpOffer copyWith({
    OfferStatus? status,
    String? message,
  }) {
    return HelpOffer(
      id: id,
      requestId: requestId,
      helperId: helperId,
      helperName: helperName,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'helperId': helperId,
        'helperName': helperName,
        'message': message,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HelpOffer.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final requestId = (json['requestId'] as String?)?.trim();
    if (id == null || id.isEmpty || requestId == null || requestId.isEmpty) {
      throw const FormatException('Invalid HelpOffer: missing id or requestId');
    }

    return HelpOffer(
      id: id,
      requestId: requestId,
      helperId: (json['helperId'] as String?)?.trim() ?? 'neighbor',
      helperName: (json['helperName'] as String?)?.trim() ?? 'Community Helper',
      message: (json['message'] as String?)?.trim() ?? '',
      status: OfferStatus.fromName(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class RequestFlag {
  const RequestFlag({
    required this.requestId,
    required this.reason,
    required this.createdAt,
  });

  final String requestId;
  final String reason;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'requestId': requestId,
        'reason': reason,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RequestFlag.fromJson(Map<String, dynamic> json) {
    return RequestFlag(
      requestId: (json['requestId'] as String?)?.trim() ?? '',
      reason: (json['reason'] as String?)?.trim() ?? 'Other',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
