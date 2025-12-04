import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'deepseek_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final DeepSeekService _aiService = DeepSeekService();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
    
    debugPrint('NotificationService initialized');
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Handle notification tap
  }

  /// Request notification permissions (especially for iOS)
  Future<bool> requestPermissions() async {
    if (!_isInitialized) await initialize();

    final result = await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final iosResult = await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    return result ?? iosResult ?? false;
  }

  /// Show a notification immediately
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'momenta_channel',
      'Momenta Notifications',
      channelDescription: 'Habit tracking and pomodoro notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
    
    debugPrint('Notification shown: $title - $body');
  }

  /// Show pomodoro timer notification
  Future<void> showPomodoroNotification({
    required bool isWorkSession,
    required int minutes,
  }) async {
    final title = isWorkSession ? 'Çalışma Başladı!' : 'Mola Başladı!';
    final body = isWorkSession
        ? '🎯 $minutes dakika odaklanma zamanı!'
        : '☕ $minutes dakika mola. İyi dinlenmeler!';

    await showNotification(
      id: 1,
      title: title,
      body: body,
      payload: 'pomodoro',
    );
  }

  /// Show pomodoro completion notification
  Future<void> showPomodoroCompleteNotification({
    required bool wasWorkSession,
  }) async {
    final title = wasWorkSession ? '✅ Çalışma Tamamlandı!' : '✅ Mola Bitti!';
    final body = wasWorkSession
        ? 'Harika çalışma! Şimdi mola zamanı 😊'
        : 'Mola bitti, tekrar işe dönme zamanı! 💪';

    await showNotification(
      id: 2,
      title: title,
      body: body,
      payload: 'pomodoro_complete',
    );
  }

  /// Show AI-generated habit notification
  Future<void> showAIHabitNotification({
    required String habitName,
    required String habitDescription,
    required int currentStreak,
  }) async {
    final message = await _aiService.generateMotivationalMessage(
      habitName: habitName,
      habitDescription: habitDescription,
      currentStreak: currentStreak,
    );

    await showNotification(
      id: 3,
      title: '🌟 Motivasyon Zamanı!',
      body: message,
      payload: 'habit_motivation',
    );
  }

  /// Show notification when someone likes your post
  Future<void> showLikeNotification({
    required String postContent,
    required String likerName,
  }) async {
    final preview = postContent.length > 30 
        ? '${postContent.substring(0, 30)}...'
        : postContent;
    
    await showNotification(
      id: 4,
      title: '❤️ Yeni Beğeni!',
      body: '$likerName gönderini beğendi: "$preview"',
      payload: 'like',
    );
  }

  /// Show notification when someone comments on your post
  Future<void> showCommentNotification({
    required String postContent,
    required String commenterName,
    required String commentContent,
  }) async {
    final postPreview = postContent.length > 20 
        ? '${postContent.substring(0, 20)}...'
        : postContent;
    final commentPreview = commentContent.length > 30
        ? '${commentContent.substring(0, 30)}...'
        : commentContent;
    
    await showNotification(
      id: 5,
      title: '💬 Yeni Yorum!',
      body: '$commenterName: "$commentPreview" - "$postPreview"',
      payload: 'comment',
    );
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Schedule a daily habit reminder notification
  Future<void> scheduleHabitReminder({
    required int habitId,
    required String habitTitle,
    required TimeOfDay reminderTime,
  }) async {
    if (!_isInitialized) await initialize();

    // Create a TZDateTime for the notification time
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      reminderTime.hour,
      reminderTime.minute,
    );

    // If the scheduled time is in the past, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'habit_reminders',
      'Habit Reminders',
      channelDescription: 'Daily reminders for your habits',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      habitId, // Use habit ID as notification ID
      '⏰ $habitTitle',
      'Alışkanlığını yapmayı unutma! 💪',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );

    debugPrint('Habit reminder scheduled: $habitTitle at ${reminderTime.hour}:${reminderTime.minute}');
  }

  /// Cancel a habit reminder
  Future<void> cancelHabitReminder(int habitId) async {
    await cancelNotification(habitId);
    debugPrint('Habit reminder cancelled: ID $habitId');
  }
}
