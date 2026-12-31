import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class AvatarPreset {
  const AvatarPreset({
    required this.id,
    required this.label,
    required this.icon,
    required this.colors,
  });

  final String id;
  final String label;
  final IconData icon;
  final List<Color> colors;

  static const List<AvatarPreset> all = [
    AvatarPreset(
      id: 'initials',
      label: 'Initials',
      icon: Icons.person_rounded,
      colors: [Color(0xFFDBEAFE), Color(0xFFEFF6FF)],
    ),
    AvatarPreset(
      id: 'helper',
      label: 'Helper',
      icon: Icons.volunteer_activism_rounded,
      colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
    ),
    AvatarPreset(
      id: 'community',
      label: 'Community',
      icon: Icons.groups_rounded,
      colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
    ),
    AvatarPreset(
      id: 'star',
      label: 'Star',
      icon: Icons.star_rounded,
      colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
    ),
    AvatarPreset(
      id: 'shield',
      label: 'Guardian',
      icon: Icons.shield_rounded,
      colors: [Color(0xFF334155), Color(0xFF64748B)],
    ),
    AvatarPreset(
      id: 'home',
      label: 'Neighbor',
      icon: Icons.home_rounded,
      colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
    ),
  ];

  static AvatarPreset byId(String id) {
    return all.firstWhere(
      (preset) => preset.id == id,
      orElse: () => all.first,
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.profile,
    this.radius = 28,
    this.showBorder = true,
    this.onEditTap,
  });

  final UserProfile profile;
  final double radius;
  final bool showBorder;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final preset = AvatarPreset.byId(profile.avatarPresetId);
    final hasPhoto = profile.photoUrl != null &&
        (profile.photoUrl!.startsWith('https://') ||
            profile.photoUrl!.startsWith('http://'));
    final initial = profile.displayName.trim().isNotEmpty
        ? profile.displayName.trim()[0].toUpperCase()
        : 'N';

    Widget fallbackContent() {
      if (preset.id == 'initials') {
        return Text(
          initial,
          style: TextStyle(
            fontSize: radius * 0.82,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryBlue,
          ),
        );
      }
      return Icon(
        preset.icon,
        size: radius * 0.96,
        color: Colors.white,
      );
    }

    final avatarCore = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: preset.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: showBorder ? Border.all(color: Colors.white, width: 3) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasPhoto
          ? Image.network(
              profile.photoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Center(child: fallbackContent()),
            )
          : Center(child: fallbackContent()),
    );

    if (onEditTap == null) {
      return avatarCore;
    }

    return GestureDetector(
      onTap: onEditTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatarCore,
          Positioned(
            right: -2,
            bottom: -2,
            child: Tooltip(
              message: 'Change profile picture',
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderGrey),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F0F172A),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 14,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
