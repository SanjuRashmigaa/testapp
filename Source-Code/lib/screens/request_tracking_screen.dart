import 'package:material_ui/material_ui.dart';

import '../models/help_request.dart';
import '../models/request_history_entry.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badges.dart';
import 'request_detail_screen.dart';

class RequestTrackingScreen extends StatefulWidget {
  const RequestTrackingScreen({
    super.key,
    required this.controller,
    this.initialRequestId,
  });

  final HelpriaController controller;
  final String? initialRequestId;

  @override
  State<RequestTrackingScreen> createState() => _RequestTrackingScreenState();
}

class _RequestTrackingScreenState extends State<RequestTrackingScreen> {
  RequestStatus? _selectedStatus;
  bool _myRequestsOnly = false;
  late final Set<String> _expandedIds;

  @override
  void initState() {
    super.initState();
    _expandedIds = {
      if (widget.initialRequestId != null) widget.initialRequestId!,
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        final allVisible = controller.requests.where((r) {
          if (widget.initialRequestId != null) {
            return r.id == widget.initialRequestId;
          }
          if (_myRequestsOnly && !controller.isOwnedByMe(r)) return false;
          if (!_myRequestsOnly && r.status == RequestStatus.draft) return false;
          return true;
        }).toList();

        final filtered = _selectedStatus == null
            ? allVisible
            : allVisible.where((r) => r.status == _selectedStatus).toList();

        final openCount =
            allVisible.where((r) => r.status == RequestStatus.open).length;
        final inProgressCount = allVisible
            .where((r) => r.status == RequestStatus.inProgress)
            .length;
        final completedCount =
            allVisible.where((r) => r.status == RequestStatus.completed).length;

        final isSingle = widget.initialRequestId != null;

        return Scaffold(
          appBar: AppBar(
            title: Text(isSingle ? 'Request History' : 'Request Tracking'),
          ),
          body: Column(
            children: [
              if (!isSingle) ...[
                // Status summary banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), AppColors.royalBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        _TrackStat(label: 'Open', value: '$openCount'),
                        const SizedBox(width: 8),
                        _TrackStat(
                          label: 'In Progress',
                          value: '$inProgressCount',
                        ),
                        const SizedBox(width: 8),
                        _TrackStat(
                          label: 'Completed',
                          value: '$completedCount',
                        ),
                      ],
                    ),
                  ),
                ),

                // Scope & Status filter row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      key: const Key('tracking-scope-toggle'),
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: false, label: Text('All Requests')),
                        ButtonSegment(value: true, label: Text('My Requests')),
                      ],
                      selected: {_myRequestsOnly},
                      onSelectionChanged: (selection) {
                        setState(() => _myRequestsOnly = selection.first);
                      },
                    ),
                  ),
                ),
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
                      ...RequestStatus.workflowStatuses.map((status) {
                        final selected = _selectedStatus == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status.label),
                            showCheckmark: false,
                            selected: selected,
                            onSelected: (isSelected) => setState(
                              () =>
                                  _selectedStatus = isSelected ? status : null,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.timeline_rounded,
                        title: _selectedStatus == null
                            ? 'No requests to track'
                            : 'No ${_selectedStatus!.label.toLowerCase()} requests',
                        subtitle: _myRequestsOnly
                            ? 'Requests you post will appear here with full status history.'
                            : 'Try changing your status filter to view request history.',
                        actionLabel: _selectedStatus == null
                            ? null
                            : 'Show all',
                        onAction: _selectedStatus == null
                            ? null
                            : () => setState(() => _selectedStatus = null),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final req = filtered[index];
                          final entries = controller.historyForRequest(req.id);
                          final isExpanded =
                              isSingle || _expandedIds.contains(req.id);

                          return _TrackingCard(
                            request: req,
                            entries: entries,
                            isExpanded: isExpanded,
                            showToggle: !isSingle,
                            theme: theme,
                            colors: colors,
                            onToggle: () {
                              setState(() {
                                if (_expandedIds.contains(req.id)) {
                                  _expandedIds.remove(req.id);
                                } else {
                                  _expandedIds.add(req.id);
                                }
                              });
                            },
                            onOpenDetail: () {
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
      },
    );
  }
}

class _TrackStat extends StatelessWidget {
  const _TrackStat({required this.label, required this.value});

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

class _TrackingCard extends StatelessWidget {
  const _TrackingCard({
    required this.request,
    required this.entries,
    required this.isExpanded,
    required this.showToggle,
    required this.theme,
    required this.colors,
    required this.onToggle,
    required this.onOpenDetail,
  });

  final HelpRequest request;
  final List<RequestHistoryEntry> entries;
  final bool isExpanded;
  final bool showToggle;
  final ThemeData theme;
  final ColorScheme colors;
  final VoidCallback onToggle;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final step = switch (request.status) {
      RequestStatus.draft => -1,
      RequestStatus.open => 0,
      RequestStatus.inProgress => 1,
      RequestStatus.completed => 2,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CategoryPill(category: request.category),
                const Spacer(),
                StatusBadge(status: request.status),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              request.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${request.requesterName} • ${request.neighborhood}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // 3-step visual progress bar
            if (step >= 0) ...[
              Row(
                children: [
                  _ProgressStep(label: 'Open', active: step >= 0),
                  Expanded(
                    child: Container(
                      height: 2.5,
                      color: step >= 1
                          ? AppColors.primaryBlue
                          : colors.outlineVariant,
                    ),
                  ),
                  _ProgressStep(label: 'In Progress', active: step >= 1),
                  Expanded(
                    child: Container(
                      height: 2.5,
                      color: step >= 2
                          ? AppColors.successGreen
                          : colors.outlineVariant,
                    ),
                  ),
                  _ProgressStep(
                    label: 'Completed',
                    active: step >= 2,
                    completedColor: AppColors.successGreen,
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // History toggle / header
            Row(
              children: [
                Icon(Icons.history_rounded, size: 16, color: colors.primary),
                const SizedBox(width: 6),
                Text(
                  'Status History (${entries.length})',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (showToggle)
                  TextButton.icon(
                    key: Key('toggle-history-${request.id}'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: onToggle,
                    icon: Icon(
                      isExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 18,
                    ),
                    label: Text(isExpanded ? 'Hide' : 'Show'),
                  ),
              ],
            ),

            if (isExpanded) ...[
              const SizedBox(height: 6),
              if (entries.isEmpty)
                Text(
                  'No history events recorded yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                ...entries.asMap().entries.map((mapEntry) {
                  final idx = mapEntry.key;
                  final item = mapEntry.value;
                  final isLast = idx == entries.length - 1;
                  return _HistoryTimelineRow(
                    entry: item,
                    isLast: isLast,
                    theme: theme,
                    colors: colors,
                  );
                }),
            ],

            const Divider(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onOpenDetail,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text(
                  'View Details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.label,
    required this.active,
    this.completedColor,
  });

  final String label;
  final bool active;
  final Color? completedColor;

  @override
  Widget build(BuildContext context) {
    final color =
        active ? (completedColor ?? AppColors.primaryBlue) : Colors.grey.shade400;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          active ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 18,
          color: color,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _HistoryTimelineRow extends StatelessWidget {
  const _HistoryTimelineRow({
    required this.entry,
    required this.isLast,
    required this.theme,
    required this.colors,
  });

  final RequestHistoryEntry entry;
  final bool isLast;
  final ThemeData theme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: entry.status.color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: colors.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 2 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry.status.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: entry.status.color,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Formatters.timeAgo(entry.timestamp),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    'by ${entry.actorName}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
