import '../l10n/app_localizations.dart';

enum AchievementType {
  // Streak achievements
  streak7('🔥', 7),
  streak30('💪', 30),
  streak100('🏆', 100),
  streak365('👑', 365),
  
  // Point achievements
  points100('⭐', 100),
  points500('🌟', 500),
  points1000('💎', 1000),
  points5000('👑', 5000),
  
  // Habit achievements
  habits5('📝', 5),
  habits10('📝📝', 10),
  habits25('📚', 25),
  
  // Social achievements
  posts10('📸', 10),
  posts50('🦋', 50),
  likes100('❤️', 100),
  comments50('💬', 50),
  
  // Special achievements
  earlyBird('🌅', 30),
  nightOwl('🌙', 30),
  weekendWarrior('⚔️', 4),
  perfectWeek('💯', 1);

  final String emoji;
  final int requirement;

  const AchievementType(this.emoji, this.requirement);
  
  String getTitle(AppLocalizations l10n) {
    switch (this) {
      case AchievementType.streak7: return l10n.streak7Title;
      case AchievementType.streak30: return l10n.streak30Title;
      case AchievementType.streak100: return l10n.streak100Title;
      case AchievementType.streak365: return l10n.streak365Title;
      case AchievementType.points100: return l10n.points100Title;
      case AchievementType.points500: return l10n.points500Title;
      case AchievementType.points1000: return l10n.points1000Title;
      case AchievementType.points5000: return l10n.points5000Title;
      case AchievementType.habits5: return l10n.habits5Title;
      case AchievementType.habits10: return l10n.habits10Title;
      case AchievementType.habits25: return l10n.habits25Title;
      case AchievementType.posts10: return l10n.posts10Title;
      case AchievementType.posts50: return l10n.posts50Title;
      case AchievementType.likes100: return l10n.likes100Title;
      case AchievementType.comments50: return l10n.comments50Title;
      case AchievementType.earlyBird: return l10n.earlyBirdTitle;
      case AchievementType.nightOwl: return l10n.nightOwlTitle;
      case AchievementType.weekendWarrior: return l10n.weekendWarriorTitle;
      case AchievementType.perfectWeek: return l10n.perfectWeekTitle;
    }
  }
  
  String getDescription(AppLocalizations l10n) {
    switch (this) {
      case AchievementType.streak7: return l10n.streak7Desc;
      case AchievementType.streak30: return l10n.streak30Desc;
      case AchievementType.streak100: return l10n.streak100Desc;
      case AchievementType.streak365: return l10n.streak365Desc;
      case AchievementType.points100: return l10n.points100Desc;
      case AchievementType.points500: return l10n.points500Desc;
      case AchievementType.points1000: return l10n.points1000Desc;
      case AchievementType.points5000: return l10n.points5000Desc;
      case AchievementType.habits5: return l10n.habits5Desc;
      case AchievementType.habits10: return l10n.habits10Desc;
      case AchievementType.habits25: return l10n.habits25Desc;
      case AchievementType.posts10: return l10n.posts10Desc;
      case AchievementType.posts50: return l10n.posts50Desc;
      case AchievementType.likes100: return l10n.likes100Desc;
      case AchievementType.comments50: return l10n.comments50Desc;
      case AchievementType.earlyBird: return l10n.earlyBirdDesc;
      case AchievementType.nightOwl: return l10n.nightOwlDesc;
      case AchievementType.weekendWarrior: return l10n.weekendWarriorDesc;
      case AchievementType.perfectWeek: return l10n.perfectWeekDesc;
    }
  }
}

class Achievement {
  final String id;
  final String userId;
  final AchievementType type;
  final DateTime unlockedAt;
  final int progress;

  Achievement({
    required this.id,
    required this.userId,
    required this.type,
    required this.unlockedAt,
    required this.progress,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'unlockedAt': unlockedAt.toIso8601String(),
      'progress': progress,
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'],
      userId: map['userId'],
      type: AchievementType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AchievementType.points100,
      ),
      unlockedAt: DateTime.parse(map['unlockedAt']),
      progress: map['progress'] ?? 0,
    );
  }

  bool get isUnlocked => progress >= type.requirement;
}
