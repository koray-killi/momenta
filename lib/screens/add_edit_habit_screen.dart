import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/habit.dart';
import '../models/habit_category.dart';
import '../providers/habit_provider.dart';

class AddEditHabitScreen extends StatefulWidget {
  final Habit? habit;

  const AddEditHabitScreen({super.key, this.habit});

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  
  List<String> _categories = [];
  String _frequency = 'daily';
  bool _reminderEnabled = false;
  bool _aiMessagesEnabled = false;
  int _priority = 3;
  TimeOfDay? _reminderTime;
  bool _isSaving = false;

  bool get isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _descriptionController = TextEditingController(text: widget.habit?.goalDescription ?? '');
    
    if (widget.habit != null) {
      _categories = List.from(widget.habit!.categories);
      _frequency = widget.habit!.checkFrequency;
      _reminderEnabled = widget.habit!.reminderEnabled;
      _aiMessagesEnabled = widget.habit!.aiMessagesEnabled;
      _priority = widget.habit!.priority;
      
      // Parse reminder time if exists
      if (widget.habit!.targetTime != null) {
        final parts = widget.habit!.targetTime!.split(':');
        if (parts.length == 2) {
          _reminderTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _reminderTime = picked;
      });
    }
  }

  void _removeCategory(String category) {
    setState(() {
      _categories.remove(category);
    });
  }

  Future<void> _saveHabit() async {
    if (_formKey.currentState!.validate()) {
      if (_isSaving) return; // Prevent duplicate saves
      
      setState(() {
        _isSaving = true;
      });
      
      try {
        final habitProvider = Provider.of<HabitProvider>(context, listen: false);
        
        // Format reminder time
        String? targetTime;
        if (_reminderEnabled) {
          // Eğer reminder açıksa ama saat seçilmemişse varsayılan 09:00 kullan
          final time = _reminderTime ?? const TimeOfDay(hour: 9, minute: 0);
          targetTime = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
          print('DEBUG: Reminder enabled, targetTime: $targetTime');
        } else {
          print('DEBUG: Reminder disabled');
        }
        
        if (isEditing) {
        final updatedHabit = widget.habit!.copyWith(
          name: _nameController.text,
          goalDescription: _descriptionController.text,
          categories: _categories,
          checkFrequency: _frequency,
          reminderEnabled: _reminderEnabled,
          aiMessagesEnabled: _aiMessagesEnabled,
          priority: _priority,
          targetTime: targetTime,
        );
        await habitProvider.updateHabit(updatedHabit);
      } else {
        final newHabit = Habit(
          id: habitProvider.createHabitId(),
          userId: 'user_1',
          name: _nameController.text,
          categories: _categories,
          goalDescription: _descriptionController.text,
          checkFrequency: _frequency,
          reminderEnabled: _reminderEnabled,
          aiMessagesEnabled: _aiMessagesEnabled,
          priority: _priority,
          targetTime: targetTime,
          createdAt: DateTime.now(),
        );
        await habitProvider.addHabit(newHabit);
      }
      
      if (mounted) {
        print('DEBUG: Save successful, popping screen');
        Navigator.pop(context);
      }
      } catch (e) {
        print('DEBUG ERROR saving habit: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  Future<void> _deleteHabit() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteHabitConfirm ?? 'Are you sure you want to delete this habit?'),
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
      await habitProvider.deleteHabit(widget.habit!.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editHabit : l10n.addHabit),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteHabit,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Habit Name
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.habitName,
                prefixIcon: const Icon(Icons.label),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen alışkanlık adı girin';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: l10n.goalOrDescription,
                prefixIcon: const Icon(Icons.description),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen açıklama girin';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Categories
            Text(
              l10n.category,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            
            // Quick category selection with Wrap
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitCategory.values.map((category) {
                final isSelected = _categories.contains(category.displayName);
                
                return FilterChip(
                  label: Text(category.displayWithEmoji),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        if (category == HabitCategory.custom) {
                          // Show dialog for custom category
                          showDialog(
                            context: context,
                            builder: (context) {
                              final customController = TextEditingController();
                              return AlertDialog(
                                title: Text(l10n.customCategory ?? 'Custom Category'),
                                content: TextField(
                                  controller: customController,
                                  decoration: InputDecoration(
                                    hintText: l10n.categoryName ?? 'Category name',
                                  ),
                                  autofocus: true,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(l10n.cancel),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      if (customController.text.isNotEmpty) {
                                        setState(() {
                                          _categories.add(customController.text);
                                        });
                                      }
                                      Navigator.pop(context);
                                    },
                                    child: Text(l10n.add ?? 'Add'),
                                  ),
                                ],
                              );
                            },
                          );
                        } else {
                          _categories.add(category.displayName);
                        }
                      } else {
                        _categories.remove(category.displayName);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 8),
            if (_categories.isNotEmpty)
              Wrap(
                spacing: 8,
                children: _categories.map((category) {
                  return Chip(
                    label: Text(category),
                    onDeleted: () => _removeCategory(category),
                  );
                }).toList(),
              ),
            const SizedBox(height: 16),

            // Frequency
            Text(
              l10n.checkFrequency,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'daily',
                  label: Text(l10n.daily),
                  icon: const Icon(Icons.today),
                ),
                ButtonSegment(
                  value: 'weekly',
                  label: Text(l10n.weekly),
                  icon: const Icon(Icons.date_range),
                ),
                ButtonSegment(
                  value: 'monthly',
                  label: Text(l10n.monthly),
                  icon: const Icon(Icons.calendar_month),
                ),
              ],
              selected: {_frequency},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _frequency = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 16),

            // Priority
            Text(
              '${l10n.priority}: $_priority',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: _priority.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: _priority.toString(),
              onChanged: (value) {
                setState(() {
                  _priority = value.round();
                });
              },
            ),
            const SizedBox(height: 16),

            // Reminder
            SwitchListTile(
              title: Text(l10n.reminderEnabled),
              subtitle: _reminderEnabled && _reminderTime != null
                  ? Text('Hatırlatıcı: ${_reminderTime!.format(context)}')
                  : _reminderEnabled
                      ? const Text('Hatırlatıcı: 09:00 (Varsayılan)')
                      : null,
              value: _reminderEnabled,
              onChanged: (value) {
                setState(() {
                  _reminderEnabled = value;
                  // Reminder açıldığında varsayılan saat ata
                  if (value && _reminderTime == null) {
                    _reminderTime = const TimeOfDay(hour: 9, minute: 0);
                  }
                });
              },
            ),
            
            if (_reminderEnabled)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: OutlinedButton.icon(
                  onPressed: _selectReminderTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(_reminderTime != null
                      ? 'Saat: ${_reminderTime!.format(context)}'
                      : 'Hatırlatıcı Saati Seç'),
                ),
              ),

            // AI Messages
            SwitchListTile(
              title: Text(l10n.aiMessage),
              value: _aiMessagesEnabled,
              onChanged: (value) {
                setState(() {
                  _aiMessagesEnabled = value;
                });
              },
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isSaving ? null : _saveHabit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving 
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
