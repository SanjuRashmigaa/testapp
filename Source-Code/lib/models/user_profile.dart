class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.neighborhood,
    required this.bio,
    required this.skills,
    this.avatarPresetId = 'initials',
    this.photoUrl,
  });

  final String id;
  final String displayName;
  final String neighborhood;
  final String bio;
  final List<String> skills;
  final String avatarPresetId;
  final String? photoUrl;

  static const UserProfile defaultProfile = UserProfile(
    id: 'local-user',
    displayName: 'Sanju Neighbor',
    neighborhood: 'Greenview Heights',
    bio: 'Happy to lend a hand with errands, tutoring, and tech help on weekends.',
    skills: ['Groceries & Errands', 'Tutoring & Mentoring', 'Tech Help'],
    avatarPresetId: 'initials',
  );

  UserProfile copyWith({
    String? displayName,
    String? neighborhood,
    String? bio,
    List<String>? skills,
    String? avatarPresetId,
    String? photoUrl,
    bool clearPhotoUrl = false,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      neighborhood: neighborhood ?? this.neighborhood,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      avatarPresetId: avatarPresetId ?? this.avatarPresetId,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'neighborhood': neighborhood,
        'bio': bio,
        'skills': skills,
        'avatarPresetId': avatarPresetId,
        if (photoUrl != null && photoUrl!.isNotEmpty) 'photoUrl': photoUrl,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    final parsedSkills = rawSkills is List
        ? rawSkills
            .whereType<String>()
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList()
        : defaultProfile.skills;

    final rawPreset = (json['avatarPresetId'] as String?)?.trim();
    final rawPhoto = (json['photoUrl'] as String?)?.trim();

    return UserProfile(
      id: (json['id'] as String?)?.trim().isNotEmpty == true
          ? (json['id'] as String).trim()
          : defaultProfile.id,
      displayName: (json['displayName'] as String?)?.trim().isNotEmpty == true
          ? (json['displayName'] as String).trim()
          : defaultProfile.displayName,
      neighborhood: (json['neighborhood'] as String?)?.trim().isNotEmpty == true
          ? (json['neighborhood'] as String).trim()
          : defaultProfile.neighborhood,
      bio: (json['bio'] as String?)?.trim() ?? defaultProfile.bio,
      skills: parsedSkills,
      avatarPresetId:
          rawPreset != null && rawPreset.isNotEmpty ? rawPreset : 'initials',
      photoUrl: rawPhoto != null && rawPhoto.isNotEmpty ? rawPhoto : null,
    );
  }
}
