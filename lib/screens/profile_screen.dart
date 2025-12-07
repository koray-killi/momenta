import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../l10n/app_localizations.dart';
import '../widgets/christmas_decoration.dart';
import '../providers/auth_provider.dart';
import '../providers/user_profile_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/christmas_decorative_widgets.dart';
import '../widgets/christmas_appbar_decoration.dart';
import '../services/achievement_service.dart';
import '../widgets/user_avatar.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';
import 'achievements_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
    
    final scaffold = Scaffold(
      backgroundColor: isChristmas ? Colors.transparent : null,
      appBar: isChristmas
          ? PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: ChristmasAppBarDecoration(
                appBar: AppBar(
                  title: Text(l10n.profile),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(l10n.signOut),
                            content: Text(l10n.signOutConfirm),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(l10n.cancel),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  
                                  // Clear all user data
                                  final habitProvider = Provider.of<HabitProvider>(context, listen: false);
                                  habitProvider.clearHabits();
                                  
                                  await authProvider.signOut();
                                  
                                  if (context.mounted) {
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                                      (route) => false,
                                    );
                                  }
                                },
                                child: Text(l10n.signOut),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            )
          : AppBar(
              title: Text(l10n.profile),
              actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              
              showDialog(
                context: context,
                builder: (context) {
                  final l10n = AppLocalizations.of(context)!;
                  return AlertDialog(
                    title: Text(l10n.signOut),
                    content: Text(l10n.signOutConfirm),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          
                          // Clear all user data
                          final habitProvider = Provider.of<HabitProvider>(context, listen: false);
                          habitProvider.clearHabits();
                          
                          await authProvider.signOut();
                          
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (route) => false,
                            );
                          }
                        },
                        child: Text(l10n.signOut),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Consumer2<UserProfileProvider, HabitProvider>(
        builder: (context, profileProvider, habitProvider, child) {
          final profile = profileProvider.profile;
          
          if (profile == null) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // Sync total moments from habit provider
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final totalMoments = habitProvider.getTotalMoments();
            if (totalMoments != profile.totalMoments) {
              profileProvider.updateTotalMoments(totalMoments);
            }
          });
          
          final age = _calculateAge(profile.birthdate);
          
          return SingleChildScrollView(
            child: Column(
              children: [
                // Banner
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Banner Image
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: profile.bannerUrl == null || profile.bannerUrl!.isEmpty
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
                      child: profile.bannerUrl != null && profile.bannerUrl!.isNotEmpty
                          ? (profile.bannerUrl!.startsWith('data:image')
                              ? Image.memory(
                                  base64Decode(profile.bannerUrl!.split(',')[1]),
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
                              : Image.network(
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
                                ))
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
                            photoUrl: profile.profilePhotoUrl,
                            userName: profile.nickname.isEmpty ? 'User' : profile.nickname,
                            radius: 50,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 60),
                
                // Nickname with Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      profile.nickname.isEmpty ? l10n.enterNickname : profile.nickname,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (profile.customBadge != null) ...[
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
                              profile.customBadgeIcon ?? '⭐',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              profile.customBadge!,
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
                
                // Age
                Text(
                  '${l10n.age}: $age',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                
                // Bio
                if (profile.bio.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      profile.bio,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 24),
                
                // Achievements Section
                ...[
                  FutureBuilder(
                    future: AchievementService().getUserAchievements(profile.id),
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
                                  '🏆 ${l10n.badges} (${achievements.length})',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const AchievementsScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(l10n.all),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          achievements.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                  child: Text(
                                    l10n.noBadgesYet,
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
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Stats Card
                Builder(
                  builder: (context) {
                    final settingsProvider = Provider.of<SettingsProvider>(context);
                    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                    
                    final statsCard = Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.secondary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              size: 48,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${profile.totalMoments}',
                              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.moments,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                    
                    return isChristmas
                        ? ChristmasCard(child: statsCard)
                        : statsCard;
                  },
                ),
                
                const SizedBox(height: 40),
                
                // Additional Info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _InfoTile(
                        icon: Icons.emoji_events,
                        title: l10n.totalHabits,
                        value: habitProvider.habits.length.toString(),
                        context: context,
                      ),
                      const SizedBox(height: 12),
                      _InfoTile(
                        icon: Icons.local_fire_department,
                        title: 'Longest Streak',
                        value: _getLongestStreak(habitProvider).toString(),
                        context: context,
                      ),
                      const SizedBox(height: 12),
                      _InfoTile(
                        icon: Icons.calendar_today,
                        title: l10n.memberSince,
                        value: _formatDate(profile.createdAt),
                        context: context,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
    
    if (isChristmas) {
      return Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ChristmasDecoration(child: scaffold),
      );
    }
    return scaffold;
  }
  
  int _calculateAge(DateTime birthdate) {
    final now = DateTime.now();
    int age = now.year - birthdate.year;
    if (now.month < birthdate.month || 
        (now.month == birthdate.month && now.day < birthdate.day)) {
      age--;
    }
    return age;
  }
  
  int _getLongestStreak(HabitProvider habitProvider) {
    if (habitProvider.habits.isEmpty) return 0;
    
    return habitProvider.habits
        .map((habit) => habit.currentStreak)
        .reduce((a, b) => a > b ? a : b);
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final BuildContext context;
  
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.context,
  });
  
  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
    
    final infoTile = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    
    return isChristmas
        ? ChristmasCard(child: infoTile)
        : infoTile;
  }
}
