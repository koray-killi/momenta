import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

class PomodoroProvider extends ChangeNotifier {
  int _workMinutes = 25;
  int _breakMinutes = 5;
  int _currentSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isWorkSession = true;
  Timer? _timer;
  final NotificationService _notificationService = NotificationService();
  
  // Getters
  int get workMinutes => _workMinutes;
  int get breakMinutes => _breakMinutes;
  int get currentSeconds => _currentSeconds;
  bool get isRunning => _isRunning;
  bool get isWorkSession => _isWorkSession;
  
  // Setters
  void setWorkMinutes(int minutes) {
    if (!_isRunning && minutes >= 1 && minutes <= 360) {
      _workMinutes = minutes;
      if (_isWorkSession) {
        _currentSeconds = _workMinutes * 60;
      }
      notifyListeners();
    }
  }
  
  void setBreakMinutes(int minutes) {
    if (!_isRunning && minutes >= 1 && minutes <= 360) {
      _breakMinutes = minutes;
      if (!_isWorkSession) {
        _currentSeconds = _breakMinutes * 60;
      }
      notifyListeners();
    }
  }
  
  void incrementWorkMinutes() {
    if (!_isRunning && _workMinutes < 360) {
      _workMinutes++;
      if (_isWorkSession) {
        _currentSeconds = _workMinutes * 60;
      }
      notifyListeners();
    }
  }
  
  void decrementWorkMinutes() {
    if (!_isRunning && _workMinutes > 1) {
      _workMinutes--;
      if (_isWorkSession) {
        _currentSeconds = _workMinutes * 60;
      }
      notifyListeners();
    }
  }
  
  void incrementBreakMinutes() {
    if (!_isRunning && _breakMinutes < 360) {
      _breakMinutes++;
      if (!_isWorkSession) {
        _currentSeconds = _breakMinutes * 60;
      }
      notifyListeners();
    }
  }
  
  void decrementBreakMinutes() {
    if (!_isRunning && _breakMinutes > 1) {
      _breakMinutes--;
      if (!_isWorkSession) {
        _currentSeconds = _breakMinutes * 60;
      }
      notifyListeners();
    }
  }
  
  void startTimer() {
    if (_isRunning) return;
    
    _isRunning = true;
    notifyListeners();
    
    // Show notification when starting
    _notificationService.showPomodoroNotification(
      isWorkSession: _isWorkSession,
      minutes: _isWorkSession ? _workMinutes : _breakMinutes,
    );
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentSeconds > 0) {
        _currentSeconds--;
        notifyListeners();
      } else {
        _onTimerComplete();
      }
    });
  }
  
  void stopTimer() {
    _isRunning = false;
    _timer?.cancel();
    notifyListeners();
  }
  
  void resetTimer() {
    stopTimer();
    _currentSeconds = _isWorkSession ? _workMinutes * 60 : _breakMinutes * 60;
    notifyListeners();
  }
  
  void _onTimerComplete() {
    stopTimer();
    
    final wasWorkSession = _isWorkSession;
    _isWorkSession = !_isWorkSession;
    _currentSeconds = _isWorkSession ? _workMinutes * 60 : _breakMinutes * 60;
    
    // Show completion notification
    _notificationService.showPomodoroCompleteNotification(
      wasWorkSession: wasWorkSession,
    );
    
    notifyListeners();
  }
  
  String formatTime() {
    final minutes = _currentSeconds ~/ 60;
    final seconds = _currentSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
