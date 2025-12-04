class Habit {
  final String id;
  final String userId;
  final String name;
  final List<String> categories;
  final String goalDescription;
  final String checkFrequency; // 'daily', 'weekly', 'monthly'
  final bool reminderEnabled;
  final bool aiMessagesEnabled;
  final int priority; // 1-5
  final String? targetTime;
  final String? iconPath;
  final int currentStreak;
  final int totalPoints;
  final DateTime createdAt;
  final DateTime? lastCompletedAt;

  Habit({
    required this.id,
    required this.userId,
    required this.name,
    required this.categories,
    required this.goalDescription,
    required this.checkFrequency,
    this.reminderEnabled = false,
    this.aiMessagesEnabled = false,
    this.priority = 3,
    this.targetTime,
    this.iconPath,
    this.currentStreak = 0,
    this.totalPoints = 0,
    required this.createdAt,
    this.lastCompletedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'categories': categories,
      'goalDescription': goalDescription,
      'checkFrequency': checkFrequency,
      'reminderEnabled': reminderEnabled,
      'aiMessagesEnabled': aiMessagesEnabled,
      'priority': priority,
      'targetTime': targetTime,
      'iconPath': iconPath,
      'currentStreak': currentStreak,
      'totalPoints': totalPoints,
      'createdAt': createdAt.toIso8601String(),
      'lastCompletedAt': lastCompletedAt?.toIso8601String(),
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      categories: List<String>.from(map['categories'] ?? []),
      goalDescription: map['goalDescription'] ?? '',
      checkFrequency: map['checkFrequency'] ?? 'daily',
      reminderEnabled: map['reminderEnabled'] ?? false,
      aiMessagesEnabled: map['aiMessagesEnabled'] ?? false,
      priority: map['priority'] ?? 3,
      targetTime: map['targetTime'],
      iconPath: map['iconPath'],
      currentStreak: map['currentStreak'] ?? 0,
      totalPoints: map['totalPoints'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
      lastCompletedAt: map['lastCompletedAt'] != null 
          ? DateTime.parse(map['lastCompletedAt']) 
          : null,
    );
  }

  Habit copyWith({
    String? id,
    String? userId,
    String? name,
    List<String>? categories,
    String? goalDescription,
    String? checkFrequency,
    bool? reminderEnabled,
    bool? aiMessagesEnabled,
    int? priority,
    String? targetTime,
    String? iconPath,
    int? currentStreak,
    int? totalPoints,
    DateTime? createdAt,
    DateTime? lastCompletedAt,
  }) {
    return Habit(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      categories: categories ?? this.categories,
      goalDescription: goalDescription ?? this.goalDescription,
      checkFrequency: checkFrequency ?? this.checkFrequency,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      aiMessagesEnabled: aiMessagesEnabled ?? this.aiMessagesEnabled,
      priority: priority ?? this.priority,
      targetTime: targetTime ?? this.targetTime,
      iconPath: iconPath ?? this.iconPath,
      currentStreak: currentStreak ?? this.currentStreak,
      totalPoints: totalPoints ?? this.totalPoints,
      createdAt: createdAt ?? this.createdAt,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
    );
  }
}
