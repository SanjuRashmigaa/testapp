import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/request_card.dart';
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
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final selected = widget.controller.selectedUrgency;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter requests',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show open requests only'),
                  subtitle: const Text('Hide in-progress and resolved posts'),
                  value: widget.controller.openOnly,
                  onChanged: (value) {
                    widget.controller.setOpenOnly(value);
                    Navigator.pop(context);
                  },
                ),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Urgency level',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Any'),
                      selected: selected == null,
                      onSelected: (_) {
                        widget.controller.setUrgencyFilter(null);
                        Navigator.pop(context);
                      },
                    ),
                    ...HelpUrgency.values.map(
                      (u) => ChoiceChip(
                        label: Text(u.label),
                        selected: selected == u,
                        onSelected: (_) {
                          widget.controller.setUrgencyFilter(u);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = controller.filteredRequests;
    final hasActiveFilters = controller.searchQuery.isNotEmpty ||
        controller.selectedCategory != null ||
        controller.selectedUrgency != null ||
        controller.openOnly;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                            Text(
                              controller.settings.neighborhoodOnly
                                  ? '${controller.profile.neighborhood} only'
                                  : 'Community requests • ${controller.profile.neighborhood}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Filter options',
                        onPressed: _openUrgencyFilterSheet,
                        icon: Badge(
                          isLabelVisible: controller.selectedUrgency != null ||
                              controller.openOnly,
                          child: const Icon(Icons.tune_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CommunityStatsBanner(
                    openCount: controller.openCount,
                    inProgressCount: controller.inProgressCount,
                    resolvedCount: controller.resolvedCount,
                    onPostTap: widget.onCreateTap,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: controller.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search help requests, area, or skill...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                controller.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: controller.selectedCategory == null,
                            onSelected: (_) =>
                                controller.setCategoryFilter(null),
                          ),
                        ),
                        ...HelpCategory.values.map(
                          (category) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(category.icon, size: 16),
                              label: Text(category.label),
                              selected:
                                  controller.selectedCategory == category,
                              onSelected: (isSelected) =>
                                  controller.setCategoryFilter(
                                isSelected ? category : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasActiveFilters) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${items.length} ${items.length == 1 ? 'result' : 'results'} found',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            controller.clearFilters();
                          },
                          icon: const Icon(Icons.clear_all_rounded, size: 16),
                          label: const Text('Clear filters'),
                        ),
                      ],
                    ),
                  ],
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
                    ? 'Try clearing your search or category filter to see more neighborhood posts.'
                    : 'Be the first to post a local help request for your community.',
                actionLabel: hasActiveFilters ? 'Reset filters' : 'Post request',
                onAction: () {
                  if (hasActiveFilters) {
                    _searchController.clear();
                    controller.clearFilters();
                  } else {
                    widget.onCreateTap();
                  }
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final req = items[index];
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
    required this.resolvedCount,
    required this.onPostTap,
  });

  final int openCount;
  final int inProgressCount;
  final int resolvedCount;
  final VoidCallback onPostTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, Color.lerp(colors.primary, colors.secondary, 0.45)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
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
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Offer a hand or ask neighbors nearby.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colors.primary,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: onPostTap,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Ask Help'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _StatItem(label: 'Open', value: '$openCount'),
              const SizedBox(width: 8),
              _StatItem(label: 'Active', value: '$inProgressCount'),
              const SizedBox(width: 8),
              _StatItem(label: 'Resolved', value: '$resolvedCount'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
