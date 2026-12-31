import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../providers/helpria_controller.dart';
import '../utils/validators.dart';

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
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _timeframeController;
  late final TextEditingController _contactNoteController;

  late HelpCategory _selectedCategory;
  late HelpUrgency _selectedUrgency;
  bool _submitting = false;

  bool get _isEditing => widget.editingRequest != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.editingRequest;
    _titleController = TextEditingController(text: edit?.title ?? '');
    _descriptionController =
        TextEditingController(text: edit?.description ?? '');
    _neighborhoodController = TextEditingController(
      text: edit?.neighborhood ?? widget.controller.profile.neighborhood,
    );
    _timeframeController = TextEditingController(text: edit?.timeframe ?? '');
    _contactNoteController =
        TextEditingController(text: edit?.contactNote ?? '');
    _selectedCategory = edit?.category ?? HelpCategory.groceries;
    _selectedUrgency = edit?.urgency ?? HelpUrgency.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _neighborhoodController.dispose();
    _timeframeController.dispose();
    _contactNoteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      if (_isEditing) {
        await widget.controller.updateRequest(
          widget.editingRequest!.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            category: _selectedCategory,
            urgency: _selectedUrgency,
            neighborhood: _neighborhoodController.text.trim(),
            timeframe: _timeframeController.text.trim(),
            contactNote: _contactNoteController.text.trim().isEmpty
                ? null
                : _contactNoteController.text.trim(),
          ),
        );
      } else {
        await widget.controller.createRequest(
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory,
          urgency: _selectedUrgency,
          neighborhood: _neighborhoodController.text,
          timeframe: _timeframeController.text,
          contactNote: _contactNoteController.text,
        );
        _titleController.clear();
        _descriptionController.clear();
        _timeframeController.clear();
        _contactNoteController.clear();
        setState(() {
          _selectedCategory = HelpCategory.groceries;
          _selectedUrgency = HelpUrgency.medium;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Request updated successfully.'
                  : 'Your help request is now live locally!',
            ),
          ),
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

    final formContent = Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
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
              'Share clear details so nearby neighbors can respond quickly.',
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
                  controller: _titleController,
                  maxLength: AppConstants.maxTitleLength,
                  textInputAction: TextInputAction.next,
                  validator: Validators.validateTitle,
                  decoration: const InputDecoration(
                    labelText: 'Request title',
                    hintText: 'e.g., Pick up groceries for senior neighbor',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Category',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 16),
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
              ],
            ),
          ),
          const SizedBox(height: 14),
          _FormSectionCard(
            icon: Icons.location_on_outlined,
            title: 'Details & Timing',
            child: Column(
              children: [
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  maxLength: AppConstants.maxDescriptionLength,
                  validator: Validators.validateDescription,
                  decoration: const InputDecoration(
                    labelText: 'Details',
                    hintText:
                        'Describe what help is needed, items, or instructions.',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _neighborhoodController,
                  maxLength: AppConstants.maxNeighborhoodLength,
                  textInputAction: TextInputAction.next,
                  validator: Validators.validateNeighborhood,
                  decoration: const InputDecoration(
                    labelText: 'Neighborhood / area',
                    hintText: 'e.g., Greenview Heights',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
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
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(_isEditing ? Icons.save_outlined : Icons.send_rounded),
            label: Text(_isEditing ? 'Save Changes' : 'Post Help Request'),
          ),
        ],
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
