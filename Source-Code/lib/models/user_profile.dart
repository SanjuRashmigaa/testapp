class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.neighborhood,
    required this.bio,
    required this.skills,
  });

  final String id;
  final String displayName;
  final String neighborhood;
  final String bio;
  final List<String> skills;

  static const UserProfile defaultProfile = UserProfile(
    id: 'local-user',
    displayName: 'Sanju Neighbor',
    neighborhood: 'Greenview Heights',
    bio: 'Happy to lend a hand with errands, tutoring, and tech help on weekends.',
    skills: ['Groceries & Errands', 'Tutoring & Mentoring', 'Tech Help'],
  );

  UserProfile copyWith({
    String? displayName,
    String? neighborhood,
    String? bio,
    List<String>? skills,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      neighborhood: neighborhood ?? this.neighborhood,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'neighborhood': neighborhood,
        'bio': bio,
        'skills': skills,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    final parsedSkills = rawSkills is List
        ? rawSkills.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
        : defaultProfile.skills;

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
    );
  }
}
