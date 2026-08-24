import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/features/pomodoro/domain/entities/pomodoro_session.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/services/notification_service.dart';
import 'pomodoro_state.dart';

class PomodoroCubit extends Cubit<PomodoroState> {
  PomodoroSession _session = PomodoroSession(id: 'default');
  Timer? _timer;
  int _remainingSeconds = 0;
  final HivePomodoroRepository _repository;

  PomodoroCubit({HivePomodoroRepository? repository})
    : _repository = repository ?? HivePomodoroRepository(),
      super(PomodoroInitial()) {
    _session = _repository.read();
  }

  Future<void> _persist() => _repository.save(_session);

  void _startTimerForMode(PomodoroMode mode) {
    final minutes = mode == PomodoroMode.focus
        ? _session.focusDuration
        : mode == PomodoroMode.shortBreak
        ? _session.shortBreakDuration
        : _session.longBreakDuration;
    _remainingSeconds = minutes * 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _remainingSeconds -= 1;
      if (_remainingSeconds <= 0) {
        t.cancel();
        completeSession();
      } else {
        emit(PomodoroRunning(_session, _remainingSeconds));
      }
    });
    emit(PomodoroRunning(_session, _remainingSeconds));
  }

  void startTimer() {
    _startTimerForMode(_session.currentMode);
    _session = _session.copyWith(isRunning: true);
  }

  void pauseTimer() {
    _timer?.cancel();
    emit(PomodoroPaused(_session, _remainingSeconds));
  }

  void resumeTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _remainingSeconds -= 1;
      if (_remainingSeconds <= 0) {
        t.cancel();
        completeSession();
      } else {
        emit(PomodoroRunning(_session, _remainingSeconds));
      }
    });
    emit(PomodoroRunning(_session, _remainingSeconds));
  }

  void resetTimer() {
    _timer?.cancel();
    _session = _session.copyWith(isRunning: false);
    _persist();
    emit(PomodoroInitial());
  }

  void skipSession() {
    _timer?.cancel();
    emit(PomodoroUpdated());
  }

  void changeMode(PomodoroMode mode) {
    _session = _session.copyWith(currentMode: mode);
    _persist();
    emit(PomodoroUpdated());
  }

  Future<void> completeSession() async {
    _timer?.cancel();
    _session = _session.copyWith(
      completedSessions: _session.completedSessions + 1,
      totalFocusTime: _session.totalFocusTime + (_session.focusDuration),
    );
    _persist();
    if (_session.currentMode == PomodoroMode.focus) {
      _repository.recordCompletion(_session.focusDuration);
      await HiveNotificationRepository().save(
        NotificationModel(
          id: 'pomodoro_${DateTime.now().microsecondsSinceEpoch}',
          title: 'Focus Session Completed',
          body: '${_session.focusDuration} minutes of focused study completed.',
          type: 'pomodoro',
          createdAt: DateTime.now(),
        ),
      );
      await NotificationService.instance.show(
        title: 'Focus Session Completed',
        body: 'Great work. Your focus session is complete.',
      );
    }
    emit(PomodoroCompleted());
  }

  void updateSettings({int? focus, int? shortBreak, int? longBreak}) {
    _session = _session.copyWith(
      focusDuration: focus ?? _session.focusDuration,
      shortBreakDuration: shortBreak ?? _session.shortBreakDuration,
      longBreakDuration: longBreak ?? _session.longBreakDuration,
    );
    _persist();
    emit(PomodoroUpdated());
  }

  void loadStatistics() {
    final stats = {
      'thisWeekFocus': 150,
      'sessionsCompleted': _session.completedSessions,
    };
    emit(StatisticsLoaded(stats));
  }
}
