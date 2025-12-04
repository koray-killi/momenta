# DeepSeek AI Integration Setup

## API Key Configuration

To enable AI-generated motivational messages, you need to configure your DeepSeek API key.

### Steps:

1. **Get DeepSeek API Key:**
   - Visit https://platform.deepseek.com/
   - Sign up or log in
   - Go to API Keys section
   - Create a new API key

2. **Add API Key to Code:**
   - Open `lib/services/deepseek_service.dart`
   - Find line 6: `static const String _apiKey = 'YOUR_DEEPSEEK_API_KEY';`
   - Replace `YOUR_DEEPSEEK_API_KEY` with your actual API key
   
   Example:
   ```dart
   static const String _apiKey = 'sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
   ```

3. **Test the Integration:**
   - Run the app
   - Go to Pomodoro screen
   - Scroll down to "AI Bildirim Testi" section
   - Select a habit from dropdown
   - You'll receive an AI-generated motivational notification

## Features

### Pomodoro Notifications
- **Start notification**: Shows when work/break session starts
- **Completion notification**: Shows when session completes
- **Live countdown**: Notification updates with remaining time

### AI Habit Notifications
- **Personalized messages**: Based on habit name and description
- **Streak awareness**: Mentions current streak in message
- **Turkish language**: All messages in Turkish
- **Fallback system**: Works without API key (uses predefined messages)

## Notification Types

1. **Pomodoro Start**
   - Title: "Çalışma Başladı!" or "Mola Başladı!"
   - Shows duration

2. **Pomodoro Complete**
   - Title: "✅ Çalışma Tamamlandı!" or "✅ Mola Bitti!"
   - Encouragement message

3. **AI Habit Motivation**
   - Title: "🌟 Motivasyon Zamanı!"
   - AI-generated personalized message based on:
     - Habit name
     - Habit description
     - Current streak

## Testing

### Pomodoro Notifications:
1. Go to Pomodoro screen
2. Click "Start" button
3. Check notification bar
4. Wait for timer to complete (or set to 1 minute for quick test)
5. Check completion notification

### AI Habit Notifications:
1. Create at least one habit in Habits screen
2. Go to Pomodoro screen
3. Scroll to "AI Bildirim Testi" section
4. Select a habit from dropdown
5. Check notification bar for AI message

## Troubleshooting

### No notifications showing:
- Check Android notification permissions in Settings
- Restart the app
- Check if "Do Not Disturb" is enabled

### API not working:
- Verify API key is correct
- Check internet connection
- Check DeepSeek API quota/limits
- View console logs for error messages

### Fallback messages:
If API key is not configured or API fails, the system automatically uses predefined motivational messages in Turkish.

## Security Note

⚠️ **Never commit your API key to version control!**

Consider using environment variables or secure storage for production apps.
