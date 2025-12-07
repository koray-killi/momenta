import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/habits_screen.dart';
import 'screens/pomodoro_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/profile_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/user_profile_provider.dart';
import 'providers/post_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'services/notification_service.dart';
import 'widgets/christmas_decoration.dart';
import 'widgets/christmas_bottom_nav_decoration.dart';
import 'package:timeago/timeago.dart' as timeago;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize timezone for scheduled notifications
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  
  // Initialize Notification Service
  await NotificationService().initialize();
  await NotificationService().requestPermissions();
  
  // Setup timeago locales
  timeago.setLocaleMessages('tr', timeago.TrMessages());
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => PomodoroProvider()),
      ],
      child: const MomentaApp(),
    ),
  );
}

class MomentaApp extends StatelessWidget {
  const MomentaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        ThemeData theme;
        switch (settingsProvider.themeMode) {
          case AppThemeMode.dark:
            theme = AppTheme.darkTheme;
            break;
          case AppThemeMode.amoled:
            theme = AppTheme.amoledTheme;
            break;
          case AppThemeMode.light:
            theme = AppTheme.lightTheme;
            break;
          case AppThemeMode.colorful:
            theme = AppTheme.colorfulTheme;
            break;
          case AppThemeMode.christmas:
            theme = AppTheme.christmasTheme;
            break;
        }

        return MaterialApp(
          title: 'Momenta',
          theme: theme,
          locale: settingsProvider.locale,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('tr'),
            Locale('de'),
          ],
          home: const SplashScreen(),
        );
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  late PageController _pageController;

  final List<Widget> _screens = const [
    HomeScreen(),
    HabitsScreen(),
    PomodoroScreen(),
    FeedScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isChristmas = Provider.of<SettingsProvider>(context).themeMode == AppThemeMode.christmas;

    Widget body = PageView(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      children: _screens,
    );

    // Eğer Christmas teması aktifse, dekorasyon ekle
    if (isChristmas) {
      body = ChristmasDecoration(child: body);
    }

    final bottomNav = BottomNavigationBar(
      currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.check_circle_outline),
            activeIcon: const Icon(Icons.check_circle),
            label: l10n.habits,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.timer_outlined),
            activeIcon: const Icon(Icons.timer),
            label: l10n.pomodoro,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people_outline),
            activeIcon: const Icon(Icons.people),
            label: l10n.feed,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      );

    return Scaffold(
      body: body,
      bottomNavigationBar: isChristmas
          ? ChristmasBottomNavDecoration(child: bottomNav)
          : bottomNav,
    );
  }
}
