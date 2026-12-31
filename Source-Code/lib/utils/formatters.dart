import '../models/help_request.dart';

abstract final class Formatters {
  static String timeAgo(DateTime timestamp, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(timestamp);

    if (diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return '$m ${m == 1 ? 'min' : 'mins'} ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return '$h ${h == 1 ? 'hr' : 'hrs'} ago';
    }
    if (diff.inDays == 1) {
      return 'Yesterday';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    }

    final month = _months[timestamp.month - 1];
    return '$month ${timestamp.day}';
  }

  static String formatShareSummary(HelpRequest request) {
    final buffer = StringBuffer()
      ..writeln('Helpria Community Help Request')
      ..writeln('Title: ${request.title}')
      ..writeln('Category: ${request.category.label} | Urgency: ${request.urgency.label}')
      ..writeln('Status: ${request.status.label}')
      ..writeln('Area: ${request.neighborhood}')
      ..writeln('Timeframe: ${request.timeframe}')
      ..writeln('Posted by: ${request.requesterName}')
      ..writeln('')
      ..writeln(request.description);
    return buffer.toString().trim();
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
}
