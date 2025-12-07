// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Momenta';

  @override
  String get home => 'Home';

  @override
  String get habits => 'Habits';

  @override
  String get pomodoro => 'Pomodoro';

  @override
  String get feed => 'Feed';

  @override
  String get profile => 'Profile';

  @override
  String get addHabit => 'Add Habit';

  @override
  String get editHabit => 'Edit Habit';

  @override
  String get habitName => 'Habit Name';

  @override
  String get category => 'Category';

  @override
  String get goalOrDescription => 'Goal or Description';

  @override
  String get checkFrequency => 'Check Frequency';

  @override
  String get reminderEnabled => 'Enable Reminder';

  @override
  String get aiMessage => 'AI-based messages';

  @override
  String get priority => 'Priority';

  @override
  String get targetTime => 'Target Time';

  @override
  String get iconImage => 'Icon/Image';

  @override
  String get streak => 'Streak';

  @override
  String get days => 'days';

  @override
  String get moments => 'Moments';

  @override
  String get nickname => 'Nickname';

  @override
  String get birthdate => 'Birthdate';

  @override
  String get profilePhoto => 'Profile Photo';

  @override
  String get pomodoroTimer => 'Pomodoro Timer';

  @override
  String get workInterval => 'Work Interval';

  @override
  String get breakInterval => 'Break Interval';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get reset => 'Reset';

  @override
  String get minutes => 'minutes';

  @override
  String get newPost => 'New Post';

  @override
  String get writeCaption => 'Write a caption...';

  @override
  String get post => 'Post';

  @override
  String get comments => 'Comments';

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get help => 'Help';

  @override
  String get feedback => 'Feedback';

  @override
  String get aboutUs => 'About Us';

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get confirm => 'Confirm';

  @override
  String get add => 'Add';

  @override
  String get deleteHabitConfirm =>
      'Are you sure you want to delete this habit?';

  @override
  String get customCategory => 'Custom Category';

  @override
  String get categoryName => 'Category name';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get selectBirthdate => 'Select Birthdate';

  @override
  String get enterNickname => 'Enter Nickname';

  @override
  String get age => 'Age';

  @override
  String get totalHabits => 'Total Habits';

  @override
  String get memberSince => 'Member Since';

  @override
  String get retry => 'Retry';

  @override
  String get noPostsYet => 'No posts yet';

  @override
  String get beTheFirstToPost => 'Be the first to share something!';

  @override
  String get createPost => 'Create Post';

  @override
  String get whatsOnYourMind => 'What\'s on your mind?';

  @override
  String get postContentRequired => 'Please write something...';

  @override
  String get postCreatedSuccess => 'Post created successfully!';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'THEME';

  @override
  String get language => 'LANGUAGE';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeDarkDesc => 'Eye-friendly dark theme';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeAmoledDesc => 'Pure black for OLED screens';

  @override
  String get themeLight => 'Light';

  @override
  String get themeLightDesc => 'Classic light theme';

  @override
  String get themeColorful => 'Colorful';

  @override
  String get themeColorfulDesc => 'Vibrant and harmonious colors';

  @override
  String get hello => 'Hello! 👋';

  @override
  String get allHabitsCompleted => 'All habits completed! 🎉';

  @override
  String habitsWaitingToday(int count) {
    return '$count habits waiting for you today';
  }

  @override
  String get todaysHabits => 'Today\'s Habits';

  @override
  String get noHabitsYet => 'No habits added yet';

  @override
  String get workCompleted => '✅ Work Completed!';

  @override
  String get breakOver => '✅ Break Over!';

  @override
  String get breakFinished => 'Break Finished!';

  @override
  String get workSessionCompleted => 'Work Session Completed!';

  @override
  String deleteMultipleHabits(int count) {
    return 'Delete $count habits. Are you sure?';
  }

  @override
  String get selected => 'selected';

  @override
  String get uploadingPhoto => 'Uploading photo...';

  @override
  String get bannerUploadFailed =>
      'Banner upload failed. Please select a smaller image.';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get deletePost => 'Delete Post';

  @override
  String get deletePostConfirm => 'Are you sure you want to delete this post?';

  @override
  String addBanner(String width, String height) {
    return 'Add Banner (${width}x$height)';
  }

  @override
  String get themeChristmas => '🎄 Christmas';

  @override
  String get themeChristmasDesc => 'Modern and warm Christmas atmosphere';

  @override
  String get giveBadge => 'Give Badge';

  @override
  String get removeBadge => 'Remove Badge';

  @override
  String get badgeName => 'Badge Name';

  @override
  String get badgeIcon => 'Icon (emoji)';

  @override
  String get badgeGiven => 'Badge given!';

  @override
  String get badgeRemoved => 'Badge removed!';

  @override
  String get give => 'Give';

  @override
  String get ban => 'Ban';

  @override
  String get unban => 'Unban';

  @override
  String get badges => 'Badges';

  @override
  String get all => 'All';

  @override
  String get noBadgesYet =>
      'You haven\'t earned any badges yet. Complete your habits to earn badges!';

  @override
  String get totalBadges => 'Total Badges';

  @override
  String get earned => 'Earned';

  @override
  String get streakBadges => 'Streak Badges';

  @override
  String get pointBadges => 'Point Badges';

  @override
  String get habitBadges => 'Habit Badges';

  @override
  String get socialBadges => 'Social Badges';

  @override
  String get specialBadges => 'Special Badges';

  @override
  String get streak7Title => '7 Day Streak';

  @override
  String get streak7Desc => 'Complete habit 7 days in a row';

  @override
  String get streak30Title => '30 Day Streak';

  @override
  String get streak30Desc => 'Complete habit 30 days in a row';

  @override
  String get streak100Title => '100 Day Streak';

  @override
  String get streak100Desc => 'Complete habit 100 days in a row';

  @override
  String get streak365Title => 'Yearly Streak';

  @override
  String get streak365Desc => 'Complete habit 365 days in a row';

  @override
  String get points100Title => 'First 100 Points';

  @override
  String get points100Desc => 'Collect 100 points';

  @override
  String get points500Title => '500 Points';

  @override
  String get points500Desc => 'Collect 500 points';

  @override
  String get points1000Title => '1000 Points';

  @override
  String get points1000Desc => 'Collect 1000 points';

  @override
  String get points5000Title => '5000 Points Master';

  @override
  String get points5000Desc => 'Collect 5000 points';

  @override
  String get habits5Title => '5 Habits';

  @override
  String get habits5Desc => 'Create 5 different habits';

  @override
  String get habits10Title => '10 Habits';

  @override
  String get habits10Desc => 'Create 10 different habits';

  @override
  String get habits25Title => 'Habit Collector';

  @override
  String get habits25Desc => 'Create 25 different habits';

  @override
  String get posts10Title => 'First 10 Posts';

  @override
  String get posts10Desc => 'Share 10 posts';

  @override
  String get posts50Title => 'Social Butterfly';

  @override
  String get posts50Desc => 'Share 50 posts';

  @override
  String get likes100Title => 'Popular';

  @override
  String get likes100Desc => 'Get 100 likes';

  @override
  String get comments50Title => 'Chatty';

  @override
  String get comments50Desc => 'Make 50 comments';

  @override
  String get earlyBirdTitle => 'Early Bird';

  @override
  String get earlyBirdDesc => 'Complete 30 habits before 6 AM';

  @override
  String get nightOwlTitle => 'Night Owl';

  @override
  String get nightOwlDesc => 'Complete 30 habits after 10 PM';

  @override
  String get weekendWarriorTitle => 'Weekend Warrior';

  @override
  String get weekendWarriorDesc => 'Complete habits 4 weekends in a row';

  @override
  String get perfectWeekTitle => 'Perfect Week';

  @override
  String get perfectWeekDesc => 'Complete all habits in one week';
}
