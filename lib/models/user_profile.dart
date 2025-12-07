class UserProfile {
  final String id;
  final String nickname;
  final DateTime birthdate;
  final int totalMoments;
  final String? profilePhotoUrl;
  final String? bannerUrl;
  final String bio;
  final List<String> unlockedAchievements;
  final DateTime createdAt;
  final String? customBadge;
  final String? customBadgeIcon;
  final bool isBanned;
  final String? banReason;

  UserProfile({
    required this.id,
    required this.nickname,
    required this.birthdate,
    this.totalMoments = 0,
    this.profilePhotoUrl,
    this.bannerUrl,
    this.bio = '',
    this.unlockedAchievements = const [],
    required this.createdAt,
    this.customBadge,
    this.customBadgeIcon,
    this.isBanned = false,
    this.banReason,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - birthdate.year;
    if (now.month < birthdate.month || 
        (now.month == birthdate.month && now.day < birthdate.day)) {
      age--;
    }
    return age;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nickname': nickname,
      'birthdate': birthdate.toIso8601String(),
      'totalMoments': totalMoments,
      'profilePhotoUrl': profilePhotoUrl,
      'bannerUrl': bannerUrl,
      'bio': bio,
      'unlockedAchievements': unlockedAchievements,
      'createdAt': createdAt.toIso8601String(),
      'customBadge': customBadge,
      'customBadgeIcon': customBadgeIcon,
      'isBanned': isBanned,
      'banReason': banReason,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] ?? '',
      nickname: map['nickname'] ?? '',
      birthdate: DateTime.parse(map['birthdate']),
      totalMoments: map['totalMoments'] ?? 0,
      profilePhotoUrl: map['profilePhotoUrl'],
      bannerUrl: map['bannerUrl'],
      bio: map['bio'] ?? '',
      unlockedAchievements: List<String>.from(map['unlockedAchievements'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      customBadge: map['customBadge'],
      customBadgeIcon: map['customBadgeIcon'],
      isBanned: map['isBanned'] ?? false,
      banReason: map['banReason'],
    );
  }

  UserProfile copyWith({
    String? id,
    String? nickname,
    DateTime? birthdate,
    int? totalMoments,
    String? profilePhotoUrl,
    String? bannerUrl,
    String? bio,
    List<String>? unlockedAchievements,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      birthdate: birthdate ?? this.birthdate,
      totalMoments: totalMoments ?? this.totalMoments,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      bio: bio ?? this.bio,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
