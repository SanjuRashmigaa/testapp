import 'package:material_ui/material_ui.dart';

import '../models/help_offer.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badges.dart';
import 'private_chat_screen.dart';
import 'request_detail_screen.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({
    super.key,
    required this.controller,
  });

  final HelpriaController controller;

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  OfferStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final allOffers = controller.myOffers;
        final filtered = _selectedStatus == null
            ? allOffers
            : allOffers.where((o) => o.status == _selectedStatus).toList();

        final pendingCount =
            allOffers.where((o) => o.status == OfferStatus.offered).length;
        final acceptedCount =
            allOffers.where((o) => o.status == OfferStatus.accepted).length;
        final completedCount =
            allOffers.where((o) => o.status == OfferStatus.completed).length;

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Offers'),
          ),
          body: Column(
            children: [
              // Summary Banner
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E40AF), AppColors.royalBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      _OfferStatTile(label: 'Total', value: '${allOffers.length}'),
                      const SizedBox(width: 8),
                      _OfferStatTile(label: 'Pending', value: '$pendingCount'),
                      const SizedBox(width: 8),
                      _OfferStatTile(label: 'Accepted', value: '$acceptedCount'),
                      const SizedBox(width: 8),
                      _OfferStatTile(label: 'Done', value: '$completedCount'),
                    ],
                  ),
                ),
              ),

              // Status Filter Chips
              SizedBox(
                height: 40,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        showCheckmark: false,
                        selected: _selectedStatus == null,
                        onSelected: (_) =>
                            setState(() => _selectedStatus = null),
                      ),
                    ),
                    ...OfferStatus.values.map((status) {
                      final selected = _selectedStatus == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(status.label),
                          showCheckmark: false,
                          selected: selected,
                          onSelected: (isSelected) => setState(
                            () => _selectedStatus = isSelected ? status : null,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Offer List
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.handshake_outlined,
                        title: _selectedStatus == null
                            ? 'No offers submitted yet'
                            : 'No ${_selectedStatus!.label.toLowerCase()} offers',
                        subtitle: _selectedStatus == null
                            ? 'Tap "Offer Help" on any open community request to lend a hand.'
                            : 'Try another status filter to view your submitted offers.',
                        actionLabel:
                            _selectedStatus == null ? null : 'Show all offers',
                        onAction: _selectedStatus == null
                            ? null
                            : () => setState(() => _selectedStatus = null),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final offer = filtered[index];
                          final request =
                              controller.findRequestById(offer.requestId);
                          return _MyOfferCard(
                            offer: offer,
                            request: request,
                            onMessage: controller.canMessageForOffer(offer)
                                ? () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => PrivateChatScreen(
                                          controller: controller,
                                          requestId: offer.requestId,
                                          offerId: offer.id,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            onViewRequest: request == null
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => RequestDetailScreen(
                                          requestId: request.id,
                                          controller: controller,
                                        ),
                                      ),
                                    );
                                  },
                            onWithdraw: offer.status == OfferStatus.offered ||
                                    offer.status == OfferStatus.accepted
                                ? () async {
                                    await controller
                                        .withdrawMyOffer(offer.requestId);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                        ..clearSnackBars()
                                        ..showSnackBar(
                                          const SnackBar(
                                            content:
                                                Text('Your offer was withdrawn.'),
                                          ),
                                        );
                                    }
                                  }
                                : null,
                            theme: theme,
                            colors: colors,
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

class _OfferStatTile extends StatelessWidget {
  const _OfferStatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFDBEAFE),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyOfferCard extends StatelessWidget {
  const _MyOfferCard({
    required this.offer,
    required this.request,
    required this.onMessage,
    required this.onViewRequest,
    required this.onWithdraw,
    required this.theme,
    required this.colors,
  });

  final HelpOffer offer;
  final HelpRequest? request;
  final VoidCallback? onMessage;
  final VoidCallback? onViewRequest;
  final VoidCallback? onWithdraw;
  final ThemeData theme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final badgeColor = switch (offer.status) {
      OfferStatus.offered => AppColors.primaryBlue,
      OfferStatus.accepted => AppColors.successGreen,
      OfferStatus.completed => AppColors.successGreen,
      OfferStatus.declined => AppColors.urgentRed,
      OfferStatus.withdrawn => const Color(0xFF64748B),
    };

    final inactive = offer.status == OfferStatus.withdrawn ||
        offer.status == OfferStatus.declined;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewRequest,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (request != null) CategoryPill(category: request!.category),
                  const Spacer(),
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
              const SizedBox(height: 10),
              Text(
                request?.title ?? 'Removed help request',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (request != null) ...[
                const SizedBox(height: 3),
                Text(
                  '${request!.requesterName} • ${request!.neighborhood}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your offer',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      offer.message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: inactive
                            ? colors.onSurfaceVariant.withValues(alpha: 0.6)
                            : colors.onSurface,
                        decoration:
                            inactive ? TextDecoration.lineThrough : null,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    Formatters.timeAgo(offer.createdAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (onMessage != null)
                    TextButton.icon(
                      key: Key('my-offer-message-${offer.id}'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: onMessage,
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                      ),
                      label: const Text('Message'),
                    ),
                  if (onWithdraw != null)
                    TextButton.icon(
                      key: Key('my-offer-withdraw-${offer.id}'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.urgentRed,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: onWithdraw,
                      icon: const Icon(Icons.undo_rounded, size: 16),
                      label: const Text('Withdraw'),
                    ),
                  if (onViewRequest != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: onViewRequest,
                      child: const Text(
                        'View Request',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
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
