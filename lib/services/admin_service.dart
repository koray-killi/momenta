import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminService {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _adminPassword = "MoMentAdmin190357";
  
  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;

  bool verifyPassword(String password) {
    _isAdmin = password == _adminPassword;
    return _isAdmin;
  }

  void logout() {
    _isAdmin = false;
  }

  // Delete any post
  Future<void> deletePost(String postId) async {
    if (!_isAdmin) throw Exception('Unauthorized');
    
    await _firestore.collection('posts').doc(postId).delete();
    debugPrint('Admin deleted post: $postId');
  }

  // Give badge to user
  Future<void> giveBadge(String userId, String badgeName, String badgeIcon) async {
    if (!_isAdmin) throw Exception('Unauthorized');
    
    await _firestore.collection('users').doc(userId).update({
      'customBadge': badgeName,
      'customBadgeIcon': badgeIcon,
    });
    debugPrint('Admin gave badge "$badgeName" to user: $userId');
  }

  // Remove badge from user
  Future<void> removeBadge(String userId) async {
    if (!_isAdmin) throw Exception('Unauthorized');
    
    await _firestore.collection('users').doc(userId).update({
      'customBadge': FieldValue.delete(),
      'customBadgeIcon': FieldValue.delete(),
    });
    debugPrint('Admin removed badge from user: $userId');
  }

  // Get all users
  Stream<QuerySnapshot> getAllUsers() {
    if (!_isAdmin) throw Exception('Unauthorized');
    return _firestore.collection('users').limit(100).snapshots();
  }

  // Ban user
  Future<void> banUser(String userId, String reason) async {
    if (!_isAdmin) throw Exception('Unauthorized');
    
    await _firestore.collection('users').doc(userId).update({
      'isBanned': true,
      'banReason': reason,
      'bannedAt': FieldValue.serverTimestamp(),
    });
    debugPrint('Admin banned user: $userId for: $reason');
  }

  // Unban user
  Future<void> unbanUser(String userId) async {
    if (!_isAdmin) throw Exception('Unauthorized');
    
    await _firestore.collection('users').doc(userId).update({
      'isBanned': false,
      'banReason': FieldValue.delete(),
      'bannedAt': FieldValue.delete(),
    });
    debugPrint('Admin unbanned user: $userId');
  }

  // Get all posts
  Stream<QuerySnapshot> getAllPosts() {
    if (!_isAdmin) throw Exception('Unauthorized');
    return _firestore.collection('posts').limit(100).snapshots();
  }
}
