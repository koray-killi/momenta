import 'package:flutter/material.dart';
import 'dart:io';

class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String userName;
  final double radius;

  const UserAvatar({
    super.key,
    required this.photoUrl,
    required this.userName,
    this.radius = 20,
  });

  Color _getAvatarColor(String name) {
    // Generate consistent color based on username
    final colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.lightBlue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.lightGreen,
      Colors.lime,
      Colors.amber,
      Colors.orange,
      Colors.deepOrange,
      Colors.brown,
    ];
    
    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash = name.codeUnitAt(i) + ((hash << 5) - hash);
    }
    
    return colors[hash.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : '?';
    final avatarColor = _getAvatarColor(userName);

    return CircleAvatar(
      radius: radius,
      backgroundColor: avatarColor,
      backgroundImage: hasPhoto
          ? (photoUrl!.startsWith('http')
              ? NetworkImage(photoUrl!)
              : FileImage(File(photoUrl!)) as ImageProvider)
          : null,
      child: !hasPhoto
          ? Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontSize: radius * 0.7,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}
