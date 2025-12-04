import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/post.dart';
import '../models/comment.dart';
import '../models/user_profile.dart';

class PostProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Load all posts from Firestore
  Future<void> loadPosts() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final snapshot = await _firestore
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .get();
      
      _posts = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Post.fromMap(data);
      }).toList();
      
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      if (kDebugMode) {
        print('Error loading posts: $e');
      }
    }
  }
  
  // Create a new post
  Future<void> createPost({
    required String content,
    String? imageUrl,
    String? habitTitle,
    int habitStreak = 0,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _errorMessage = 'You must be logged in to create a post';
        notifyListeners();
        if (kDebugMode) {
          print('ERROR: User not logged in');
        }
        throw Exception('User not logged in');
      }
      
      // Get user profile data from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString('user_profile_${user.uid}');
      
      String nickname = user.displayName ?? 'Anonymous';
      String photoUrl = user.photoURL ?? '';
      
      if (profileJson != null) {
        final profile = UserProfile.fromMap(json.decode(profileJson));
        nickname = profile.nickname.isNotEmpty ? profile.nickname : nickname;
        photoUrl = profile.profilePhotoUrl ?? photoUrl;
      }
      
      if (kDebugMode) {
        print('Creating post for user: ${user.uid} ($nickname)');
        print('Habit: $habitTitle (Streak: $habitStreak)');
      }
      
      final post = Post(
        id: '', // Firestore will generate
        userId: user.uid,
        userNickname: nickname,
        userPhotoUrl: photoUrl,
        content: content,
        imageUrl: imageUrl,
        habitTitle: habitTitle,
        habitStreak: habitStreak,
        likes: [],
        commentCount: 0,
        createdAt: DateTime.now(),
      );
      
      if (kDebugMode) {
        print('Post data: ${post.toMap()}');
      }
      
      final docRef = await _firestore.collection('posts').add(post.toMap());
      
      if (kDebugMode) {
        print('Post created successfully with ID: ${docRef.id}');
      }
      
      await loadPosts(); // Reload posts
      
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      if (kDebugMode) {
        print('Error creating post: $e');
        print('Error type: ${e.runtimeType}');
      }
      rethrow; // Re-throw to show error in UI
    }
  }
  
  // Delete a post
  Future<void> deletePost(String postId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      final postDoc = await _firestore.collection('posts').doc(postId).get();
      if (postDoc.exists && postDoc.data()?['userId'] == user.uid) {
        // Delete all comments first
        final comments = await _firestore
            .collection('posts')
            .doc(postId)
            .collection('comments')
            .get();
        
        for (var comment in comments.docs) {
          await comment.reference.delete();
        }
        
        // Delete the post
        await _firestore.collection('posts').doc(postId).delete();
        await loadPosts();
        
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      if (kDebugMode) {
        print('Error deleting post: $e');
      }
    }
  }
  
  // Toggle like on a post
  Future<void> toggleLike(String postId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      final postRef = _firestore.collection('posts').doc(postId);
      final postDoc = await postRef.get();
      
      if (postDoc.exists) {
        final data = postDoc.data()!;
        final likes = List<String>.from(data['likes'] ?? []);
        
        if (likes.contains(user.uid)) {
          likes.remove(user.uid);
        } else {
          likes.add(user.uid);
        }
        
        await postRef.update({'likes': likes});
        
        // Update local state
        final index = _posts.indexWhere((p) => p.id == postId);
        if (index != -1) {
          _posts[index] = _posts[index].copyWith(likes: likes);
          notifyListeners();
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      if (kDebugMode) {
        print('Error toggling like: $e');
      }
    }
  }
  
  // Add a comment to a post
  Future<void> addComment(String postId, String content) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      // Get user profile data
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString('user_profile_${user.uid}');
      
      String nickname = user.displayName ?? 'Anonymous';
      String photoUrl = user.photoURL ?? '';
      
      if (profileJson != null) {
        final profile = UserProfile.fromMap(json.decode(profileJson));
        nickname = profile.nickname.isNotEmpty ? profile.nickname : nickname;
        photoUrl = profile.profilePhotoUrl ?? photoUrl;
      }
      
      final comment = Comment(
        id: '', // Firestore will generate
        postId: postId,
        userId: user.uid,
        userNickname: nickname,
        userPhotoUrl: photoUrl,
        content: content,
        createdAt: DateTime.now(),
      );
      
      await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .add(comment.toMap());
      
      // Update comment count
      final postRef = _firestore.collection('posts').doc(postId);
      final postDoc = await postRef.get();
      if (postDoc.exists) {
        final currentCount = postDoc.data()?['commentCount'] ?? 0;
        await postRef.update({'commentCount': currentCount + 1});
      }
      
      await loadPosts();
      
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      if (kDebugMode) {
        print('Error adding comment: $e');
      }
    }
  }
  
  // Load comments for a post
  Future<List<Comment>> loadComments(String postId) async {
    try {
      final snapshot = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .orderBy('createdAt', descending: false)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Comment.fromMap(data);
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading comments: $e');
      }
      return [];
    }
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
