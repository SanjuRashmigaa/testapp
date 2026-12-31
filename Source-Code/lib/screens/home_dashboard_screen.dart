import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_feature_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/helpria_logo.dart';
import '../widgets/offer_help_sheet.dart';
import '../widgets/request_card.dart';
import '../widgets/request_filter_sheet.dart';
import '../widgets/section_header.dart';
import 'notifications_screen.dart';
import 'request_detail_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.controller,
    required this.onBrowseRequests,
    required this.onPostRequest,
    required this.onOfferHelp,
    required this.onOpenActivity,
    required this.onOpenProfile,
  });

  final HelpriaController controller;
  final VoidCallback onBrowseRequests;
  final VoidCallback onPostRequest;
  final VoidCallback onOfferHelp;
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenProfile;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  HelpCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    widget.controller.clearFilters();
    setState(() => _selectedCategory = null);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profile = controller.profile;

    final query = _searchController.text.trim().toLowerCase();
    final hasSearch = query.isNotEmpty ||
        _selectedCategory != null ||
        controller.activeFilterCount > 0;

    final availableRequests = controller.requests.where((r) {
      if (r.status == RequestStatus.draft) return false;
      if (controller.settings.neighborhoodOnly &&
          r.neighborhood.toLowerCase() != profile.neighborhood.toLowerCase()) {
        return false;
      }
      if (controller.selectedLocation != null &&
          r.neighborhood.toLowerCase() !=
              controller.selectedLocation!.toLowerCase()) {
        return false;
      }
      final activeCategory = _selectedCategory ?? controller.selectedCategory;
      if (activeCategory != null && r.category != activeCategory) {
        return false;
      }
      if (controller.selectedUrgency != null &&
          r.urgency != controller.selectedUrgency) {
        return false;
      }
      if (controller.selectedStatus != null &&
          r.status != controller.selectedStatus) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchesTitle = r.title.toLowerCase().contains(query);
        final matchesCategory = r.category.label.toLowerCase().contains(query);
        if (!matchesTitle && !matchesCategory) return false;
      }
      return true;
    }).toList();

    final firstName = profile.displayName.trim().split(' ').first;
    final activityTotal =
        controller.myRequests.length + controller.helpingRequests.length;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.outlineVariant)),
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
                                profile.neighborhood,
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
                    key: const Key('home-notifications-button'),
                    tooltip: 'Notifications',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              NotificationsScreen(controller: controller),
                        ),
                      );
                    },
                    icon: Badge(
                      isLabelVisible: controller.unreadNotificationsCount > 0,
                      label: Text('${controller.unreadNotificationsCount}'),
                      backgroundColor: AppColors.urgentRed,
                      child: const Icon(Icons.notifications_outlined, size: 21),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Search requests',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _searchFocusNode.requestFocus(),
                    icon: const Icon(Icons.search_rounded, size: 21),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        key: const Key('home-dashboard-list'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          _DashboardHeroCard(
            firstName: firstName.isEmpty ? 'Neighbor' : firstName,
            openCount: controller.openCount,
            inProgressCount: controller.inProgressCount,
            completedCount: controller.completedCount,
            onQuickPost: widget.onPostRequest,
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'Quick Actions',
            subtitle: 'Five core ways to connect and support your community',
          ),
          const SizedBox(height: 12),

          // Card 1: Featured full-width card — Browse Help Requests
          DashboardFeatureCard(
            icon: Icons.explore_rounded,
            title: 'Browse Help Requests',
            subtitle:
                'Discover nearby requests for groceries, medicine, rides, repairs, and tutoring.',
            badgeText: '${controller.openCount} Open',
            accentColor: AppColors.primaryBlue,
            onTap: widget.onBrowseRequests,
          ),
          const SizedBox(height: 10),

          // Cards 2 & 3: Post Request + Offer to Help
          Row(
            children: [
              Expanded(
                child: DashboardFeatureCard(
                  compact: true,
                  icon: Icons.add_circle_rounded,
                  title: 'Post Request',
                  subtitle: 'Ask nearby neighbors for help.',
                  accentColor: AppColors.royalBlue,
                  onTap: widget.onPostRequest,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardFeatureCard(
                  compact: true,
                  icon: Icons.handshake_rounded,
                  title: 'Offer Help',
                  subtitle: 'Jump straight to open needs.',
                  badgeText: '${controller.openCount}',
                  accentColor: AppColors.successGreen,
                  onTap: widget.onOfferHelp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Cards 4 & 5: My Activity + Profile & Safety
          Row(
            children: [
              Expanded(
                child: DashboardFeatureCard(
                  compact: true,
                  icon: Icons.volunteer_activism_rounded,
                  title: 'My Activity',
                  subtitle: 'Posted, helping & saved lists.',
                  badgeText: activityTotal > 0 ? '$activityTotal' : null,
                  accentColor: AppColors.warningAmber,
                  onTap: widget.onOpenActivity,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DashboardFeatureCard(
                  compact: true,
                  icon: Icons.shield_rounded,
                  title: 'Profile & Safety',
                  subtitle: 'Edit profile, theme & safety tips.',
                  accentColor: const Color(0xFF475569),
                  onTap: widget.onOpenProfile,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),
          SectionHeader(
            title: 'Community Help Requests',
            subtitle:
                '${availableRequests.length} ${availableRequests.length == 1 ? 'request' : 'requests'} available',
            trailing: TextButton.icon(
              onPressed: () => showRequestFilterSheet(
                context: context,
                controller: controller,
              ),
              icon: Badge(
                isLabelVisible: controller.activeFilterCount > 0,
                label: Text('${controller.activeFilterCount}'),
                backgroundColor: AppColors.urgentRed,
                child: const Icon(Icons.tune_rounded, size: 18),
              ),
              label: const Text(
                'Filters',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('home-search-bar'),
            controller: _searchController,
            focusNode: _searchFocusNode,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by title or category...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      key: const Key('home-search-clear'),
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _clearSearch,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    showCheckmark: false,
                    selected: _selectedCategory == null,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = null),
                  ),
                ),
                ...HelpCategory.values.map((category) {
                  final selected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      showCheckmark: false,
                      avatar: Icon(
                        category.icon,
                        size: 15,
                        color: selected ? Colors.white : colors.primary,
                      ),
                      label: Text(category.label),
                      selected: selected,
                      onSelected: (isSelected) => setState(
                        () => _selectedCategory = isSelected ? category : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (availableRequests.isEmpty)
            EmptyState(
              icon: hasSearch
                  ? Icons.search_off_rounded
                  : Icons.volunteer_activism_outlined,
              title: hasSearch
                  ? 'No matching requests'
                  : 'No community requests available',
              subtitle: hasSearch
                  ? 'Try another title keyword or pick a different category.'
                  : 'Be the first neighbor to ask for help or adjust your neighborhood filter.',
              actionLabel: hasSearch ? 'Clear search' : 'Post request',
              onAction: hasSearch ? _clearSearch : widget.onPostRequest,
            )
          else
            ...availableRequests.map(
              (req) {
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
        ],
      ),
    );
  }
}

class _DashboardHeroCard extends StatelessWidget {
  const _DashboardHeroCard({
    required this.firstName,
    required this.openCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.onQuickPost,
  });

  final String firstName;
  final int openCount;
  final int inProgressCount;
  final int completedCount;
  final VoidCallback onQuickPost;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), AppColors.royalBlue, AppColors.skyBlue],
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
            right: -30,
            top: -36,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $firstName 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            AppConstants.appTagline,
                            style: TextStyle(
                              color: Color(0xFFDBEAFE),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryBlue,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onQuickPost,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Ask Help'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _HeroStat(label: 'Open', value: '$openCount'),
                    const SizedBox(width: 8),
                    _HeroStat(label: 'In Progress', value: '$inProgressCount'),
                    const SizedBox(width: 8),
                    _HeroStat(label: 'Completed', value: '$completedCount'),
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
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
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.05,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFDBEAFE),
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
