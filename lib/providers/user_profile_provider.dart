import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import '../models/user_profile.dart';

class UserProfileProvider extends ChangeNotifier {
  UserProfile? _profile;
  
  UserProfile? get profile => _profile;
  
  String? _currentUserId;
  
  UserProfileProvider() {
    // Profile will be loaded when user signs in
  }
  
  Future<void> loadProfile(String? userId) async {
    if (userId == null) {
      _profile = null;
      _currentUserId = null;
      notifyListeners();
      return;
    }
    
    _currentUserId = userId;
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString('user_profile_$userId');
    
    if (profileJson != null) {
      _profile = UserProfile.fromMap(json.decode(profileJson));
    } else {
      // Create default profile for this user
      _profile = UserProfile(
        id: userId,
        nickname: '',
        birthdate: DateTime.now().subtract(const Duration(days: 365 * 20)),
        totalMoments: 0,
        createdAt: DateTime.now(),
      );
      await saveProfile();
    }
    notifyListeners();
  }
  
  Future<void> syncFromFirebaseUser(User? user) async {
    if (user == null) {
      await loadProfile(null);
      return;
    }
    
    // Load profile for this user
    await loadProfile(user.uid);
    
    // Get Google account info
    final displayName = user.displayName ?? '';
    
    // If this is a new user (empty nickname), set Google name as default
    if (_profile != null && _profile!.nickname.isEmpty && displayName.isNotEmpty) {
      _profile = UserProfile(
        id: user.uid,
        nickname: displayName,
        birthdate: _profile!.birthdate,
        totalMoments: _profile!.totalMoments,
        profilePhotoUrl: '', // Don't use Google photo by default, let avatar show
        bio: _profile!.bio,
        createdAt: _profile!.createdAt,
      );
      
      await saveProfile();
      notifyListeners();
    }
  }
  
  Future<void> saveProfile() async {
    if (_profile == null || _currentUserId == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile_$_currentUserId', json.encode(_profile!.toMap()));
  }
  
  Future<void> updateProfile({
    String? nickname,
    DateTime? birthdate,
    String? profilePhotoUrl,
    String? bio,
  }) async {
    if (_profile == null) return;
    
    _profile = UserProfile(
      id: _profile!.id,
      nickname: nickname ?? _profile!.nickname,
      birthdate: birthdate ?? _profile!.birthdate,
      totalMoments: _profile!.totalMoments,
      profilePhotoUrl: profilePhotoUrl ?? _profile!.profilePhotoUrl,
      bio: bio ?? _profile!.bio,
      createdAt: _profile!.createdAt,
    );
    
    await saveProfile();
    notifyListeners();
  }
  
  Future<void> updateTotalMoments(int moments) async {
    if (_profile == null) return;
    
    _profile = UserProfile(
      id: _profile!.id,
      nickname: _profile!.nickname,
      birthdate: _profile!.birthdate,
      totalMoments: moments,
      profilePhotoUrl: _profile!.profilePhotoUrl,
      createdAt: _profile!.createdAt,
    );
    
    await saveProfile();
    notifyListeners();
  }

  Future<String?> uploadBanner() async {
    if (_profile == null) return null;
    
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image == null) return null;
      
      // Upload to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('banners')
          .child('${_profile!.id}_${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = await storageRef.putFile(File(image.path));
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      // Update profile with new banner URL
      _profile = UserProfile(
        id: _profile!.id,
        nickname: _profile!.nickname,
        birthdate: _profile!.birthdate,
        totalMoments: _profile!.totalMoments,
        profilePhotoUrl: _profile!.profilePhotoUrl,
        bio: _profile!.bio,
        bannerUrl: downloadUrl,
        createdAt: _profile!.createdAt,
      );
      
      await saveProfile();
      notifyListeners();
      
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading banner: $e');
      return null;
    }
  }
}
