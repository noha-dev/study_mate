import 'package:study_mate/features/pomodoro/domain/entities/pomodoro_session.dart';

abstract class PomodoroState {}

class PomodoroInitial extends PomodoroState {}

class PomodoroLoading extends PomodoroState {}

class PomodoroRunning extends PomodoroState {
  final PomodoroSession session;
  final int remainingSeconds;
  PomodoroRunning(this.session, this.remainingSeconds);
}

class PomodoroPaused extends PomodoroState {
  final PomodoroSession session;
  final int remainingSeconds;
  PomodoroPaused(this.session, this.remainingSeconds);
}

class PomodoroCompleted extends PomodoroState {}

class PomodoroUpdated extends PomodoroState {}

class PomodoroError extends PomodoroState {
  final String message;
  PomodoroError(this.message);
}

class StatisticsLoaded extends PomodoroState {
  final Map<String, dynamic> stats;
  StatisticsLoaded(this.stats);
}
