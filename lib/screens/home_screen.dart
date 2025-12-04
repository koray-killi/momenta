import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/habit_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
      ),
      body: Consumer<HabitProvider>(
        builder: (context, habitProvider, child) {
          final todayHabits = habitProvider.getTodayHabits();
          final totalMoments = habitProvider.getTotalMoments();
          final totalHabits = habitProvider.habits.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Merhaba! 👋',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          todayHabits.isEmpty && totalHabits > 0
                              ? 'Tüm alışkanlıklar tamamlandı! 🎉'
                              : 'Bugün ${todayHabits.length} alışkanlık seni bekliyor',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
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
                  'Bugünün Alışkanlıkları',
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
                                ? 'Henüz alışkanlık eklemediniz'
                                : 'Tüm alışkanlıklar tamamlandı! 🎉',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...habitProvider.habits.map((habit) {
                    final isCompletedToday = habit.lastCompletedAt != null &&
                        habit.lastCompletedAt!.year == DateTime.now().year &&
                        habit.lastCompletedAt!.month == DateTime.now().month &&
                        habit.lastCompletedAt!.day == DateTime.now().day;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isCompletedToday
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surface,
                          child: isCompletedToday
                              ? const Icon(Icons.check, color: Colors.white)
                              : Icon(Icons.circle_outlined, 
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
                          if (isCompletedToday) {
                            habitProvider.uncompleteHabit(habit.id);
                          } else {
                            habitProvider.completeHabit(habit.id);
                          }
                        },
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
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
    return Card(
      child: Padding(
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
      ),
    );
  }
}

