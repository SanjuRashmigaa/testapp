import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'private_chat_screen.dart';
import 'request_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
  });

  final HelpriaController controller;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final all = controller.notifications;
        final items = _unreadOnly
            ? all.where((n) => !n.isRead).toList()
            : all;
        final unreadCount = controller.unreadNotificationsCount;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              unreadCount > 0
                  ? 'Notifications ($unreadCount)'
                  : 'Notifications',
            ),
            actions: [
              if (unreadCount > 0)
                TextButton(
                  key: const Key('notifications-mark-all-read'),
                  onPressed: controller.markAllNotificationsRead,
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              if (all.isNotEmpty)
                IconButton(
                  tooltip: 'Clear all notifications',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: controller.clearNotifications,
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      showCheckmark: false,
                      selected: !_unreadOnly,
                      onSelected: (_) => setState(() => _unreadOnly = false),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text('Unread ($unreadCount)'),
                      showCheckmark: false,
                      selected: _unreadOnly,
                      onSelected: (_) => setState(() => _unreadOnly = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: _unreadOnly
                            ? 'No unread notifications'
                            : 'You are all caught up',
                        subtitle: _unreadOnly
                            ? 'All message and accepted offer alerts have been read.'
                            : 'Alerts for new messages and accepted help offers will appear here.',
                        actionLabel: _unreadOnly ? 'Show all' : null,
                        onAction: _unreadOnly
                            ? () => setState(() => _unreadOnly = false)
                            : null,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return _NotificationTile(
                            notification: item,
                            theme: theme,
                            colors: colors,
                            onTap: () async {
                              await controller.markNotificationRead(item.id);
                              if (!context.mounted) return;
                              final offer =
                                  controller.findOfferById(item.offerId);
                              if (offer != null &&
                                  controller.canMessageForOffer(offer)) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PrivateChatScreen(
                                      controller: controller,
                                      requestId: item.requestId,
                                      offerId: item.offerId,
                                    ),
                                  ),
                                );
                              } else if (controller
                                      .findRequestById(item.requestId) !=
                                  null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => RequestDetailScreen(
                                      requestId: item.requestId,
                                      controller: controller,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.theme,
    required this.colors,
    required this.onTap,
  });

  final AppNotification notification;
  final ThemeData theme;
  final ColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAccepted = notification.type == NotificationType.offerAccepted;
    final accent = isAccepted ? AppColors.successGreen : AppColors.primaryBlue;
    final icon = isAccepted
        ? Icons.check_circle_rounded
        : Icons.chat_bubble_rounded;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: notification.isRead
          ? colors.surface
          : colors.primaryContainer.withValues(alpha: 0.45),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${notification.type.label} • ${Formatters.timeAgo(notification.createdAt)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
