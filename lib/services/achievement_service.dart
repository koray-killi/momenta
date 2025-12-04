import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/achievement.dart';
import 'package:uuid/uuid.dart';

class AchievementService {
  static final AchievementService _instance = AchievementService._internal();
  factory AchievementService() => _instance;
  AchievementService._internal();

  final _uuid = const Uuid();

  // Check and award achievements based on user stats
  Future<List<Achievement>> checkAndAwardAchievements({
    required String userId,
    required int totalMoments,
    required int maxStreak,
    required int totalHabits,
    required int totalPosts,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = prefs.getStringList('achievements_$userId') ?? [];
    
    List<Achievement> achievements = achievementsJson
        .map((json) => Achievement.fromMap(jsonDecode(json)))
        .toList();

    List<Achievement> newAchievements = [];

    // Check streak achievements
    if (maxStreak >= 7 && !_hasAchievement(achievements, AchievementType.streak7)) {
      final achievement = _createAchievement(userId, AchievementType.streak7, maxStreak);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (maxStreak >= 30 && !_hasAchievement(achievements, AchievementType.streak30)) {
      final achievement = _createAchievement(userId, AchievementType.streak30, maxStreak);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (maxStreak >= 100 && !_hasAchievement(achievements, AchievementType.streak100)) {
      final achievement = _createAchievement(userId, AchievementType.streak100, maxStreak);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (maxStreak >= 365 && !_hasAchievement(achievements, AchievementType.streak365)) {
      final achievement = _createAchievement(userId, AchievementType.streak365, maxStreak);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }

    // Check point achievements
    if (totalMoments >= 100 && !_hasAchievement(achievements, AchievementType.points100)) {
      final achievement = _createAchievement(userId, AchievementType.points100, totalMoments);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (totalMoments >= 500 && !_hasAchievement(achievements, AchievementType.points500)) {
      final achievement = _createAchievement(userId, AchievementType.points500, totalMoments);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (totalMoments >= 1000 && !_hasAchievement(achievements, AchievementType.points1000)) {
      final achievement = _createAchievement(userId, AchievementType.points1000, totalMoments);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (totalMoments >= 5000 && !_hasAchievement(achievements, AchievementType.points5000)) {
      final achievement = _createAchievement(userId, AchievementType.points5000, totalMoments);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }

    // Check habit count achievements
    if (totalHabits >= 5 && !_hasAchievement(achievements, AchievementType.habits5)) {
      final achievement = _createAchievement(userId, AchievementType.habits5, totalHabits);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (totalHabits >= 10 && !_hasAchievement(achievements, AchievementType.habits10)) {
      final achievement = _createAchievement(userId, AchievementType.habits10, totalHabits);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (totalHabits >= 25 && !_hasAchievement(achievements, AchievementType.habits25)) {
      final achievement = _createAchievement(userId, AchievementType.habits25, totalHabits);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }

    // Check post achievements
    if (totalPosts >= 10 && !_hasAchievement(achievements, AchievementType.posts10)) {
      final achievement = _createAchievement(userId, AchievementType.posts10, totalPosts);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }
    if (totalPosts >= 50 && !_hasAchievement(achievements, AchievementType.posts50)) {
      final achievement = _createAchievement(userId, AchievementType.posts50, totalPosts);
      achievements.add(achievement);
      newAchievements.add(achievement);
    }

    // Save achievements
    if (newAchievements.isNotEmpty) {
      await _saveAchievements(userId, achievements);
    }

    return newAchievements;
  }

  // Get all achievements for a user
  Future<List<Achievement>> getUserAchievements(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = prefs.getStringList('achievements_$userId') ?? [];
    
    return achievementsJson
        .map((json) => Achievement.fromMap(jsonDecode(json)))
        .toList();
  }

  // Helper methods
  bool _hasAchievement(List<Achievement> achievements, AchievementType type) {
    return achievements.any((a) => a.type == type);
  }

  Achievement _createAchievement(String userId, AchievementType type, int progress) {
    return Achievement(
      id: _uuid.v4(),
      userId: userId,
      type: type,
      unlockedAt: DateTime.now(),
      progress: progress,
    );
  }

  Future<void> _saveAchievements(String userId, List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = achievements
        .map((a) => jsonEncode(a.toMap()))
        .toList();
    
    await prefs.setStringList('achievements_$userId', achievementsJson);
    debugPrint('Saved ${achievements.length} achievements for user $userId');
  }
}
