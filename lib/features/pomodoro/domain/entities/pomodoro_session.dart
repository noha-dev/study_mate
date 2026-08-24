enum PomodoroMode { focus, shortBreak, longBreak }

class PomodoroSession {
  final String id;
  final int focusDuration; // minutes
  final int shortBreakDuration;
  final int longBreakDuration;
  final int currentSession;
  final int completedSessions;
  final int totalFocusTime; // minutes
  final PomodoroMode currentMode;
  final bool isRunning;

  PomodoroSession({
    required this.id,
    this.focusDuration = 25,
    this.shortBreakDuration = 5,
    this.longBreakDuration = 15,
    this.currentSession = 0,
    this.completedSessions = 0,
    this.totalFocusTime = 0,
    this.currentMode = PomodoroMode.focus,
    this.isRunning = false,
  });

  PomodoroSession copyWith({
    String? id,
    int? focusDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    int? currentSession,
    int? completedSessions,
    int? totalFocusTime,
    PomodoroMode? currentMode,
    bool? isRunning,
  }) {
    return PomodoroSession(
      id: id ?? this.id,
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreakDuration: shortBreakDuration ?? this.shortBreakDuration,
      longBreakDuration: longBreakDuration ?? this.longBreakDuration,
      currentSession: currentSession ?? this.currentSession,
      completedSessions: completedSessions ?? this.completedSessions,
      totalFocusTime: totalFocusTime ?? this.totalFocusTime,
      currentMode: currentMode ?? this.currentMode,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}
