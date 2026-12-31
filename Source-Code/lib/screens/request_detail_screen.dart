import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../models/help_offer.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/offer_help_sheet.dart';
import '../widgets/status_badges.dart';
import 'create_request_screen.dart';
import 'private_chat_screen.dart';
import 'request_tracking_screen.dart';

class RequestDetailScreen extends StatelessWidget {
  const RequestDetailScreen({
    super.key,
    required this.requestId,
    required this.controller,
  });

  final String requestId;
  final HelpriaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final request = controller.findRequestById(requestId);
        if (request == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Request details')),
            body: const Center(
              child: Text('This request is no longer available.'),
            ),
          );
        }

        final isOwner = controller.isOwnedByMe(request);
        final isBookmarked = controller.isBookmarked(request.id);
        final isFlagged = controller.isFlagged(request.id);
        final hasMyOffer = controller.hasActiveOfferFromMe(request.id);
        final offers = controller.offersForRequest(request.id);
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Request details'),
            actions: [
              if (isOwner) ...[
                IconButton(
                  tooltip: 'Edit request',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          appBar: AppBar(title: const Text('Edit Request')),
                          body: CreateRequestScreen(
                            controller: controller,
                            editingRequest: request,
                            onSaved: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Delete request',
                  icon: Icon(Icons.delete_outline_rounded, color: colors.error),
                  onPressed: () => _confirmDelete(context, request),
                ),
              ],
              IconButton(
                key: const Key('detail-tracking-button'),
                tooltip: 'View status history',
                icon: const Icon(Icons.timeline_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RequestTrackingScreen(
                        controller: controller,
                        initialRequestId: request.id,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Copy summary',
                icon: const Icon(Icons.share_outlined),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: Formatters.formatShareSummary(request)),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Request summary copied to clipboard.'),
                      ),
                    );
                  }
                },
              ),
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Save request',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
                onPressed: () => controller.toggleBookmark(request.id),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'flag') {
                    _showFlagDialog(context, request);
                  } else if (value == 'edit') {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          appBar: AppBar(title: const Text('Edit request')),
                          body: CreateRequestScreen(
                            controller: controller,
                            editingRequest: request,
                            onSaved: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                    );
                  } else if (value == 'delete') {
                    _confirmDelete(context, request);
                  }
                },
                itemBuilder: (context) => [
                  if (isOwner) ...[
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit request'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline, color: Colors.red),
                        title: Text(
                          'Delete request',
                          style: TextStyle(color: Colors.red),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                  const PopupMenuItem(
                    value: 'flag',
                    child: ListTile(
                      leading: Icon(Icons.flag_outlined),
                      title: Text('Report / flag'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              if (isFlagged)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.flag_rounded, color: colors.onErrorContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You flagged this post locally for community safety review.',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CategoryPill(category: request.category),
                  UrgencyBadge(urgency: request.urgency),
                  StatusBadge(status: request.status),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: colors.primaryContainer,
                            child: Text(
                              request.requesterName.isNotEmpty
                                  ? request.requesterName[0].toUpperCase()
                                  : 'N',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Posted by ${request.requesterName} • ${Formatters.timeAgo(request.createdAt)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        'How you can help',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        request.description,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Neighborhood',
                        value: request.neighborhood,
                      ),
                      const Divider(height: 20),
                      _InfoRow(
                        icon: Icons.schedule_outlined,
                        label: 'Preferred timeframe',
                        value: request.timeframe,
                      ),
                      if (request.contactNote != null &&
                          request.contactNote!.isNotEmpty) ...[
                        const Divider(height: 20),
                        _InfoRow(
                          icon: Icons.info_outline_rounded,
                          label: 'Drop-off / contact note',
                          value: request.contactNote!,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _StatusTimeline(
                status: request.status,
                canUpdate: isOwner && request.status != RequestStatus.draft,
                onChanged: (nextStatus) async {
                  final ok = await controller.updateOwnRequestStatus(
                    request.id,
                    nextStatus,
                  );
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Status updated to ${nextStatus.label}.',
                          ),
                        ),
                      );
                  }
                },
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    'Community Offers (${offers.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (offers.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      'No neighbors have offered help yet. Be the first to lend a hand!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...offers.map(
                  (offer) => _OfferTile(
                    offer: offer,
                    canManage: isOwner,
                    canMessage: controller.canMessageForOffer(offer),
                    onMessage: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PrivateChatScreen(
                            controller: controller,
                            requestId: request.id,
                            offerId: offer.id,
                          ),
                        ),
                      );
                    },
                    onAccept: () async {
                      final ok = await controller.acceptOffer(
                        requestId: request.id,
                        offerId: offer.id,
                      );
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                'Accepted ${offer.helperName}\'s offer!',
                              ),
                            ),
                          );
                      }
                    },
                    onDecline: () async {
                      final ok = await controller.declineOffer(
                        requestId: request.id,
                        offerId: offer.id,
                      );
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                'Declined ${offer.helperName}\'s offer.',
                              ),
                            ),
                          );
                      }
                    },
                    onComplete: () async {
                      final ok = await controller.completeOffer(
                        requestId: request.id,
                        offerId: offer.id,
                      );
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Offer marked completed & request completed!',
                              ),
                            ),
                          );
                      }
                    },
                  ),
                ),
            ],
          ),
          bottomSheet: _BottomActionBar(
            request: request,
            isOwner: isOwner,
            hasMyOffer: hasMyOffer,
            onOfferHelp: () => _showOfferSheet(context, request),
            onWithdrawOffer: () async {
              await controller.withdrawMyOffer(request.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Your offer was withdrawn.')),
                );
              }
            },
            onResolve: () async {
              final ok = await controller.updateOwnRequestStatus(
                request.id,
                RequestStatus.completed,
              );
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Marked request as completed. Thank you!'),
                  ),
                );
              }
            },
            onReopen: () async {
              final ok = await controller.updateOwnRequestStatus(
                request.id,
                RequestStatus.open,
              );
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Request reopened.'),
                  ),
                );
              }
            },
            onPublish: () async {
              await controller.publishRequest(request.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Draft published live to the community feed!'),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  void _showOfferSheet(BuildContext context, HelpRequest request) {
    showOfferHelpSheet(
      context: context,
      controller: controller,
      request: request,
    );
  }

  void _showFlagDialog(BuildContext context, HelpRequest request) {
    String selectedReason = AppConstants.flagReasons.first;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Report request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select a reason. Flags are saved locally on this device.',
              ),
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: selectedReason,
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selectedReason = value);
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: AppConstants.flagReasons
                      .map(
                        (reason) => RadioListTile<String>(
                          value: reason,
                          title: Text(reason, style: const TextStyle(fontSize: 13)),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await controller.flagRequest(
                  requestId: request.id,
                  reason: selectedReason,
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Request flagged for safety review.'),
                    ),
                  );
                }
              },
              child: const Text('Submit Flag'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, HelpRequest request) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete request?'),
        content: Text(
          'Are you sure you want to delete "${request.title}"? This removes it and its local offers from your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await controller.deleteOwnRequest(request.id);
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: colors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({
    required this.status,
    this.canUpdate = false,
    this.onChanged,
  });

  final RequestStatus status;
  final bool canUpdate;
  final ValueChanged<RequestStatus>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final step = switch (status) {
      RequestStatus.draft => -1,
      RequestStatus.open => 0,
      RequestStatus.inProgress => 1,
      RequestStatus.completed => 2,
    };

    if (step == -1) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.edit_note_rounded, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Saved as a private draft. Publish it when ready.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _TimelineNode(label: 'Open', active: step >= 0),
                Expanded(
                  child: Divider(
                    thickness: 2,
                    color: step >= 1 ? colors.primary : colors.outlineVariant,
                  ),
                ),
                _TimelineNode(label: 'In Progress', active: step >= 1),
                Expanded(
                  child: Divider(
                    thickness: 2,
                    color: step >= 2 ? colors.primary : colors.outlineVariant,
                  ),
                ),
                _TimelineNode(label: 'Completed', active: step >= 2),
              ],
            ),
            if (canUpdate && onChanged != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<RequestStatus>(
                  key: const Key('owner-status-selector'),
                  showSelectedIcon: false,
                  segments: RequestStatus.workflowStatuses
                      .map(
                        (s) => ButtonSegment<RequestStatus>(
                          value: s,
                          label: Text(
                            s.label,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ),
                      )
                      .toList(),
                  selected: {status},
                  onSelectionChanged: (selection) => onChanged!(selection.first),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          active ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 20,
          color: active ? colors.primary : colors.outline,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? colors.primary : colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.offer,
    this.canManage = false,
    this.canMessage = false,
    this.onMessage,
    this.onAccept,
    this.onDecline,
    this.onComplete,
  });

  final HelpOffer offer;
  final bool canManage;
  final bool canMessage;
  final VoidCallback? onMessage;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final inactive = offer.status == OfferStatus.withdrawn ||
        offer.status == OfferStatus.declined;

    final badgeColor = switch (offer.status) {
      OfferStatus.offered => AppColors.primaryBlue,
      OfferStatus.accepted => AppColors.successGreen,
      OfferStatus.completed => AppColors.successGreen,
      OfferStatus.declined => AppColors.urgentRed,
      OfferStatus.withdrawn => const Color(0xFF64748B),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    offer.helperName.isNotEmpty
                        ? offer.helperName[0].toUpperCase()
                        : 'H',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    offer.helperName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    offer.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              offer.message,
              style: TextStyle(
                color: inactive
                    ? colors.onSurfaceVariant.withValues(alpha: 0.6)
                    : colors.onSurface,
                decoration: inactive ? TextDecoration.lineThrough : null,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              Formatters.timeAgo(offer.createdAt),
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
            if (canManage && offer.status == OfferStatus.offered) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('decline-offer-${offer.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(38),
                        foregroundColor: AppColors.urgentRed,
                        side: BorderSide(
                          color: AppColors.urgentRed.withValues(alpha: 0.35),
                        ),
                      ),
                      onPressed: onDecline,
                      icon: const Icon(Icons.close_rounded, size: 17),
                      label: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: Key('accept-offer-${offer.id}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(38),
                        backgroundColor: AppColors.successGreen,
                      ),
                      onPressed: onAccept,
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('Accept Offer'),
                    ),
                  ),
                ],
              ),
            ],
            if (canMessage) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: Key('message-offer-${offer.id}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(38),
                  ),
                  onPressed: onMessage,
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                  label: const Text('Private Message'),
                ),
              ),
            ],
            if (canManage && offer.status == OfferStatus.accepted) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: Key('complete-offer-${offer.id}'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(38),
                  ),
                  onPressed: onComplete,
                  icon: const Icon(Icons.task_alt_rounded, size: 17),
                  label: const Text('Mark Help Completed'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.request,
    required this.isOwner,
    required this.hasMyOffer,
    required this.onOfferHelp,
    required this.onWithdrawOffer,
    required this.onResolve,
    required this.onReopen,
    required this.onPublish,
  });

  final HelpRequest request;
  final bool isOwner;
  final bool hasMyOffer;
  final VoidCallback onOfferHelp;
  final VoidCallback onWithdrawOffer;
  final VoidCallback onResolve;
  final VoidCallback onReopen;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDraft = request.status == RequestStatus.draft;
    final isClosed = request.status == RequestStatus.completed;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: isOwner
            ? (isDraft
                ? FilledButton.icon(
                    onPressed: onPublish,
                    icon: const Icon(Icons.publish_rounded),
                    label: const Text('Publish Request'),
                  )
                : isClosed
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: onReopen,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reopen Request'),
                      )
                    : FilledButton.icon(
                        onPressed: onResolve,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Mark as Completed'),
                      ))
            : isClosed
                ? OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: null,
                    icon: const Icon(Icons.check_circle_rounded),
                    label: const Text('Request Completed'),
                  )
                : hasMyOffer
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: onWithdrawOffer,
                        icon: const Icon(Icons.undo_rounded),
                        label: const Text('Withdraw My Offer'),
                      )
                    : FilledButton.icon(
                        onPressed: onOfferHelp,
                        icon: const Icon(Icons.volunteer_activism_rounded),
                        label: const Text('Offer to Help'),
                      ),
      ),
    );
  }
}
