import 'package:material_ui/material_ui.dart';

import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/offer_help_sheet.dart';
import '../widgets/request_card.dart';
import 'create_request_screen.dart';
import 'my_offers_screen.dart';
import 'request_detail_screen.dart';
import 'request_tracking_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({
    super.key,
    required this.controller,
    required this.onCreateTap,
  });

  final HelpriaController controller;
  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    final incomingOffers = controller.pendingOffersOnMyRequests;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Activity'),
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              key: const Key('open-tracking-button'),
              tooltip: 'Track requests',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RequestTrackingScreen(controller: controller),
                  ),
                );
              },
              icon: const Icon(Icons.timeline_rounded),
            ),
            TextButton.icon(
              key: const Key('open-my-offers-button'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MyOffersScreen(controller: controller),
                  ),
                );
              },
              icon: const Icon(Icons.handshake_outlined, size: 18),
              label: Text('My Offers (${controller.myOffers.length})'),
            ),
            const SizedBox(width: 6),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                text: incomingOffers > 0
                    ? 'Posted (${controller.myRequests.length}) • $incomingOffers'
                    : 'Posted (${controller.myRequests.length})',
              ),
              Tab(text: 'Helping (${controller.helpingRequests.length})'),
              Tab(text: 'Saved (${controller.savedRequests.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestListTab(
              requests: controller.myRequests,
              controller: controller,
              allowOwnerActions: true,
              emptyIcon: Icons.post_add_rounded,
              emptyTitle: 'No requests posted yet',
              emptySubtitle:
                  'Requests you create will appear here so you can edit, publish, or delete them.',
              actionLabel: 'Post request',
              onAction: onCreateTap,
            ),
            _RequestListTab(
              requests: controller.helpingRequests,
              controller: controller,
              emptyIcon: Icons.handshake_outlined,
              emptyTitle: 'Not helping anyone yet',
              emptySubtitle:
                  'When you offer to help a neighbor, those requests will be tracked here.',
            ),
            _RequestListTab(
              requests: controller.savedRequests,
              controller: controller,
              emptyIcon: Icons.bookmark_border_rounded,
              emptyTitle: 'No saved requests',
              emptySubtitle:
                  'Tap the bookmark icon on any post to save it for quick access later.',
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestListTab extends StatelessWidget {
  const _RequestListTab({
    required this.requests,
    required this.controller,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    this.allowOwnerActions = false,
    this.actionLabel,
    this.onAction,
  });

  final List<HelpRequest> requests;
  final HelpriaController controller;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final bool allowOwnerActions;
  final String? actionLabel;
  final VoidCallback? onAction;

  void _openEdit(BuildContext context, HelpRequest req) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Edit Request')),
          body: CreateRequestScreen(
            controller: controller,
            editingRequest: req,
            onSaved: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, HelpRequest req) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete request?'),
        content: Text(
          'Are you sure you want to delete "${req.title}"? This removes it and any offers from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final deleted = await controller.deleteOwnRequest(req.id);
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
              if (deleted) {
                messenger
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: const Text('Request deleted.'),
                      action: SnackBarAction(
                        label: 'Undo',
                        onPressed: () => controller.restoreRequest(req),
                      ),
                    ),
                  );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: actionLabel,
        onAction: onAction,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final req = requests[index];
        final isOwner = controller.isOwnedByMe(req);
        final isAvailable = !isOwner &&
            (req.status == RequestStatus.open ||
                req.status == RequestStatus.inProgress);
        final hasMyOffer = controller.hasActiveOfferFromMe(req.id);
        return RequestCard(
          request: req,
          offerCount: controller.offersForRequest(req.id).length,
          isBookmarked: controller.isBookmarked(req.id),
          isFlagged: controller.isFlagged(req.id),
          hasMyOffer: hasMyOffer,
          onOfferHelp: isAvailable && !hasMyOffer
              ? () => showOfferHelpSheet(
                    context: context,
                    controller: controller,
                    request: req,
                  )
              : null,
          onWithdrawOffer: isAvailable && hasMyOffer
              ? () async {
                  await controller.withdrawMyOffer(req.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Your offer was withdrawn.'),
                        ),
                      );
                  }
                }
              : null,
          onBookmarkToggle: () => controller.toggleBookmark(req.id),
          onEdit: (allowOwnerActions && isOwner)
              ? () => _openEdit(context, req)
              : null,
          onDelete: (allowOwnerActions && isOwner)
              ? () => _confirmDelete(context, req)
              : null,
          onStatusChange: (allowOwnerActions &&
                  isOwner &&
                  req.status != RequestStatus.draft)
              ? (nextStatus) async {
                  final ok = await controller.updateOwnRequestStatus(
                    req.id,
                    nextStatus,
                  );
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Request status updated to ${nextStatus.label}.',
                          ),
                        ),
                      );
                  }
                }
              : null,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RequestDetailScreen(
                  requestId: req.id,
                  controller: controller,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
