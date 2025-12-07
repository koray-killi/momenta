class Comment {
  final String id;
  final String postId;
  final String userId;
  final String userNickname;
  final String? userPhotoUrl;
  final String? customBadge;
  final String? customBadgeIcon;
  final String content;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userNickname,
    this.userPhotoUrl,
    this.customBadge,
    this.customBadgeIcon,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'userNickname': userNickname,
      'userPhotoUrl': userPhotoUrl,
      'customBadge': customBadge,
      'customBadgeIcon': customBadgeIcon,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      id: map['id'] ?? '',
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      userNickname: map['userNickname'] ?? '',
      userPhotoUrl: map['userPhotoUrl'],
      customBadge: map['customBadge'],
      customBadgeIcon: map['customBadgeIcon'],
      content: map['content'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
