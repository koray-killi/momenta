import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class DeepSeekService {
  // TODO: Replace with your actual DeepSeek API key
  static const String _apiKey = 'YOUR_DEEPSEEK_API_KEY';
  static const String _baseUrl = 'https://api.deepseek.com/v1';

  /// Generate a motivational message based on habit name and description
  Future<String> generateMotivationalMessage({
    required String habitName,
    required String habitDescription,
    int currentStreak = 0,
  }) async {
    try {
      final prompt = '''Create a short, motivational notification message (max 100 characters) for a habit tracker app.

Habit: $habitName
Description: $habitDescription
Current Streak: $currentStreak days

The message should:
- Be encouraging and positive
- Be personalized to the habit
- Mention the streak if it's greater than 0
- Be in Turkish language
- Be concise and fit in a notification

Just return the message text, nothing else.''';

      if (_apiKey == 'YOUR_DEEPSEEK_API_KEY') {
        // Fallback messages when API key is not set
        if (kDebugMode) {
          print('DeepSeek API key not configured, using fallback messages');
        }
        return _getFallbackMessage(habitName, currentStreak);
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a motivational coach that creates short, encouraging messages for habit tracking.'
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'max_tokens': 100,
          'temperature': 0.7,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final message = data['choices'][0]['message']['content'].toString().trim();
        
        if (kDebugMode) {
          print('AI Generated message: $message');
        }
        
        return message;
      } else {
        if (kDebugMode) {
          print('DeepSeek API error: ${response.statusCode} - ${response.body}');
        }
        return _getFallbackMessage(habitName, currentStreak);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error generating AI message: $e');
      }
      return _getFallbackMessage(habitName, currentStreak);
    }
  }

  String _getFallbackMessage(String habitName, int streak) {
    final messages = [
      if (streak > 0) ...[
        '🔥 $habitName - $streak gün streak! Harikasın!',
        '💪 $habitName için $streak gün! Devam et!',
        '⭐ $habitName: $streak günlük başarı! Süper!',
        '🎯 $habitName - $streak gün üst üste! Muhteşem!',
      ] else ...[
        '✨ $habitName için harika bir gün!',
        '🚀 Haydi, $habitName zamanı!',
        '💫 $habitName ile bugün de başarılı ol!',
        '🌟 $habitName için mükemmel zaman!',
      ],
    ];
    
    messages.shuffle();
    return messages.first;
  }
}
