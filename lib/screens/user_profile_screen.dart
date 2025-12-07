import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../widgets/user_avatar.dart';
import '../models/user_profile.dart';
import '../services/achievement_service.dart';
import '../providers/settings_provider.dart';
import '../widgets/christmas_decorative_widgets.dart';

class UserProfileScreen extends StatelessWidget {
  final String userId;
  final String userNickname;
  final String? userPhotoUrl;

  const UserProfileScreen({
    super.key,
    required this.userId,
    required this.userNickname,
    this.userPhotoUrl,
  });

  Future<UserProfile?> _loadUserProfile(String userId) async {
    try {
      // First try SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final profileJson = prefs.getString('user_profile_$userId');
      
      if (profileJson != null) {
        return UserProfile.fromMap(json.decode(profileJson));
      }
      
      // If not found in SharedPreferences, try Firestore
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }
    } catch (e) {
      // Ignore errors
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(userNickname),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('posts')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final postCount = snapshot.data?.docs.length ?? 0;
          final posts = snapshot.data?.docs ?? [];

          if (kDebugMode) {
            print('UserProfileScreen: Querying userId=$userId');
            print('UserProfileScreen: Found $postCount posts');
            if (posts.isNotEmpty) {
              final firstPost = posts.first.data() as Map<String, dynamic>;
              print('UserProfileScreen: First post userId=${firstPost['userId']}');
            }
          }

          // Calculate total likes from all posts
          int totalLikes = 0;
          for (var doc in posts) {
            final data = doc.data() as Map<String, dynamic>;
            final likesList = data['likes'] as List? ?? [];
            totalLikes += likesList.length;
          }

          // Get registration date from first post
          DateTime? registrationDate;
          if (posts.isNotEmpty) {
            final oldestPost = posts.last;
            final data = oldestPost.data() as Map<String, dynamic>;
            registrationDate = (data['createdAt'] as Timestamp?)?.toDate();
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Banner with Profile Photo
                FutureBuilder<UserProfile?>(
                  future: _loadUserProfile(userId),
                  builder: (context, profileSnapshot) {
                    final profile = profileSnapshot.data;
                    
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Banner
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: profile?.bannerUrl == null || profile!.bannerUrl!.isEmpty
                                ? LinearGradient(
                                    colors: [
                                      Theme.of(context).colorScheme.primary,
                                      Theme.of(context).colorScheme.secondary,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                          ),
                          child: profile?.bannerUrl != null && profile!.bannerUrl!.isNotEmpty
                              ? Image.network(
                                  profile.bannerUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Theme.of(context).colorScheme.primary,
                                            Theme.of(context).colorScheme.secondary,
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : null,
                        ),
                        
                        // Profile Photo (centered, overlapping)
                        Positioned(
                          bottom: -50,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).scaffoldBackgroundColor,
                                  width: 4,
                                ),
                              ),
                              child: UserAvatar(
                                photoUrl: userPhotoUrl,
                                userName: userNickname,
                                radius: 50,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                
                const SizedBox(height: 60),
                
                // User Profile Info
                FutureBuilder<UserProfile?>(
                  future: _loadUserProfile(userId),
                  builder: (context, profileSnapshot) {
                    if (profileSnapshot.hasData && profileSnapshot.data != null) {
                      final userProfile = profileSnapshot.data!;
                      return Column(
                        children: [
                          // Username with Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                userNickname,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (userProfile.customBadge != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.orange.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        userProfile.customBadgeIcon ?? '⭐',
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        userProfile.customBadge!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Registration date
                          Text(
                            'Üyelik: ${userProfile.createdAt.day}/${userProfile.createdAt.month}/${userProfile.createdAt.year}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                          
                          // Bio
                          if (userProfile.bio.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 48),
                              child: Text(
                                userProfile.bio,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    } else if (registrationDate != null) {
                      // Fallback to post date if profile not found
                      return Text(
                        'Üyelik: ${registrationDate.day}/${registrationDate.month}/${registrationDate.year}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                
                const SizedBox(height: 24),
                
                // Achievements Section
                FutureBuilder(
                  future: AchievementService().getUserAchievements(userId),
                  builder: (context, snapshot) {
                    final achievements = snapshot.data ?? [];
                    
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '🏆 Rozetler (${achievements.length})',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        achievements.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                child: Text(
                                  'Henüz rozet kazanmamış.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : SizedBox(
                                height: 80,
                                child: ListView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: achievements.length > 5 
                                      ? 5 
                                      : achievements.length,
                                  itemBuilder: (context, index) {
                                    final achievement = achievements[index];
                                    return Container(
                                      width: 70,
                                      margin: const EdgeInsets.only(right: 12),
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                colors: [
                                                  Theme.of(context).colorScheme.primary,
                                                  Theme.of(context).colorScheme.secondary,
                                                ],
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                achievement.type.emoji,
                                                style: const TextStyle(fontSize: 24),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                        const SizedBox(height: 24),
                      ],
                    );
                  },
                ),
                
                // Stats Cards
                Consumer<SettingsProvider>(
                  builder: (context, settingsProvider, _) {
                    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                    
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: isChristmas
                                ? ChristmasCard(
                                    child: _StatCard(
                                      icon: Icons.article,
                                      title: 'Gönderi',
                                      value: postCount.toString(),
                                      color: Colors.blue,
                                    ),
                                  )
                                : _StatCard(
                                    icon: Icons.article,
                                    title: 'Gönderi',
                                    value: postCount.toString(),
                                    color: Colors.blue,
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: isChristmas
                                ? ChristmasCard(
                                    child: _StatCard(
                                      icon: Icons.favorite,
                                      title: 'Beğeni',
                                      value: totalLikes.toString(),
                                      color: Colors.red,
                                    ),
                                  )
                                : _StatCard(
                                    icon: Icons.favorite,
                                    title: 'Beğeni',
                                    value: totalLikes.toString(),
                                    color: Colors.red,
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 40),
                
                // Recent Posts Section
                if (posts.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Son Gönderiler',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Consumer<SettingsProvider>(
                    builder: (context, settingsProvider, _) {
                      final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                      
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: posts.length > 5 ? 5 : posts.length,
                        itemBuilder: (context, index) {
                          final postDoc = posts[index];
                          final postData = postDoc.data() as Map<String, dynamic>;
                          final content = postData['content'] ?? '';
                          final createdAt = (postData['createdAt'] as Timestamp?)?.toDate();
                          final likes = (postData['likes'] as List?)?.length ?? 0;
                          final comments = postData['commentCount'] ?? 0;
                          
                          final postContent = Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                content,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.favorite, size: 16, color: Colors.red),
                                  const SizedBox(width: 4),
                                  Text('$likes', style: const TextStyle(fontSize: 12)),
                                  const SizedBox(width: 16),
                                  Icon(Icons.comment, size: 16, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text('$comments', style: const TextStyle(fontSize: 12)),
                                  const Spacer(),
                                  if (createdAt != null)
                                    Text(
                                      '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                          
                          if (isChristmas) {
                            return ChristmasCard(
                              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                              child: postContent,
                            );
                          }
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                            child: postContent,
                          );
                        },
                      );
                    },
                  ),
                ],
                
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
