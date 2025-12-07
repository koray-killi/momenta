import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/habit.dart';
import '../services/notification_service.dart';
import '../services/achievement_service.dart';
import 'package:uuid/uuid.dart';

class HabitProvider extends ChangeNotifier {
  List<Habit> _habits = [];
  String? _currentUserId;

  List<Habit> get habits => _habits;

  HabitProvider() {
    // Habits will be loaded when user signs in
  }

  Future<void> loadHabits({String? userId}) async {
    if (userId != null) {
      _currentUserId = userId;
    }
    
    if (_currentUserId == null) {
      _habits = [];
      notifyListeners();
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    final habitsJson = prefs.getStringList('habits_$_currentUserId') ?? [];
    
    _habits = habitsJson
        .map((json) => Habit.fromMap(jsonDecode(json)))
        .toList();
    
    // Schedule reminders for existing habits
    for (final habit in _habits) {
      if (habit.reminderEnabled && habit.targetTime != null) {
        await _scheduleHabitReminder(habit);
      }
    }
    
    notifyListeners();
  }

  Future<void> saveHabits() async {
    if (_currentUserId == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    final habitsJson = _habits
        .map((habit) => jsonEncode(habit.toMap()))
        .toList();
    
    await prefs.setStringList('habits_$_currentUserId', habitsJson);
  }

  Future<void> addHabit(Habit habit) async {
    print('DEBUG addHabit: reminderEnabled=${habit.reminderEnabled}, targetTime=${habit.targetTime}');
    _habits.add(habit);
    await saveHabits();
    
    // Schedule reminder if enabled
    if (habit.reminderEnabled && habit.targetTime != null) {
      print('DEBUG: Scheduling reminder for ${habit.name} at ${habit.targetTime}');
      await _scheduleHabitReminder(habit);
    } else {
      print('DEBUG: NOT scheduling reminder - enabled:${habit.reminderEnabled}, time:${habit.targetTime}');
    }
    
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    print('DEBUG updateHabit: reminderEnabled=${habit.reminderEnabled}, targetTime=${habit.targetTime}');
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await saveHabits();
      
      // Update reminder
      if (habit.reminderEnabled && habit.targetTime != null) {
        print('DEBUG: Scheduling reminder for ${habit.name} at ${habit.targetTime}');
        await _scheduleHabitReminder(habit);
      } else {
        // Cancel reminder if disabled
        print('DEBUG: Cancelling reminder - enabled:${habit.reminderEnabled}, time:${habit.targetTime}');
        await NotificationService().cancelHabitReminder(habit.id.hashCode);
      }
      
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String habitId) async {
    // Cancel reminder before deleting
    await NotificationService().cancelHabitReminder(habitId.hashCode);
    
    _habits.removeWhere((h) => h.id == habitId);
    await saveHabits();
    notifyListeners();
  }

  Future<void> completeHabit(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final habit = _habits[index];
      final now = DateTime.now();
      
      // Check if already completed today
      if (habit.lastCompletedAt != null) {
        final lastDate = habit.lastCompletedAt!;
        if (lastDate.year == now.year &&
            lastDate.month == now.month &&
            lastDate.day == now.day) {
          return; // Already completed today
        }
      }

      // Calculate new streak
      int newStreak = habit.currentStreak;
      if (habit.lastCompletedAt != null) {
        // Calculate day difference based on midnight, not 24-hour periods
        final lastDate = DateTime(
          habit.lastCompletedAt!.year,
          habit.lastCompletedAt!.month,
          habit.lastCompletedAt!.day,
        );
        final today = DateTime(now.year, now.month, now.day);
        final daysDiff = today.difference(lastDate).inDays;
        
        if (daysDiff == 1) {
          newStreak++; // Consecutive day
        } else if (daysDiff > 1) {
          newStreak = 1; // Streak broken, start over
        }
        // If daysDiff == 0, it's the same day (already handled above)
      } else {
        newStreak = 1; // First completion
      }

      final pointsEarned = newStreak * 10; // 10 points per streak day

      _habits[index] = habit.copyWith(
        currentStreak: newStreak,
        totalPoints: habit.totalPoints + pointsEarned,
        lastCompletedAt: now,
      );

      await saveHabits();
      
      // Check for new achievements
      await _checkAchievements(habit.userId);
      
      notifyListeners();
    }
  }

  Future<void> uncompleteHabit(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final habit = _habits[index];
      final now = DateTime.now();
      
      // Check if completed today
      if (habit.lastCompletedAt != null) {
        final lastDate = habit.lastCompletedAt!;
        if (lastDate.year == now.year &&
            lastDate.month == now.month &&
            lastDate.day == now.day) {
          // Calculate points to remove (current streak * 10)
          final pointsToRemove = habit.currentStreak * 10;
          
          // Decrease streak by 1
          final newStreak = habit.currentStreak > 0 ? habit.currentStreak - 1 : 0;
          
          // Create new habit with updated values
          _habits[index] = Habit(
            id: habit.id,
            userId: habit.userId,
            name: habit.name,
            categories: habit.categories,
            goalDescription: habit.goalDescription,
            checkFrequency: habit.checkFrequency,
            reminderEnabled: habit.reminderEnabled,
            aiMessagesEnabled: habit.aiMessagesEnabled,
            priority: habit.priority,
            targetTime: habit.targetTime,
            iconPath: habit.iconPath,
            currentStreak: newStreak,
            totalPoints: habit.totalPoints - pointsToRemove,
            createdAt: habit.createdAt,
            lastCompletedAt: newStreak > 0 ? now.subtract(const Duration(days: 1)) : null,
          );

          await saveHabits();
          notifyListeners();
        }
      }
    }
  }

  String createHabitId() {
    return const Uuid().v4();
  }

  List<Habit> getHabitsByCategory(String category) {
    return _habits.where((h) => h.categories.contains(category)).toList();
  }

  List<Habit> getTodayHabits() {
    final now = DateTime.now();
    return _habits.where((habit) {
      if (habit.lastCompletedAt == null) return true;
      
      final lastDate = habit.lastCompletedAt!;
      return !(lastDate.year == now.year &&
               lastDate.month == now.month &&
               lastDate.day == now.day);
    }).toList();
  }

  int getTotalMoments() {
    return _habits.fold(0, (sum, habit) => sum + habit.totalPoints);
  }

  // Schedule notification for habit reminder
  Future<void> _scheduleHabitReminder(Habit habit) async {
    if (habit.targetTime == null) return;
    
    // Parse time string (format: "HH:mm")
    final timeParts = habit.targetTime!.split(':');
    if (timeParts.length != 2) return;
    
    final hour = int.tryParse(timeParts[0]);
    final minute = int.tryParse(timeParts[1]);
    if (hour == null || minute == null) return;
    
    final notificationService = NotificationService();
    await notificationService.scheduleHabitReminder(
      habitId: habit.id.hashCode, // Use hashCode of habit ID as notification ID
      habitTitle: habit.name,
      reminderTime: TimeOfDay(hour: hour, minute: minute),
    );
  }

  // Check and award achievements
  Future<void> _checkAchievements(String userId) async {
    if (userId.isEmpty) return;
    
    final totalMoments = getTotalMoments();
    final maxStreak = _habits.isEmpty 
        ? 0 
        : _habits.map((h) => h.currentStreak).reduce((a, b) => a > b ? a : b);
    final totalHabits = _habits.length;
    
    final achievementService = AchievementService();
    final newAchievements = await achievementService.checkAndAwardAchievements(
      userId: userId,
      totalMoments: totalMoments,
      maxStreak: maxStreak,
      totalHabits: totalHabits,
      totalPosts: 0, // We'll add post count later
    );
    
    // Show notification for new achievements
    for (final achievement in newAchievements) {
      await NotificationService().showNotification(
        id: achievement.id.hashCode,
        title: '🎉 Yeni Rozet Kazandın!',
        body: '${achievement.type.emoji} Tebrikler! Yeni bir rozet kazandınız!',
        payload: 'achievement_${achievement.id}',
      );
    }
  }
  
  void clearHabits() {
    _habits = [];
    _currentUserId = null;
    notifyListeners();
  }
}
