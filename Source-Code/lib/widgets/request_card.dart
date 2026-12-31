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
    this.onEdit,
    this.onDelete,
    this.onOfferHelp,
    this.onWithdrawOffer,
    this.hasMyOffer = false,
    this.onStatusChange,
  });

  final HelpRequest request;
  final int offerCount;
  final bool isBookmarked;
  final bool isFlagged;
  final VoidCallback onTap;
  final VoidCallback onBookmarkToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onOfferHelp;
  final VoidCallback? onWithdrawOffer;
  final bool hasMyOffer;
  final ValueChanged<RequestStatus>? onStatusChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4.5,
                  color: request.urgency.color,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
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
                                    padding: const EdgeInsets.only(right: 6),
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
                            const SizedBox(height: 11),
                            Text(
                              request.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                                color: colors.onSurface,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              request.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.4,
                                fontSize: 13.5,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 14,
                              runSpacing: 6,
                              children: [
                                _MetaItem(
                                  icon: Icons.location_on_outlined,
                                  text: request.neighborhood,
                                  iconColor: colors.primary,
                                  bold: true,
                                ),
                                _MetaItem(
                                  icon: Icons.schedule_outlined,
                                  text: request.timeframe,
                                  iconColor: colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.surfaceContainer
                              : const Color(0xFFF8FAFC),
                          border: Border(
                            top: BorderSide(color: colors.outlineVariant),
                          ),
                        ),
                        child: Row(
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
                                  fontWeight: FontWeight.w800,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${request.requesterName} • ${Formatters.timeAgo(request.createdAt)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (offerCount > 0) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.handshake_outlined,
                                      size: 13,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$offerCount',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                            ],
                            if (onEdit != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                tooltip: 'Edit request',
                                icon: Icon(
                                  Icons.edit_outlined,
                                  color: colors.primary,
                                  size: 19,
                                ),
                                onPressed: onEdit,
                              ),
                            if (onDelete != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                tooltip: 'Delete request',
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colors.error,
                                  size: 19,
                                ),
                                onPressed: onDelete,
                              ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              tooltip: isBookmarked
                                  ? 'Remove bookmark'
                                  : 'Save request',
                              icon: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: isBookmarked
                                    ? colors.primary
                                    : colors.outline,
                                size: 20,
                              ),
                              onPressed: onBookmarkToggle,
                            ),
                          ],
                        ),
                      ),
                      if (onStatusChange != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colors.surfaceContainer
                                : const Color(0xFFF8FAFC),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Status:',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: RequestStatus.workflowStatuses.map(
                                    (status) {
                                      final selected =
                                          request.status == status;
                                      return ChoiceChip(
                                        key: Key(
                                          'card-status-${request.id}-${status.name}',
                                        ),
                                        label: Text(
                                          status.label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? Colors.white
                                                : status.color,
                                          ),
                                        ),
                                        selected: selected,
                                        selectedColor: status.color,
                                        showCheckmark: false,
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        side: BorderSide(
                                          color: status.color.withValues(
                                            alpha: 0.35,
                                          ),
                                        ),
                                        onSelected: (_) {
                                          if (!selected) {
                                            onStatusChange!(status);
                                          }
                                        },
                                      );
                                    },
                                  ).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (onOfferHelp != null || onWithdrawOffer != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? colors.surfaceContainer
                                : const Color(0xFFF8FAFC),
                          ),
                          child: hasMyOffer
                              ? OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  onPressed: onWithdrawOffer,
                                  icon: const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Offering Help • Withdraw',
                                    style: TextStyle(fontSize: 12.5),
                                  ),
                                )
                              : FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(38),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  onPressed: onOfferHelp,
                                  icon: const Icon(
                                    Icons.volunteer_activism_rounded,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Offer Help',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
    required this.iconColor,
    this.bold = false,
  });

  final IconData icon;
  final String text;
  final Color iconColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(
            color: bold
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
