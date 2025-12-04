enum AchievementType {
  // Streak achievements
  streak7('7 Day Streak', 'Complete habit 7 days in a row', '🔥', 7),
  streak30('30 Day Streak', 'Complete habit 30 days in a row', '🔥🔥', 30),
  streak100('100 Day Streak', 'Complete habit 100 days in a row', '🔥🔥🔥', 100),
  streak365('Yearly Streak', 'Complete habit 365 days in a row', '👑', 365),
  
  // Point achievements
  points100('First 100 Points', 'Collect 100 points', '⭐', 100),
  points500('500 Points', 'Collect 500 points', '⭐⭐', 500),
  points1000('1000 Points', 'Collect 1000 points', '⭐⭐⭐', 1000),
  points5000('5000 Points Master', 'Collect 5000 points', '💎', 5000),
  
  // Habit achievements
  habits5('5 Habits', 'Create 5 different habits', '📝', 5),
  habits10('10 Habits', 'Create 10 different habits', '📝📝', 10),
  habits25('Habit Collector', 'Create 25 different habits', '📚', 25),
  
  // Social achievements
  posts10('First 10 Posts', 'Share 10 posts', '📸', 10),
  posts50('Social Butterfly', 'Share 50 posts', '🦋', 50),
  likes100('Popular', 'Get 100 likes', '❤️', 100),
  comments50('Chatty', 'Make 50 comments', '💬', 50),
  
  // Special achievements
  earlyBird('Early Bird', 'Complete 30 habits before 6 AM', '🌅', 30),
  nightOwl('Night Owl', 'Complete 30 habits after 10 PM', '🌙', 30),
  weekendWarrior('Weekend Warrior', 'Complete habits 4 weekends in a row', '⚔️', 4),
  perfectWeek('Perfect Week', 'Complete all habits in one week', '💯', 1);

  final String title;
  final String description;
  final String emoji;
  final int requirement;

  const AchievementType(this.title, this.description, this.emoji, this.requirement);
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
