import 'package:flutter/material.dart';
import '../models/achievement.dart';
import '../l10n/app_localizations.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final achievements = AchievementType.values;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('🏆 ${l10n.badges}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Stats Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '${achievements.length}',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      l10n.totalBadges,
                      style: TextStyle(color: Colors.white.withOpacity(0.9)),
                    ),
                  ],
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withOpacity(0.3),
                ),
                Column(
                  children: [
                    Text(
                      '0',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      l10n.earned,
                      style: TextStyle(color: Colors.white.withOpacity(0.9)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Achievement Categories
          _buildCategory(
            context,
            l10n.streakBadges,
            Icons.local_fire_department,
            Colors.orange,
            [
              AchievementType.streak7,
              AchievementType.streak30,
              AchievementType.streak100,
              AchievementType.streak365,
            ],
          ),
          
          _buildCategory(
            context,
            l10n.pointBadges,
            Icons.star,
            Colors.amber,
            [
              AchievementType.points100,
              AchievementType.points500,
              AchievementType.points1000,
              AchievementType.points5000,
            ],
          ),
          
          _buildCategory(
            context,
            l10n.habitBadges,
            Icons.task_alt,
            Colors.green,
            [
              AchievementType.habits5,
              AchievementType.habits10,
              AchievementType.habits25,
            ],
          ),
          
          _buildCategory(
            context,
            l10n.socialBadges,
            Icons.people,
            Colors.blue,
            [
              AchievementType.posts10,
              AchievementType.posts50,
              AchievementType.likes100,
              AchievementType.comments50,
            ],
          ),
          
          _buildCategory(
            context,
            l10n.specialBadges,
            Icons.emoji_events,
            Colors.purple,
            [
              AchievementType.earlyBird,
              AchievementType.nightOwl,
              AchievementType.weekendWarrior,
              AchievementType.perfectWeek,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<AchievementType> achievements,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...achievements.map((achievement) {
          return _buildAchievementCard(context, achievement, false);
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAchievementCard(
    BuildContext context,
    AchievementType achievement,
    bool isUnlocked,
  ) {
    final l10n = AppLocalizations.of(context)!;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Achievement Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isUnlocked
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.grey.withOpacity(0.2),
              ),
              child: Center(
                child: Text(
                  achievement.emoji,
                  style: TextStyle(
                    fontSize: 28,
                    color: isUnlocked ? null : Colors.grey,
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Achievement Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.getTitle(l10n),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isUnlocked ? null : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    achievement.getDescription(l10n),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Progress Bar (placeholder)
                  if (!isUnlocked)
                    LinearProgressIndicator(
                      value: 0.0,
                      backgroundColor: Colors.grey.withOpacity(0.2),
                    ),
                ],
              ),
            ),
            
            // Lock/Check Icon
            Icon(
              isUnlocked ? Icons.check_circle : Icons.lock_outline,
              color: isUnlocked 
                  ? Colors.green 
                  : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
