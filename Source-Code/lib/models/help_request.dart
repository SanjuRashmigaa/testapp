import 'package:material_ui/material_ui.dart';

enum HelpCategory {
  groceries('Groceries', Icons.shopping_basket_outlined),
  medical('Medical', Icons.medical_services_outlined),
  elderlyCare('Elderly Care', Icons.volunteer_activism_outlined),
  transport('Transport', Icons.directions_car_outlined),
  repairs('Repairs', Icons.build_outlined),
  tutoring('Tutoring', Icons.menu_book_outlined),
  emergency('Emergency', Icons.warning_amber_rounded);

  const HelpCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static HelpCategory fromName(String? raw) {
    return HelpCategory.values.firstWhere(
      (c) => c.name == raw,
      orElse: () => HelpCategory.groceries,
    );
  }
}

enum HelpUrgency {
  low('Low', Color(0xFF64748B)),
  medium('Medium', Color(0xFF2563EB)),
  high('High', Color(0xFFD97706)),
  urgent('Urgent', Color(0xFFDC2626));

  const HelpUrgency(this.label, this.color);

  final String label;
  final Color color;

  static HelpUrgency fromName(String? raw) {
    return HelpUrgency.values.firstWhere(
      (u) => u.name == raw,
      orElse: () => HelpUrgency.medium,
    );
  }
}

enum RequestStatus {
  draft('Draft', Color(0xFF475569)),
  open('Open', Color(0xFF1D4ED8)),
  inProgress('In Progress', Color(0xFFD97706)),
  completed('Completed', Color(0xFF16A34A));

  const RequestStatus(this.label, this.color);

  final String label;
  final Color color;

  /// The three primary public request lifecycle statuses.
  static const List<RequestStatus> workflowStatuses = [
    open,
    inProgress,
    completed,
  ];

  static RequestStatus fromName(String? raw) {
    // Migrate legacy status values stored by older app versions.
    if (raw == 'resolved') return RequestStatus.completed;
    return RequestStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => RequestStatus.open,
    );
  }
}

class HelpRequest {
  const HelpRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.urgency,
    required this.status,
    required this.neighborhood,
    required this.timeframe,
    required this.requesterId,
    required this.requesterName,
    required this.createdAt,
    this.contactNote,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final HelpCategory category;
  final HelpUrgency urgency;
  final RequestStatus status;
  final String neighborhood;
  final String timeframe;
  final String requesterId;
  final String requesterName;
  final DateTime createdAt;
  final String? contactNote;
  final DateTime? updatedAt;

  HelpRequest copyWith({
    String? id,
    String? title,
    String? description,
    HelpCategory? category,
    HelpUrgency? urgency,
    RequestStatus? status,
    String? neighborhood,
    String? timeframe,
    String? requesterId,
    String? requesterName,
    DateTime? createdAt,
    String? contactNote,
    DateTime? updatedAt,
  }) {
    return HelpRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      neighborhood: neighborhood ?? this.neighborhood,
      timeframe: timeframe ?? this.timeframe,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      createdAt: createdAt ?? this.createdAt,
      contactNote: contactNote ?? this.contactNote,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'urgency': urgency.name,
        'status': status.name,
        'neighborhood': neighborhood,
        'timeframe': timeframe,
        'requesterId': requesterId,
        'requesterName': requesterName,
        'createdAt': createdAt.toIso8601String(),
        'contactNote': contactNote,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory HelpRequest.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final title = (json['title'] as String?)?.trim();
    if (id == null || id.isEmpty || title == null || title.isEmpty) {
      throw const FormatException('Invalid HelpRequest: missing id or title');
    }

    return HelpRequest(
      id: id,
      title: title,
      description: (json['description'] as String?)?.trim() ?? '',
      category: HelpCategory.fromName(json['category'] as String?),
      urgency: HelpUrgency.fromName(json['urgency'] as String?),
      status: RequestStatus.fromName(json['status'] as String?),
      neighborhood: (json['neighborhood'] as String?)?.trim() ?? 'Local area',
      timeframe: (json['timeframe'] as String?)?.trim() ?? 'Flexible',
      requesterId: (json['requesterId'] as String?)?.trim() ?? 'anonymous',
      requesterName: (json['requesterName'] as String?)?.trim() ?? 'Neighbor',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      contactNote: (json['contactNote'] as String?)?.trim(),
      updatedAt: json['updatedAt'] is String
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }
}
