import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/user_profile.dart';
import '../providers/helpria_controller.dart';
import '../services/auth_service.dart';
import '../services/firebase_config.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import 'logout_screen.dart';
import 'my_offers_screen.dart';
import 'notifications_screen.dart';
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
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.blueTint,
                          child: Text(
                            profile.displayName.isNotEmpty
                                ? profile.displayName[0].toUpperCase()
                                : 'N',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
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
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: profile.displayName);
    final areaController = TextEditingController(text: profile.neighborhood);
    final bioController = TextEditingController(text: profile.bio);
    final selectedSkills = Set<String>.from(profile.skills);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit neighbor profile',
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nameController,
                    validator: Validators.validateDisplayName,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: areaController,
                    validator: Validators.validateNeighborhood,
                    decoration: const InputDecoration(
                      labelText: 'Neighborhood',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: bioController,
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
                      final selected = selectedSkills.contains(skill);
                      return FilterChip(
                        label: Text(skill, style: const TextStyle(fontSize: 12)),
                        selected: selected,
                        onSelected: (value) {
                          setSheetState(() {
                            if (value) {
                              selectedSkills.add(skill);
                            } else {
                              selectedSkills.remove(skill);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await controller.updateProfile(
                        profile.copyWith(
                          displayName: nameController.text.trim(),
                          neighborhood: areaController.text.trim(),
                          bio: bioController.text.trim(),
                          skills: selectedSkills.toList(),
                        ),
                      );
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile saved locally.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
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
