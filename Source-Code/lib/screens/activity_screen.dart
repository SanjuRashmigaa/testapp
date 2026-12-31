import 'package:material_ui/material_ui.dart';

import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/request_card.dart';
import 'request_detail_screen.dart';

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
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Activity'),
          surfaceTintColor: Colors.transparent,
          bottom: TabBar(
            tabs: [
              Tab(text: 'Posted (${controller.myRequests.length})'),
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
              emptyIcon: Icons.post_add_rounded,
              emptyTitle: 'No requests posted yet',
              emptySubtitle:
                  'Requests you create will appear here so you can update or resolve them.',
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
    this.actionLabel,
    this.onAction,
  });

  final List<HelpRequest> requests;
  final HelpriaController controller;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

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
        return RequestCard(
          request: req,
          offerCount: controller.offersForRequest(req.id).length,
          isBookmarked: controller.isBookmarked(req.id),
          isFlagged: controller.isFlagged(req.id),
          onBookmarkToggle: () => controller.toggleBookmark(req.id),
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
