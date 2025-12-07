import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import 'christmas_decorative_widgets.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback? onUncomplete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onComplete,
    this.onUncomplete,
  });

  bool get isCompletedToday {
    if (habit.lastCompletedAt == null) return false;
    final now = DateTime.now();
    final lastDate = habit.lastCompletedAt!;
    return lastDate.year == now.year &&
        lastDate.month == now.month &&
        lastDate.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;

    final cardChild = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Complete button
            GestureDetector(
              onTap: () {
                if (isCompletedToday && onUncomplete != null) {
                  onUncomplete!();
                } else if (!isCompletedToday) {
                  onComplete();
                }
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompletedToday
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surface,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: isCompletedToday
                    ? const Icon(Icons.check, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 16),

            // Habit info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    habit.goalDescription,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: habit.categories.map((category) {
                      return Chip(
                        label: Text(
                          category,
                          style: const TextStyle(fontSize: 11),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Streak info
            Column(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: habit.currentStreak > 0 ? Colors.orange : Colors.grey,
                  size: 32,
                ),
                Text(
                  '${habit.currentStreak}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: habit.currentStreak > 0
                        ? Colors.orange
                        : Colors.grey,
                  ),
                ),
                Text(l10n.days, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );

    if (isChristmas) {
      return ChristmasCard(
        margin: const EdgeInsets.only(bottom: 12),
        child: cardChild,
      );
    }

    return Card(margin: const EdgeInsets.only(bottom: 12), child: cardChild);
  }
}
