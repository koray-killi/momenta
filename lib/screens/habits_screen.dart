import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/christmas_decoration.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/habit_card.dart';
import '../widgets/christmas_decorative_widgets.dart';
import '../widgets/christmas_appbar_decoration.dart';
import 'add_edit_habit_screen.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final Set<String> _selectedHabitIds = {};
  bool _isSelectionMode = false;

  void _toggleSelection(String habitId) {
    setState(() {
      if (_selectedHabitIds.contains(habitId)) {
        _selectedHabitIds.remove(habitId);
        if (_selectedHabitIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedHabitIds.add(habitId);
      }
    });
  }

  void _deleteSelected(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteMultipleHabits(_selectedHabitIds.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final habitProvider = Provider.of<HabitProvider>(context, listen: false);
      for (final habitId in _selectedHabitIds) {
        await habitProvider.deleteHabit(habitId);
      }
      setState(() {
        _selectedHabitIds.clear();
        _isSelectionMode = false;
      });
    }
  }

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
                  title: Text(_isSelectionMode 
                    ? '${_selectedHabitIds.length} ${l10n.selected}'
                    : l10n.habits),
                  leading: _isSelectionMode
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _selectedHabitIds.clear();
                            _isSelectionMode = false;
                          });
                        },
                      )
                    : null,
                  actions: [
                    if (_isSelectionMode) ...[
                      if (_selectedHabitIds.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteSelected(context),
                        ),
                    ] else
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddEditHabitScreen(),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            )
          : AppBar(
              title: Text(_isSelectionMode 
                ? '${_selectedHabitIds.length} ${l10n.selected}'
                : l10n.habits),
              leading: _isSelectionMode
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _selectedHabitIds.clear();
                        _isSelectionMode = false;
                      });
                    },
                  )
                : null,
              actions: [
          if (_isSelectionMode) ...[
            if (_selectedHabitIds.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _deleteSelected(context),
              ),
          ] else
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditHabitScreen(),
                  ),
                );
              },
            ),
        ],
      ),
      body: Consumer<HabitProvider>(
        builder: (context, habitProvider, child) {
          final habits = habitProvider.habits;
          
          if (habits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.addHabit,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: habits.length,
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    final isSelected = _selectedHabitIds.contains(habit.id);
                    
                    return GestureDetector(
                      onLongPress: () {
                        setState(() {
                          _isSelectionMode = true;
                          _toggleSelection(habit.id);
                        });
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Stack(
                          children: [
                            HabitCard(
                              habit: habit,
                              onTap: () {
                                if (_isSelectionMode) {
                                  _toggleSelection(habit.id);
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddEditHabitScreen(habit: habit),
                                    ),
                                  );
                                }
                              },
                              onComplete: () {
                                if (!_isSelectionMode) {
                                  habitProvider.completeHabit(habit.id);
                                }
                              },
                              onUncomplete: () {
                                if (!_isSelectionMode) {
                                  habitProvider.uncompleteHabit(habit.id);
                                }
                              },
                            ),
                            if (_isSelectionMode)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Checkbox(
                                  value: isSelected,
                                  onChanged: (value) {
                                    _toggleSelection(habit.id);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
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
