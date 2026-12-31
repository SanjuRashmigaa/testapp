import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/helpria_logo.dart';
import '../widgets/offer_help_sheet.dart';
import '../widgets/request_card.dart';
import '../widgets/request_filter_sheet.dart';
import '../widgets/section_header.dart';
import 'request_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({
    super.key,
    required this.controller,
    required this.onCreateTap,
  });

  final HelpriaController controller;
  final VoidCallback onCreateTap;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openUrgencyFilterSheet() {
    showRequestFilterSheet(
      context: context,
      controller: widget.controller,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = controller.filteredRequests;
    final hasActiveFilters = controller.searchQuery.isNotEmpty ||
        controller.activeFilterCount > 0;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              bottom: BorderSide(color: colors.outlineVariant),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const HelpriaLogo(size: 40, showShadow: false),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            height: 1.05,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 12.5,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                controller.settings.neighborhoodOnly
                                    ? '${controller.profile.neighborhood} only'
                                    : controller.profile.neighborhood,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Filter options',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _openUrgencyFilterSheet,
                    icon: Badge(
                      isLabelVisible: controller.activeFilterCount > 0,
                      label: Text('${controller.activeFilterCount}'),
                      backgroundColor: AppColors.urgentRed,
                      child: const Icon(Icons.tune_rounded, size: 21),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CommunityStatsBanner(
                    openCount: controller.openCount,
                    inProgressCount: controller.inProgressCount,
                    completedCount: controller.completedCount,
                    onPostTap: widget.onCreateTap,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {});
                      controller.setSearchQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search help requests, area, or skill...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                                controller.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: controller.selectedCategory == null,
                            showCheckmark: false,
                            onSelected: (_) =>
                                controller.setCategoryFilter(null),
                          ),
                        ),
                        ...HelpCategory.values.map(
                          (category) {
                            final isSelected =
                                controller.selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                showCheckmark: false,
                                avatar: Icon(
                                  category.icon,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : colors.primary,
                                ),
                                label: Text(category.label),
                                selected: isSelected,
                                onSelected: (selected) =>
                                    controller.setCategoryFilter(
                                  selected ? category : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  if (controller.activeFilterCount > 0) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (controller.selectedLocation != null)
                          InputChip(
                            avatar: const Icon(Icons.location_on_outlined, size: 15),
                            label: Text(controller.selectedLocation!),
                            onDeleted: () => controller.setLocationFilter(null),
                          ),
                        if (controller.selectedCategory != null)
                          InputChip(
                            avatar: Icon(controller.selectedCategory!.icon, size: 15),
                            label: Text(controller.selectedCategory!.label),
                            onDeleted: () => controller.setCategoryFilter(null),
                          ),
                        if (controller.selectedUrgency != null)
                          InputChip(
                            avatar: const Icon(Icons.priority_high_rounded, size: 15),
                            label: Text('Urgency: ${controller.selectedUrgency!.label}'),
                            onDeleted: () => controller.setUrgencyFilter(null),
                          ),
                        if (controller.selectedStatus != null)
                          InputChip(
                            avatar: const Icon(Icons.task_alt_rounded, size: 15),
                            label: Text('Status: ${controller.selectedStatus!.label}'),
                            onDeleted: () => controller.setStatusFilter(null),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  SectionHeader(
                    title: hasActiveFilters
                        ? 'Filtered Requests'
                        : 'Nearby Help Requests',
                    subtitle:
                        '${items.length} ${items.length == 1 ? 'request' : 'requests'} available',
                    trailing: hasActiveFilters
                        ? TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: colors.primary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              controller.clearFilters();
                            },
                            icon: const Icon(Icons.clear_all_rounded, size: 17),
                            label: const Text('Clear'),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.volunteer_activism_outlined,
                title: hasActiveFilters
                    ? 'No matching help requests'
                    : 'No requests posted yet',
                subtitle: hasActiveFilters
                    ? 'Try clearing your search or category filter to view more community posts.'
                    : 'Be the first neighbor to ask for or offer local assistance.',
                actionLabel: hasActiveFilters ? 'Reset filters' : 'Post request',
                onAction: () {
                  if (hasActiveFilters) {
                    _searchController.clear();
                    setState(() {});
                    controller.clearFilters();
                  } else {
                    widget.onCreateTap();
                  }
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final req = items[index];
                  final isAvailable = !controller.isOwnedByMe(req) &&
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
              ),
            ),
        ],
      ),
    );
  }
}

class _CommunityStatsBanner extends StatelessWidget {
  const _CommunityStatsBanner({
    required this.openCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.onPostTap,
  });

  final int openCount;
  final int inProgressCount;
  final int completedCount;
  final VoidCallback onPostTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E40AF), AppColors.royalBlue, AppColors.skyBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x331D4ED8),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -32,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -24,
            bottom: -40,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local Support Hub',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Lend a hand or ask neighbors nearby.',
                            style: TextStyle(
                              color: Color(0xFFDBEAFE),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryBlue,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onPostTap,
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text('Ask Help'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatItem(
                      label: 'Open',
                      value: '$openCount',
                      icon: Icons.radio_button_checked_rounded,
                    ),
                    const SizedBox(width: 8),
                    _StatItem(
                      label: 'In Progress',
                      value: '$inProgressCount',
                      icon: Icons.pending_actions_rounded,
                    ),
                    const SizedBox(width: 8),
                    _StatItem(
                      label: 'Completed',
                      value: '$completedCount',
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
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
          ],
        ),
      ),
    );
  }
}
