class Post {
  final String id;
  final String userId;
  final String userNickname;
  final String? userPhotoUrl;
  final String? customBadge;
  final String? customBadgeIcon;
  final String content;
  final String? imageUrl;
  final String? habitTitle; // Optional: can be related to a habit or just a general post
  final int habitStreak;
  final DateTime createdAt;
  final List<String> likes; // List of user IDs who liked
  final int commentCount;

  Post({
    required this.id,
    required this.userId,
    required this.userNickname,
    this.userPhotoUrl,
    this.customBadge,
    this.customBadgeIcon,
    required this.content,
    this.imageUrl,
    this.habitTitle,
    this.habitStreak = 0,
    required this.createdAt,
    this.likes = const [],
    this.commentCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userNickname': userNickname,
      'userPhotoUrl': userPhotoUrl,
      'customBadge': customBadge,
      'customBadgeIcon': customBadgeIcon,
      'content': content,
      'imageUrl': imageUrl,
      'habitTitle': habitTitle,
      'habitStreak': habitStreak,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
      'commentCount': commentCount,
    };
  }

  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userNickname: map['userNickname'] ?? '',
      userPhotoUrl: map['userPhotoUrl'],
      customBadge: map['customBadge'],
      customBadgeIcon: map['customBadgeIcon'],
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      habitTitle: map['habitTitle'],
      habitStreak: map['habitStreak'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
      likes: List<String>.from(map['likes'] ?? []),
      commentCount: map['commentCount'] ?? 0,
    );
  }

  Post copyWith({
    String? id,
    String? userId,
    String? userNickname,
    String? userPhotoUrl,
    String? customBadge,
    String? customBadgeIcon,
    String? content,
    String? imageUrl,
    String? habitTitle,
    int? habitStreak,
    DateTime? createdAt,
    List<String>? likes,
    int? commentCount,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userNickname: userNickname ?? this.userNickname,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      customBadge: customBadge ?? this.customBadge,
      customBadgeIcon: customBadgeIcon ?? this.customBadgeIcon,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      habitTitle: habitTitle ?? this.habitTitle,
      habitStreak: habitStreak ?? this.habitStreak,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      commentCount: commentCount ?? this.commentCount,
    );
  }
}
