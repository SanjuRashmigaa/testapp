import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/help_request.dart';
import '../models/user_profile.dart';
import '../providers/helpria_controller.dart';
import '../services/auth_service.dart';
import '../services/firebase_config.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/status_badges.dart';
import '../widgets/user_avatar.dart';
import 'logout_screen.dart';
import 'my_offers_screen.dart';
import 'notifications_screen.dart';
import 'request_detail_screen.dart';
import 'request_tracking_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    this.authService,
  });

  final HelpriaController controller;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    final settings = controller.settings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Safety'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditProfileSheet(context, profile),
          ),
        ],
      ),
      body: ListView(
        key: const Key('profile-screen-list'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1E40AF), AppColors.royalBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(
                        key: const Key('profile-avatar'),
                        profile: profile,
                        radius: 30,
                        onEditTap: () => _showEditProfileSheet(context, profile),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: Color(0xFFDBEAFE),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  profile.neighborhood,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFDBEAFE),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            if (authService?.currentAccount != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                authService!.currentAccount!.email,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white70,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (profile.bio.isNotEmpty) ...[
                        Text(
                          profile.bio,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (profile.skills.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: profile.skills
                              .map(
                                (skill) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    skill,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Row(
                        children: [
                          _MiniStat(
                            label: 'Posted',
                            value: '${controller.myRequests.length}',
                          ),
                          const SizedBox(width: 8),
                          _MiniStat(
                            label: 'Helping',
                            value: '${controller.helpingRequests.length}',
                          ),
                          const SizedBox(width: 8),
                          _MiniStat(
                            label: 'Saved',
                            value: '${controller.savedRequests.length}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'My Request History',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          RequestTrackingScreen(controller: controller),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _ProfileRequestHistoryCard(
            requests: controller.myRequests,
            controller: controller,
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              key: const Key('profile-my-offers-tile'),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.handshake_outlined,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              title: const Text(
                'My Offers',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${controller.myOffers.length} submitted • ${controller.myActiveOffersCount} active',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MyOffersScreen(controller: controller),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              key: const Key('profile-notifications-tile'),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.notifications_outlined,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              title: const Text(
                'Notifications',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                controller.unreadNotificationsCount > 0
                    ? '${controller.unreadNotificationsCount} unread alerts'
                    : 'Messages & accepted offer alerts',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NotificationsScreen(controller: controller),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              key: const Key('profile-tracking-tile'),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.timeline_rounded,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              title: const Text(
                'Request Tracking',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${controller.openCount} open • ${controller.inProgressCount} in progress • ${controller.completedCount} completed',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RequestTrackingScreen(controller: controller),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Preferences',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Appearance',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.brightness_auto_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            controller.updateSettings(
                              settings.copyWith(themeMode: selection.first),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('My neighborhood only'),
                  subtitle: Text(
                    'Only display posts from ${profile.neighborhood}',
                  ),
                  value: settings.neighborhoodOnly,
                  onChanged: (value) {
                    controller.updateSettings(
                      settings.copyWith(neighborhoodOnly: value),
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Highlight urgent requests'),
                  subtitle: const Text('Local preference for emergency reminders'),
                  value: settings.urgentAlertsEnabled,
                  onChanged: (value) {
                    controller.updateSettings(
                      settings.copyWith(urgentAlertsEnabled: value),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Community Safety',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SafetyTipRow(
                    icon: Icons.public_outlined,
                    text: 'Meet in well-lit public places or apartment lobbies whenever possible.',
                  ),
                  SizedBox(height: 10),
                  _SafetyTipRow(
                    icon: Icons.lock_outline_rounded,
                    text: 'Never share OTPs, banking details, or house access codes in posts.',
                  ),
                  SizedBox(height: 10),
                  _SafetyTipRow(
                    icon: Icons.phone_in_talk_outlined,
                    text: 'For medical or safety emergencies, contact local emergency services first.',
                  ),
                  SizedBox(height: 10),
                  _SafetyTipRow(
                    icon: Icons.flag_outlined,
                    text: 'Use the Report / Flag option on any suspicious or unsafe request.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Cloud Database',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Card(
            child: ListTile(
              key: const Key('profile-firebase-status'),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: FirebaseBootstrap.isReady
                      ? AppColors.successGreen.withValues(alpha: 0.14)
                      : colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  FirebaseBootstrap.isReady
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  color: FirebaseBootstrap.isReady
                      ? AppColors.successGreen
                      : colors.primary,
                  size: 20,
                ),
              ),
              title: Text(
                FirebaseBootstrap.isReady
                    ? 'Firebase Connected'
                    : 'Offline Local Storage',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(FirebaseBootstrap.statusMessage),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Local Data Management',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Reset demo community data'),
                  subtitle: const Text(
                    'Restore sample requests, offers, and default profile',
                  ),
                  onTap: () => _confirmReset(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_sweep_outlined, color: colors.error),
                  title: Text(
                    'Clear all local posts',
                    style: TextStyle(color: colors.error),
                  ),
                  subtitle: const Text(
                    'Remove all saved requests, offers, and bookmarks on device',
                  ),
                  onTap: () => _confirmClear(context),
                ),
              ],
            ),
          ),
          if (authService != null) ...[
            const SizedBox(height: 14),
            Text(
              'Account',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Card(
              child: ListTile(
                leading: Icon(Icons.logout_rounded, color: colors.error),
                title: Text(
                  'Log Out',
                  style: TextStyle(
                    color: colors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  authService!.currentAccount?.email ?? 'Sign out of this device',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LogoutScreen(
                        authService: authService!,
                        onLoggedOut: () => Navigator.of(context).pop(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: Text(
              '${AppConstants.appName} v${AppConstants.appVersion} • Offline-First Edition',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context, UserProfile profile) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _EditProfileSheet(
        profile: profile,
        controller: controller,
        onSaved: () {
          if (sheetContext.mounted) {
            Navigator.pop(sheetContext);
          }
          messenger
            ..clearSnackBars()
            ..showSnackBar(
              const SnackBar(content: Text('Profile saved locally.')),
            );
        },
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores the initial community sample requests and resets your profile and settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.resetDemoData();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo community data restored.')),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: const Text(
          'All locally stored requests, offers, bookmarks, and flags will be deleted from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await controller.clearAllLocalData();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Local data cleared.')),
                );
              }
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: colors.primary,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRequestHistoryCard extends StatelessWidget {
  const _ProfileRequestHistoryCard({
    required this.requests,
    required this.controller,
  });

  final List<HelpRequest> requests;
  final HelpriaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (requests.isEmpty) {
      return Card(
        key: const Key('profile-request-history-empty'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.history_rounded,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No requests posted yet. Your submitted help requests and their statuses will appear here.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final preview = requests.take(3).toList();
    return Card(
      key: const Key('profile-request-history-list'),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < preview.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  preview[i].category.icon,
                  color: colors.primary,
                  size: 18,
                ),
              ),
              title: Text(
                preview[i].title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '${preview[i].neighborhood} • ${Formatters.timeAgo(preview[i].createdAt)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              trailing: StatusBadge(status: preview[i].status),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RequestDetailScreen(
                      requestId: preview[i].id,
                      controller: controller,
                    ),
                  ),
                );
              },
            ),
          ],
          if (requests.length > 3) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '+${requests.length - 3} more in full request history',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.profile,
    required this.controller,
    required this.onSaved,
  });

  final UserProfile profile;
  final HelpriaController controller;
  final VoidCallback onSaved;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _bioController;
  late final TextEditingController _photoUrlController;
  late String _selectedPreset;
  late Set<String> _selectedSkills;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _areaController = TextEditingController(text: widget.profile.neighborhood);
    _bioController = TextEditingController(text: widget.profile.bio);
    _photoUrlController =
        TextEditingController(text: widget.profile.photoUrl ?? '');
    _selectedPreset = widget.profile.avatarPresetId;
    _selectedSkills = Set<String>.from(widget.profile.skills);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _bioController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit neighbor profile',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              Center(
                child: UserAvatar(
                  profile: widget.profile.copyWith(
                    displayName: _nameController.text.trim().isNotEmpty
                        ? _nameController.text.trim()
                        : widget.profile.displayName,
                    avatarPresetId: _selectedPreset,
                    photoUrl: _photoUrlController.text.trim(),
                  ),
                  radius: 34,
                  showBorder: false,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Choose profile picture',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AvatarPreset.all.map((preset) {
                  final isSelected = _selectedPreset == preset.id;
                  return ChoiceChip(
                    key: Key('avatar-preset-${preset.id}'),
                    avatar: Icon(
                      preset.icon,
                      size: 16,
                      color: isSelected
                          ? Colors.white
                          : AppColors.primaryBlue,
                    ),
                    label: Text(
                      preset.label,
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedPreset = preset.id);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('edit-profile-photo-url'),
                controller: _photoUrlController,
                validator: Validators.validatePhotoUrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Profile picture URL (optional)',
                  hintText: 'https://example.com/photo.jpg',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('edit-profile-name'),
                controller: _nameController,
                validator: Validators.validateDisplayName,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Display name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('edit-profile-location'),
                controller: _areaController,
                validator: Validators.validateNeighborhood,
                decoration: const InputDecoration(
                  labelText: 'Location / Neighborhood',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bioController,
                maxLines: 2,
                maxLength: AppConstants.maxBioLength,
                validator: Validators.validateBio,
                decoration: const InputDecoration(
                  labelText: 'Short bio',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ways I can help',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: AppConstants.defaultSkills.map((skill) {
                  final selected = _selectedSkills.contains(skill);
                  return FilterChip(
                    label: Text(skill, style: const TextStyle(fontSize: 12)),
                    selected: selected,
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _selectedSkills.add(skill);
                        } else {
                          _selectedSkills.remove(skill);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final trimmedPhoto = _photoUrlController.text.trim();
                  await widget.controller.updateProfile(
                    widget.profile.copyWith(
                      displayName: _nameController.text.trim(),
                      neighborhood: _areaController.text.trim(),
                      bio: _bioController.text.trim(),
                      skills: _selectedSkills.toList(),
                      avatarPresetId: _selectedPreset,
                      photoUrl: trimmedPhoto.isEmpty ? null : trimmedPhoto,
                      clearPhotoUrl: trimmedPhoto.isEmpty,
                    ),
                  );
                  widget.onSaved();
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyTipRow extends StatelessWidget {
  const _SafetyTipRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: colors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ),
        ),
      ],
    );
  }
}
