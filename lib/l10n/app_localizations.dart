import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Momenta'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @pomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoro;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add Habit'**
  String get addHabit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit Habit'**
  String get editHabit;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Habit Name'**
  String get habitName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @goalOrDescription.
  ///
  /// In en, this message translates to:
  /// **'Goal or Description'**
  String get goalOrDescription;

  /// No description provided for @checkFrequency.
  ///
  /// In en, this message translates to:
  /// **'Check Frequency'**
  String get checkFrequency;

  /// No description provided for @reminderEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable Reminder'**
  String get reminderEnabled;

  /// No description provided for @aiMessage.
  ///
  /// In en, this message translates to:
  /// **'AI-based messages'**
  String get aiMessage;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @targetTime.
  ///
  /// In en, this message translates to:
  /// **'Target Time'**
  String get targetTime;

  /// No description provided for @iconImage.
  ///
  /// In en, this message translates to:
  /// **'Icon/Image'**
  String get iconImage;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @moments.
  ///
  /// In en, this message translates to:
  /// **'Moments'**
  String get moments;

  /// No description provided for @nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nickname;

  /// No description provided for @birthdate.
  ///
  /// In en, this message translates to:
  /// **'Birthdate'**
  String get birthdate;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profilePhoto;

  /// No description provided for @pomodoroTimer.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro Timer'**
  String get pomodoroTimer;

  /// No description provided for @workInterval.
  ///
  /// In en, this message translates to:
  /// **'Work Interval'**
  String get workInterval;

  /// No description provided for @breakInterval.
  ///
  /// In en, this message translates to:
  /// **'Break Interval'**
  String get breakInterval;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New Post'**
  String get newPost;

  /// No description provided for @writeCaption.
  ///
  /// In en, this message translates to:
  /// **'Write a caption...'**
  String get writeCaption;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get writeComment;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @deleteHabitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this habit?'**
  String get deleteHabitConfirm;

  /// No description provided for @customCategory.
  ///
  /// In en, this message translates to:
  /// **'Custom Category'**
  String get customCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @selectBirthdate.
  ///
  /// In en, this message translates to:
  /// **'Select Birthdate'**
  String get selectBirthdate;

  /// No description provided for @enterNickname.
  ///
  /// In en, this message translates to:
  /// **'Enter Nickname'**
  String get enterNickname;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @totalHabits.
  ///
  /// In en, this message translates to:
  /// **'Total Habits'**
  String get totalHabits;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member Since'**
  String get memberSince;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noPostsYet.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get noPostsYet;

  /// No description provided for @beTheFirstToPost.
  ///
  /// In en, this message translates to:
  /// **'Be the first to share something!'**
  String get beTheFirstToPost;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// No description provided for @whatsOnYourMind.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get whatsOnYourMind;

  /// No description provided for @postContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write something...'**
  String get postContentRequired;

  /// No description provided for @postCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post created successfully!'**
  String get postCreatedSuccess;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'THEME'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get language;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeDarkDesc.
  ///
  /// In en, this message translates to:
  /// **'Eye-friendly dark theme'**
  String get themeDarkDesc;

  /// No description provided for @themeAmoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED'**
  String get themeAmoled;

  /// No description provided for @themeAmoledDesc.
  ///
  /// In en, this message translates to:
  /// **'Pure black for OLED screens'**
  String get themeAmoledDesc;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeLightDesc.
  ///
  /// In en, this message translates to:
  /// **'Classic light theme'**
  String get themeLightDesc;

  /// No description provided for @themeColorful.
  ///
  /// In en, this message translates to:
  /// **'Colorful'**
  String get themeColorful;

  /// No description provided for @themeColorfulDesc.
  ///
  /// In en, this message translates to:
  /// **'Vibrant and harmonious colors'**
  String get themeColorfulDesc;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello! 👋'**
  String get hello;

  /// No description provided for @allHabitsCompleted.
  ///
  /// In en, this message translates to:
  /// **'All habits completed! 🎉'**
  String get allHabitsCompleted;

  /// No description provided for @habitsWaitingToday.
  ///
  /// In en, this message translates to:
  /// **'{count} habits waiting for you today'**
  String habitsWaitingToday(int count);

  /// No description provided for @todaysHabits.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Habits'**
  String get todaysHabits;

  /// No description provided for @noHabitsYet.
  ///
  /// In en, this message translates to:
  /// **'No habits added yet'**
  String get noHabitsYet;

  /// No description provided for @workCompleted.
  ///
  /// In en, this message translates to:
  /// **'✅ Work Completed!'**
  String get workCompleted;

  /// No description provided for @breakOver.
  ///
  /// In en, this message translates to:
  /// **'✅ Break Over!'**
  String get breakOver;

  /// No description provided for @breakFinished.
  ///
  /// In en, this message translates to:
  /// **'Break Finished!'**
  String get breakFinished;

  /// No description provided for @workSessionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Work Session Completed!'**
  String get workSessionCompleted;

  /// No description provided for @deleteMultipleHabits.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} habits. Are you sure?'**
  String deleteMultipleHabits(int count);

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get selected;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo...'**
  String get uploadingPhoto;

  /// No description provided for @bannerUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Banner upload failed. Please select a smaller image.'**
  String get bannerUploadFailed;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirm;

  /// No description provided for @deletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete Post'**
  String get deletePost;

  /// No description provided for @deletePostConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this post?'**
  String get deletePostConfirm;

  /// No description provided for @addBanner.
  ///
  /// In en, this message translates to:
  /// **'Add Banner ({width}x{height})'**
  String addBanner(String width, String height);

  /// No description provided for @themeChristmas.
  ///
  /// In en, this message translates to:
  /// **'🎄 Christmas'**
  String get themeChristmas;

  /// No description provided for @themeChristmasDesc.
  ///
  /// In en, this message translates to:
  /// **'Modern and warm Christmas atmosphere'**
  String get themeChristmasDesc;

  /// No description provided for @giveBadge.
  ///
  /// In en, this message translates to:
  /// **'Give Badge'**
  String get giveBadge;

  /// No description provided for @removeBadge.
  ///
  /// In en, this message translates to:
  /// **'Remove Badge'**
  String get removeBadge;

  /// No description provided for @badgeName.
  ///
  /// In en, this message translates to:
  /// **'Badge Name'**
  String get badgeName;

  /// No description provided for @badgeIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon (emoji)'**
  String get badgeIcon;

  /// No description provided for @badgeGiven.
  ///
  /// In en, this message translates to:
  /// **'Badge given!'**
  String get badgeGiven;

  /// No description provided for @badgeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Badge removed!'**
  String get badgeRemoved;

  /// No description provided for @give.
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get give;

  /// No description provided for @ban.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get ban;

  /// No description provided for @unban.
  ///
  /// In en, this message translates to:
  /// **'Unban'**
  String get unban;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noBadgesYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t earned any badges yet. Complete your habits to earn badges!'**
  String get noBadgesYet;

  /// No description provided for @totalBadges.
  ///
  /// In en, this message translates to:
  /// **'Total Badges'**
  String get totalBadges;

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earned;

  /// No description provided for @streakBadges.
  ///
  /// In en, this message translates to:
  /// **'Streak Badges'**
  String get streakBadges;

  /// No description provided for @pointBadges.
  ///
  /// In en, this message translates to:
  /// **'Point Badges'**
  String get pointBadges;

  /// No description provided for @habitBadges.
  ///
  /// In en, this message translates to:
  /// **'Habit Badges'**
  String get habitBadges;

  /// No description provided for @socialBadges.
  ///
  /// In en, this message translates to:
  /// **'Social Badges'**
  String get socialBadges;

  /// No description provided for @specialBadges.
  ///
  /// In en, this message translates to:
  /// **'Special Badges'**
  String get specialBadges;

  /// No description provided for @streak7Title.
  ///
  /// In en, this message translates to:
  /// **'7 Day Streak'**
  String get streak7Title;

  /// No description provided for @streak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete habit 7 days in a row'**
  String get streak7Desc;

  /// No description provided for @streak30Title.
  ///
  /// In en, this message translates to:
  /// **'30 Day Streak'**
  String get streak30Title;

  /// No description provided for @streak30Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete habit 30 days in a row'**
  String get streak30Desc;

  /// No description provided for @streak100Title.
  ///
  /// In en, this message translates to:
  /// **'100 Day Streak'**
  String get streak100Title;

  /// No description provided for @streak100Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete habit 100 days in a row'**
  String get streak100Desc;

  /// No description provided for @streak365Title.
  ///
  /// In en, this message translates to:
  /// **'Yearly Streak'**
  String get streak365Title;

  /// No description provided for @streak365Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete habit 365 days in a row'**
  String get streak365Desc;

  /// No description provided for @points100Title.
  ///
  /// In en, this message translates to:
  /// **'First 100 Points'**
  String get points100Title;

  /// No description provided for @points100Desc.
  ///
  /// In en, this message translates to:
  /// **'Collect 100 points'**
  String get points100Desc;

  /// No description provided for @points500Title.
  ///
  /// In en, this message translates to:
  /// **'500 Points'**
  String get points500Title;

  /// No description provided for @points500Desc.
  ///
  /// In en, this message translates to:
  /// **'Collect 500 points'**
  String get points500Desc;

  /// No description provided for @points1000Title.
  ///
  /// In en, this message translates to:
  /// **'1000 Points'**
  String get points1000Title;

  /// No description provided for @points1000Desc.
  ///
  /// In en, this message translates to:
  /// **'Collect 1000 points'**
  String get points1000Desc;

  /// No description provided for @points5000Title.
  ///
  /// In en, this message translates to:
  /// **'5000 Points Master'**
  String get points5000Title;

  /// No description provided for @points5000Desc.
  ///
  /// In en, this message translates to:
  /// **'Collect 5000 points'**
  String get points5000Desc;

  /// No description provided for @habits5Title.
  ///
  /// In en, this message translates to:
  /// **'5 Habits'**
  String get habits5Title;

  /// No description provided for @habits5Desc.
  ///
  /// In en, this message translates to:
  /// **'Create 5 different habits'**
  String get habits5Desc;

  /// No description provided for @habits10Title.
  ///
  /// In en, this message translates to:
  /// **'10 Habits'**
  String get habits10Title;

  /// No description provided for @habits10Desc.
  ///
  /// In en, this message translates to:
  /// **'Create 10 different habits'**
  String get habits10Desc;

  /// No description provided for @habits25Title.
  ///
  /// In en, this message translates to:
  /// **'Habit Collector'**
  String get habits25Title;

  /// No description provided for @habits25Desc.
  ///
  /// In en, this message translates to:
  /// **'Create 25 different habits'**
  String get habits25Desc;

  /// No description provided for @posts10Title.
  ///
  /// In en, this message translates to:
  /// **'First 10 Posts'**
  String get posts10Title;

  /// No description provided for @posts10Desc.
  ///
  /// In en, this message translates to:
  /// **'Share 10 posts'**
  String get posts10Desc;

  /// No description provided for @posts50Title.
  ///
  /// In en, this message translates to:
  /// **'Social Butterfly'**
  String get posts50Title;

  /// No description provided for @posts50Desc.
  ///
  /// In en, this message translates to:
  /// **'Share 50 posts'**
  String get posts50Desc;

  /// No description provided for @likes100Title.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get likes100Title;

  /// No description provided for @likes100Desc.
  ///
  /// In en, this message translates to:
  /// **'Get 100 likes'**
  String get likes100Desc;

  /// No description provided for @comments50Title.
  ///
  /// In en, this message translates to:
  /// **'Chatty'**
  String get comments50Title;

  /// No description provided for @comments50Desc.
  ///
  /// In en, this message translates to:
  /// **'Make 50 comments'**
  String get comments50Desc;

  /// No description provided for @earlyBirdTitle.
  ///
  /// In en, this message translates to:
  /// **'Early Bird'**
  String get earlyBirdTitle;

  /// No description provided for @earlyBirdDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete 30 habits before 6 AM'**
  String get earlyBirdDesc;

  /// No description provided for @nightOwlTitle.
  ///
  /// In en, this message translates to:
  /// **'Night Owl'**
  String get nightOwlTitle;

  /// No description provided for @nightOwlDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete 30 habits after 10 PM'**
  String get nightOwlDesc;

  /// No description provided for @weekendWarriorTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekend Warrior'**
  String get weekendWarriorTitle;

  /// No description provided for @weekendWarriorDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete habits 4 weekends in a row'**
  String get weekendWarriorDesc;

  /// No description provided for @perfectWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Perfect Week'**
  String get perfectWeekTitle;

  /// No description provided for @perfectWeekDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete all habits in one week'**
  String get perfectWeekDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
