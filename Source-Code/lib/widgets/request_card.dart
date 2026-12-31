import 'package:material_ui/material_ui.dart';

import '../models/help_request.dart';
import '../utils/formatters.dart';
import 'status_badges.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.offerCount,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmarkToggle,
    this.isFlagged = false,
  });

  final HelpRequest request;
  final int offerCount;
  final bool isBookmarked;
  final bool isFlagged;
  final VoidCallback onTap;
  final VoidCallback onBookmarkToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CategoryPill(category: request.category),
                  const SizedBox(width: 6),
                  UrgencyBadge(urgency: request.urgency),
                  const Spacer(),
                  if (isFlagged)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Tooltip(
                        message: 'Flagged for review',
                        child: Icon(
                          Icons.flag_rounded,
                          size: 16,
                          color: colors.error,
                        ),
                      ),
                    ),
                  StatusBadge(status: request.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                request.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                request.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      request.neighborhood,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.schedule_outlined,
                    size: 15,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      request.timeframe,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.4)),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: colors.primaryContainer,
                    child: Text(
                      request.requesterName.isNotEmpty
                          ? request.requesterName[0].toUpperCase()
                          : 'N',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${request.requesterName} • ${Formatters.timeAgo(request.createdAt)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (offerCount > 0) ...[
                    Icon(
                      Icons.handshake_outlined,
                      size: 15,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$offerCount',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Save request',
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isBookmarked
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      size: 20,
                    ),
                    onPressed: onBookmarkToggle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
