import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../l10n/app_localizations.dart';
import '../services/notification_service.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> with SingleTickerProviderStateMixin {
  int _workMinutes = 25;
  int _breakMinutes = 5;
  int _currentSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isWorkSession = true;
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final NotificationService _notificationService = NotificationService();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    await _notificationService.requestPermissions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });

    // Show notification when starting
    _notificationService.showPomodoroNotification(
      isWorkSession: _isWorkSession,
      minutes: _isWorkSession ? _workMinutes : _breakMinutes,
    );

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        if (_currentSeconds > 0) {
          // Update only every second for the counter
          if (timer.tick % 10 == 0) {
            _currentSeconds--;
          }
        } else {
          _onTimerComplete();
        }
      });
    });
  }

  void _stopTimer() {
    setState(() {
      _isRunning = false;
    });
    _timer?.cancel();
  }

  void _resetTimer() {
    _stopTimer();
    setState(() {
      _currentSeconds = _isWorkSession ? _workMinutes * 60 : _breakMinutes * 60;
    });
  }

  void _onTimerComplete() {
    _stopTimer();
    _playSound();
    
    final wasWorkSession = _isWorkSession;
    
    setState(() {
      _isWorkSession = !_isWorkSession;
      _currentSeconds = _isWorkSession ? _workMinutes * 60 : _breakMinutes * 60;
    });

    // Show completion notification
    _notificationService.showPomodoroCompleteNotification(
      wasWorkSession: wasWorkSession,
    );

    _showCompletionDialog();
  }

  void _playSound() {
    // Basit bir ses çalma (asset gerekli)
    // _audioPlayer.play(AssetSource('sounds/timer_complete.mp3'));
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isWorkSession ? 'Mola Bitti!' : 'Çalışma Süresi Tamamlandı!'),
        content: Text(
          _isWorkSession
              ? 'Çalışmaya hazır mısın?'
              : 'Harika çalışma! Mola zamanı.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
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
                _isWorkSession ? 'Çalışma Zamanı' : 'Mola Zamanı',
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
                      end: 1 - (_currentSeconds / (_isWorkSession ? _workMinutes * 60 : _breakMinutes * 60)),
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
                    _formatTime(_currentSeconds),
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
                  onPressed: _isRunning ? _stopTimer : _startTimer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                  ),
                  child: Text(
                    _isRunning ? l10n.stop : l10n.start,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _resetTimer,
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
            Card(
              child: Padding(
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
                              onPressed: _isRunning
                                  ? null
                                  : () {
                                      if (_workMinutes > 1) {
                                        setState(() {
                                          _workMinutes--;
                                          if (_isWorkSession) {
                                            _currentSeconds = _workMinutes * 60;
                                          }
                                        });
                                      }
                                    },
                            ),
                            Text(
                              '$_workMinutes ${l10n.minutes}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _isRunning
                                  ? null
                                  : () {
                                      setState(() {
                                        _workMinutes++;
                                        if (_isWorkSession) {
                                          _currentSeconds = _workMinutes * 60;
                                        }
                                      });
                                    },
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
                              onPressed: _isRunning
                                  ? null
                                  : () {
                                      if (_breakMinutes > 1) {
                                        setState(() {
                                          _breakMinutes--;
                                          if (!_isWorkSession) {
                                            _currentSeconds = _breakMinutes * 60;
                                          }
                                        });
                                      }
                                    },
                            ),
                            Text(
                              '$_breakMinutes ${l10n.minutes}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _isRunning
                                  ? null
                                  : () {
                                      setState(() {
                                        _breakMinutes++;
                                        if (!_isWorkSession) {
                                          _currentSeconds = _breakMinutes * 60;
                                        }
                                      });
                                    },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      ),
    );
  }
}

