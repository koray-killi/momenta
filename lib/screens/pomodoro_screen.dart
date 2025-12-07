import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../widgets/christmas_decoration.dart';
import '../providers/pomodoro_provider.dart';
import '../widgets/christmas_decorative_widgets.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _showDurationDialog(BuildContext context, PomodoroProvider pomodoro, bool isWorkDuration) async {
    if (pomodoro.isRunning) return;
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final currentValue = isWorkDuration ? pomodoro.workMinutes : pomodoro.breakMinutes;

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => _DurationDialog(
        title: isWorkDuration ? l10n.workInterval : l10n.breakInterval,
        initialValue: currentValue,
        minutesLabel: l10n.minutes,
        cancelLabel: l10n.cancel,
        saveLabel: l10n.save,
      ),
    );
      
    if (!mounted) return;
    
    if (result != null) {
      if (isWorkDuration) {
        pomodoro.setWorkMinutes(result);
      } else {
        pomodoro.setBreakMinutes(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
    
    return Consumer<PomodoroProvider>(
      builder: (context, pomodoro, child) {
        final scaffold = Scaffold(
          backgroundColor: isChristmas ? Colors.transparent : null,
          appBar: AppBar(
            title: Text(l10n.pomodoroTimer),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // Session type indicator
                  Text(
                    pomodoro.isWorkSession ? 'Çalışma Zamanı' : 'Mola Zamanı',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 40),

                // Timer display with circular progress
                SizedBox(
                  width: 250,
                  height: 250,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Background circle
                      Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.surface,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                      ),
                      // Smooth progress indicator
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 100),
                        curve: Curves.linear,
                        tween: Tween<double>(
                          begin: 0,
                          end: 1 - (pomodoro.currentSeconds / (pomodoro.isWorkSession ? pomodoro.workMinutes * 60 : pomodoro.breakMinutes * 60)),
                        ),
                        builder: (context, value, child) => SizedBox(
                          width: 250,
                          height: 250,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      // Timer text
                      Text(
                        pomodoro.formatTime(),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Control buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: pomodoro.isRunning ? pomodoro.stopTimer : pomodoro.startTimer,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 14,
                        ),
                      ),
                      child: Text(
                        pomodoro.isRunning ? l10n.stop : l10n.start,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: pomodoro.resetTimer,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 14,
                        ),
                      ),
                      child: Text(
                        l10n.reset,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
            const SizedBox(height: 32),

            // Settings
            Builder(
              builder: (context) {
                final settingsProvider = Provider.of<SettingsProvider>(context);
                final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                
                final cardContent = Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Ayarlar',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.workInterval),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: pomodoro.isRunning ? null : pomodoro.decrementWorkMinutes,
                            ),
                            InkWell(
                              onTap: pomodoro.isRunning ? null : () => _showDurationDialog(context, pomodoro, true),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Text(
                                  '${pomodoro.workMinutes} ${l10n.minutes}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: pomodoro.isRunning ? null : pomodoro.incrementWorkMinutes,
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.breakInterval),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: pomodoro.isRunning ? null : pomodoro.decrementBreakMinutes,
                            ),
                            InkWell(
                              onTap: pomodoro.isRunning ? null : () => _showDurationDialog(context, pomodoro, false),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Text(
                                  '${pomodoro.breakMinutes} ${l10n.minutes}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: pomodoro.isRunning ? null : pomodoro.incrementBreakMinutes,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
              
              return isChristmas 
                ? ChristmasCard(child: cardContent)
                : Card(child: cardContent);
              },
            ),
            const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        
        if (isChristmas) {
          return Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: ChristmasDecoration(child: scaffold),
          );
        }
        return scaffold;
      },
    );
  }
}

class _DurationDialog extends StatefulWidget {
  final String title;
  final int initialValue;
  final String minutesLabel;
  final String cancelLabel;
  final String saveLabel;

  const _DurationDialog({
    required this.title,
    required this.initialValue,
    required this.minutesLabel,
    required this.cancelLabel,
    required this.saveLabel,
  });

  @override
  State<_DurationDialog> createState() => _DurationDialogState();
}

class _DurationDialogState extends State<_DurationDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validateAndClose(BuildContext context, int? parsed) {
    if (parsed == null || parsed <= 0) {
      return;
    }
    if (parsed > 360) {
      setState(() {
        _errorText = 'Maksimum 360 dakika girebilirsiniz';
      });
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(
          suffix: Text(widget.minutesLabel),
          border: const OutlineInputBorder(),
          errorText: _errorText,
        ),
        onChanged: (value) {
          if (_errorText != null) {
            setState(() {
              _errorText = null;
            });
          }
        },
        onSubmitted: (value) {
          final parsed = int.tryParse(value);
          _validateAndClose(context, parsed);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        TextButton(
          onPressed: () {
            final parsed = int.tryParse(_controller.text);
            _validateAndClose(context, parsed);
          },
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}

