import 'package:material_ui/material_ui.dart';

import '../models/help_request.dart';
import '../providers/helpria_controller.dart';

Future<void> showRequestFilterSheet({
  required BuildContext context,
  required HelpriaController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) => _RequestFilterSheetBody(
        controller: controller,
        scrollController: scrollController,
      ),
    ),
  );
}

class _RequestFilterSheetBody extends StatelessWidget {
  const _RequestFilterSheetBody({
    required this.controller,
    required this.scrollController,
  });

  final HelpriaController controller;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final locations = controller.availableLocations;
        final matchCount = controller.filteredRequests.length;

        const statusOptions = [
          RequestStatus.open,
          RequestStatus.inProgress,
          RequestStatus.resolved,
          RequestStatus.cancelled,
        ];

        return SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
                child: Row(
                  children: [
                    Text(
                      'Filter Requests',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      key: const Key('filter-reset-all'),
                      onPressed: controller.activeFilterCount > 0 ||
                              controller.searchQuery.isNotEmpty
                          ? controller.clearFilters
                          : null,
                      icon: const Icon(Icons.clear_all_rounded, size: 18),
                      label: const Text('Reset All'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  key: const Key('filter-sheet-list'),
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  children: [
                    // 1. Location
                    const _FilterSectionTitle(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      key: const Key('filter-location-dropdown'),
                      initialValue: controller.selectedLocation ?? '',
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_on_outlined),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: '',
                          child: Text('All locations'),
                        ),
                        ...locations.map(
                          (loc) => DropdownMenuItem<String>(
                            value: loc,
                            child: Text(loc),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        controller.setLocationFilter(
                          (value == null || value.isEmpty) ? null : value,
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // 2. Category
                    const _FilterSectionTitle(
                      icon: Icons.category_outlined,
                      title: 'Category',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          showCheckmark: false,
                          selected: controller.selectedCategory == null,
                          onSelected: (_) =>
                              controller.setCategoryFilter(null),
                        ),
                        ...HelpCategory.values.map((category) {
                          final selected =
                              controller.selectedCategory == category;
                          return ChoiceChip(
                            showCheckmark: false,
                            avatar: Icon(
                              category.icon,
                              size: 16,
                              color: selected ? Colors.white : colors.primary,
                            ),
                            label: Text(category.label),
                            selected: selected,
                            onSelected: (_) => controller.setCategoryFilter(
                              selected ? null : category,
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 3. Urgency
                    const _FilterSectionTitle(
                      icon: Icons.priority_high_rounded,
                      title: 'Urgency Level',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Any'),
                          showCheckmark: false,
                          selected: controller.selectedUrgency == null,
                          onSelected: (_) => controller.setUrgencyFilter(null),
                        ),
                        ...HelpUrgency.values.map((urgency) {
                          final selected =
                              controller.selectedUrgency == urgency;
                          return ChoiceChip(
                            showCheckmark: false,
                            label: Text(urgency.label),
                            selected: selected,
                            onSelected: (_) => controller.setUrgencyFilter(
                              selected ? null : urgency,
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 4. Request Status
                    const _FilterSectionTitle(
                      icon: Icons.task_alt_rounded,
                      title: 'Request Status',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Any status'),
                          showCheckmark: false,
                          selected: controller.selectedStatus == null,
                          onSelected: (_) => controller.setStatusFilter(null),
                        ),
                        ...statusOptions.map((status) {
                          final selected = controller.selectedStatus == status;
                          return ChoiceChip(
                            showCheckmark: false,
                            label: Text(status.label),
                            selected: selected,
                            onSelected: (_) => controller.setStatusFilter(
                              selected ? null : status,
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(color: colors.outlineVariant),
                  ),
                ),
                child: FilledButton.icon(
                  key: const Key('filter-apply-button'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    'Show $matchCount ${matchCount == 1 ? 'Result' : 'Results'}',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterSectionTitle extends StatelessWidget {
  const _FilterSectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
