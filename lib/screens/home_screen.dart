import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/christmas_decoration.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/christmas_decorative_widgets.dart';
import '../widgets/christmas_appbar_decoration.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
                  title: Text(l10n.appTitle),
                ),
              ),
            )
          : AppBar(
              title: Text(l10n.appTitle),
            ),
      body: Consumer<HabitProvider>(
        builder: (context, habitProvider, child) {
          final todayHabits = habitProvider.getTodayHabits();
          final totalMoments = habitProvider.getTotalMoments();
          final totalHabits = habitProvider.habits.length;

          final welcomeCard = Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hello,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  todayHabits.isEmpty && totalHabits > 0
                      ? l10n.allHabitsCompleted
                      : l10n.habitsWaitingToday(todayHabits.length),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card
                if (isChristmas)
                  ChristmasCard(child: welcomeCard)
                else
                  Card(child: welcomeCard),
                const SizedBox(height: 16),

                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: l10n.moments,
                        value: totalMoments.toString(),
                        icon: Icons.stars,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: l10n.habits,
                        value: totalHabits.toString(),
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Today's Habits
                Text(
                  l10n.todaysHabits,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                
                if (todayHabits.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 64,
                            color: Colors.green.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            totalHabits == 0
                                ? l10n.noHabitsYet
                                : l10n.allHabitsCompleted,
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...todayHabits.map((habit) {
                    final habitCard = ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          child: Icon(Icons.circle_outlined, 
                              color: Theme.of(context).colorScheme.primary),
                        ),
                        title: Text(habit.name),
                        subtitle: Text(habit.goalDescription),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              color: habit.currentStreak > 0
                                  ? Colors.orange
                                  : Colors.grey,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${habit.currentStreak}',
                              style: TextStyle(
                                color: habit.currentStreak > 0
                                    ? Colors.orange
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      onTap: () {
                        habitProvider.completeHabit(habit.id);
                      },
                    );
                    return isChristmas
                        ? ChristmasCard(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: habitCard,
                          )
                        : Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: habitCard,
                          );
                  }),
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
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
    
    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
    
    return isChristmas ? ChristmasCard(child: content) : Card(child: content);
  }
}

