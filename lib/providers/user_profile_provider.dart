import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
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
    String? bannerUrl,
    String? bio,
  }) async {
    if (_profile == null) return;
    
    debugPrint('🎨 Updating profile - Banner URL length: ${bannerUrl?.length ?? 0}');
    
    _profile = UserProfile(
      id: _profile!.id,
      nickname: nickname ?? _profile!.nickname,
      birthdate: birthdate ?? _profile!.birthdate,
      totalMoments: _profile!.totalMoments,
      profilePhotoUrl: profilePhotoUrl ?? _profile!.profilePhotoUrl,
      bannerUrl: bannerUrl ?? _profile!.bannerUrl,
      bio: bio ?? _profile!.bio,
      createdAt: _profile!.createdAt,
    );
    
    debugPrint('✅ Profile updated - Banner exists: ${_profile!.bannerUrl != null}');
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

  Future<String?> compressAndEncodeBanner(String imagePath) async {
    try {
      File imageFile = File(imagePath);
      int fileSize = await imageFile.length();
      debugPrint('Original banner size: ${fileSize / 1024} KB');

      // Compress image with adaptive quality
      final dir = await getTemporaryDirectory();
      final targetPath = '${dir.path}/compressed_banner_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      XFile? compressedFile;
      int quality = 60;
      
      while (quality >= 10) {
        compressedFile = await FlutterImageCompress.compressAndGetFile(
          imagePath,
          targetPath,
          quality: quality,
          minWidth: 800,
          minHeight: 300,
        );
        
        if (compressedFile != null) {
          final compressedSize = await File(compressedFile.path).length();
          debugPrint('Compressed banner size (quality $quality): ${compressedSize / 1024} KB');
          
          if (compressedSize < 500 * 1024) { // Target: < 500KB
            break;
          }
        }
        
        quality -= 10;
      }
      
      if (compressedFile == null) {
        debugPrint('Compression failed');
        return null;
      }
      
      // Convert to Base64
      final bytes = await File(compressedFile.path).readAsBytes();
      final base64String = base64Encode(bytes);
      final base64Image = 'data:image/jpeg;base64,$base64String';
      
      debugPrint('Final Base64 banner size: ${base64Image.length / 1024} KB');
      return base64Image;
    } catch (e) {
      debugPrint('Error compressing banner: $e');
      return null;
    }
  }
}
