import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/status_badges.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({
    super.key,
    required this.controller,
    required this.onSaved,
    this.editingRequest,
  });

  final HelpriaController controller;
  final VoidCallback onSaved;
  final HelpRequest? editingRequest;

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _timeframeController;
  late final TextEditingController _contactNoteController;

  late HelpCategory _selectedCategory;
  late HelpUrgency _selectedUrgency;
  bool _submitting = false;
  bool _showPreview = false;

  bool get _isEditing => widget.editingRequest != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.editingRequest;
    _titleController = TextEditingController(text: edit?.title ?? '');
    _descriptionController =
        TextEditingController(text: edit?.description ?? '');
    _locationController = TextEditingController(
      text: edit?.neighborhood ?? widget.controller.profile.neighborhood,
    );
    _timeframeController = TextEditingController(
      text: edit?.timeframe ?? 'Today',
    );
    _contactNoteController =
        TextEditingController(text: edit?.contactNote ?? '');
    _selectedCategory = edit?.category ?? HelpCategory.groceries;
    _selectedUrgency = edit?.urgency ?? HelpUrgency.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _timeframeController.dispose();
    _contactNoteController.dispose();
    super.dispose();
  }

  String _urgencyHint(HelpUrgency urgency) => switch (urgency) {
        HelpUrgency.low => 'Flexible — anytime within the next few days.',
        HelpUrgency.medium => 'Standard — helpful within 24–48 hours.',
        HelpUrgency.high => 'Important — needed later today or tomorrow.',
        HelpUrgency.urgent => 'Immediate — highlighted at the top for nearby help.',
      };

  Future<void> _submit({bool publish = true}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      if (_isEditing) {
        final nextStatus =
            publish && widget.editingRequest!.status == RequestStatus.draft
                ? RequestStatus.open
                : widget.editingRequest!.status;
        final saved = await widget.controller.editOwnRequest(
          widget.editingRequest!.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            category: _selectedCategory,
            urgency: _selectedUrgency,
            status: nextStatus,
            neighborhood: _locationController.text.trim(),
            timeframe: _timeframeController.text.trim(),
            contactNote: _contactNoteController.text.trim().isEmpty
                ? null
                : _contactNoteController.text.trim(),
          ),
        );
        if (!saved) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('You can only edit your own help requests.'),
              ),
            );
          }
          return;
        }
      } else {
        await widget.controller.createRequest(
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory,
          urgency: _selectedUrgency,
          neighborhood: _locationController.text,
          timeframe: _timeframeController.text,
          contactNote: _contactNoteController.text,
          publish: publish,
        );
        _titleController.clear();
        _descriptionController.clear();
        _locationController.text = widget.controller.profile.neighborhood;
        _timeframeController.text = 'Today';
        _contactNoteController.clear();
        setState(() {
          _selectedCategory = HelpCategory.groceries;
          _selectedUrgency = HelpUrgency.medium;
          _showPreview = false;
        });
      }

      if (mounted) {
        final message = _isEditing
            ? (publish && widget.editingRequest!.status == RequestStatus.draft
                ? 'Draft published live to your community!'
                : 'Help request updated successfully.')
            : (publish
                ? 'Saved & published to the community database!'
                : 'Saved as a private draft on this device.');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        widget.onSaved();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final formContent = Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          if (!_isEditing) ...[
            Text(
              'Ask your community',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Fill in the title, description, category, location, and urgency level.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
          ],
          _FormSectionCard(
            icon: Icons.article_outlined,
            title: 'Request Basics',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const Key('request-title-field'),
                  controller: _titleController,
                  maxLength: AppConstants.maxTitleLength,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) {
                    if (_showPreview) setState(() {});
                  },
                  validator: Validators.validateTitle,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g., Pick up groceries for senior neighbor',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('request-description-field'),
                  controller: _descriptionController,
                  maxLines: 4,
                  maxLength: AppConstants.maxDescriptionLength,
                  onChanged: (_) {
                    if (_showPreview) setState(() {});
                  },
                  validator: Validators.validateDescription,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText:
                        'Describe what help is needed, items, or special instructions.',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _FormSectionCard(
            icon: Icons.category_outlined,
            title: 'Category & Urgency Level',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<HelpCategory>(
                  key: const Key('request-category-dropdown'),
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.label_outline_rounded),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  items: HelpCategory.values
                      .map(
                        (category) => DropdownMenuItem<HelpCategory>(
                          value: category,
                          child: Row(
                            children: [
                              Icon(category.icon, size: 18, color: colors.primary),
                              const SizedBox(width: 10),
                              Text(category.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HelpCategory.values.map((category) {
                    final selected = _selectedCategory == category;
                    return ChoiceChip(
                      showCheckmark: false,
                      avatar: Icon(
                        category.icon,
                        size: 16,
                        color: selected ? Colors.white : colors.primary,
                      ),
                      label: Text(category.label),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Text(
                  'Urgency level',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<HelpUrgency>(
                    key: const Key('request-urgency-selector'),
                    showSelectedIcon: false,
                    segments: HelpUrgency.values
                        .map(
                          (urgency) => ButtonSegment<HelpUrgency>(
                            value: urgency,
                            label: Text(
                              urgency.label,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                    selected: {_selectedUrgency},
                    onSelectionChanged: (selection) =>
                        setState(() => _selectedUrgency = selection.first),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: _selectedUrgency.color
                        .withValues(alpha: isDark ? 0.18 : 0.09),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _selectedUrgency.color
                          .withValues(alpha: isDark ? 0.40 : 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _selectedUrgency.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _urgencyHint(_selectedUrgency),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _FormSectionCard(
            icon: Icons.location_on_outlined,
            title: 'Location & Timing',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const Key('request-location-field'),
                  controller: _locationController,
                  maxLength: AppConstants.maxNeighborhoodLength,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) {
                    if (_showPreview) setState(() {});
                  },
                  validator: Validators.validateNeighborhood,
                  decoration: InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g., Greenview Heights, Block B',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: TextButton(
                      onPressed: () {
                        setState(() {
                          _locationController.text =
                              widget.controller.profile.neighborhood;
                        });
                      },
                      child: const Text(
                        'My area',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('request-timeframe-field'),
                  controller: _timeframeController,
                  textInputAction: TextInputAction.next,
                  validator: Validators.validateTimeframe,
                  decoration: const InputDecoration(
                    labelText: 'Preferred timeframe',
                    hintText: 'e.g., Today before 7:00 PM',
                    prefixIcon: Icon(Icons.schedule_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contactNoteController,
                  validator: Validators.validateContactNote,
                  decoration: const InputDecoration(
                    labelText: 'Meeting / drop-off note (optional)',
                    hintText: 'e.g., Leave at lobby security desk',
                    prefixIcon: Icon(Icons.sticky_note_2_outlined),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              title: const Text(
                'Preview request card',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: const Text(
                'Check how your post will appear to neighbors',
                style: TextStyle(fontSize: 12),
              ),
              value: _showPreview,
              onChanged: (value) => setState(() => _showPreview = value),
            ),
          ),
          if (_showPreview) ...[
            const SizedBox(height: 12),
            _RequestPreviewCard(
              title: _titleController.text.trim().isEmpty
                  ? 'Your request title will appear here'
                  : _titleController.text.trim(),
              description: _descriptionController.text.trim().isEmpty
                  ? 'Your description will appear here so neighbors know how to help.'
                  : _descriptionController.text.trim(),
              category: _selectedCategory,
              urgency: _selectedUrgency,
              location: _locationController.text.trim().isEmpty
                  ? 'Location'
                  : _locationController.text.trim(),
              timeframe: _timeframeController.text.trim().isEmpty
                  ? 'Today'
                  : _timeframeController.text.trim(),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 19, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Privacy tip: avoid sharing exact apartment passwords, ID numbers, or sensitive financial details in public posts.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('submit-request-button'),
            onPressed: _submitting ? null : () => _submit(publish: true),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    _isEditing &&
                            widget.editingRequest!.status != RequestStatus.draft
                        ? Icons.save_outlined
                        : Icons.publish_rounded,
                  ),
            label: Text(
              _isEditing
                  ? (widget.editingRequest!.status == RequestStatus.draft
                      ? 'Save & Publish Draft'
                      : 'Save Changes')
                  : 'Submit & Publish Request',
            ),
          ),
          if (!_isEditing) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                key: const Key('save-draft-button'),
                onPressed: _submitting ? null : () => _submit(publish: false),
                icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                label: const Text('Save as Draft'),
              ),
            ),
          ],
        ],
        ),
      ),
    );

    if (_isEditing) return formContent;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.outlineVariant)),
          ),
          child: const SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'New Help Request',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: formContent,
    );
  }
}

class _RequestPreviewCard extends StatelessWidget {
  const _RequestPreviewCard({
    required this.title,
    required this.description,
    required this.category,
    required this.urgency,
    required this.location,
    required this.timeframe,
  });

  final String title;
  final String description;
  final HelpCategory category;
  final HelpUrgency urgency;
  final String location;
  final String timeframe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.blueTintBorder, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4.5, color: urgency.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryPill(category: category),
                        const SizedBox(width: 6),
                        UrgencyBadge(urgency: urgency),
                        const Spacer(),
                        const StatusBadge(status: RequestStatus.open),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            location,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            timeframe,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: colors.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
