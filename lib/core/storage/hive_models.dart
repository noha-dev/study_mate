import 'package:hive/hive.dart';
import 'dart:typed_data';

part 'hive_models.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.priority,
    required this.isCompleted,
    this.subjectId,
    this.subjectName,
    this.isGeneralTask = true,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String description;
  @HiveField(3)
  DateTime date;
  @HiveField(4)
  DateTime time;
  @HiveField(5)
  int priority;
  @HiveField(6)
  bool isCompleted;
  @HiveField(7)
  String? subjectId;
  @HiveField(8)
  String? subjectName;
  @HiveField(9)
  bool isGeneralTask;
}

@HiveType(typeId: 1)
class SubjectModel extends HiveObject {
  SubjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.colorValue,
    required this.sessions,
    required this.progress,
    this.icon = 'menu_book',
    this.createdAt,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String description;
  @HiveField(3)
  int colorValue;
  @HiveField(4)
  int sessions;
  @HiveField(5)
  double progress;
  @HiveField(6)
  String icon;
  @HiveField(7)
  DateTime? createdAt;
}

@HiveType(typeId: 2)
class PlannerSessionModel extends HiveObject {
  PlannerSessionModel({
    required this.id,
    required this.subject,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.priority,
    required this.isCompleted,
    this.notes = '',
    this.subjectId,
    this.subjectName,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String subject;
  @HiveField(2)
  String title;
  @HiveField(3)
  DateTime startTime;
  @HiveField(4)
  DateTime endTime;
  @HiveField(5)
  int priority;
  @HiveField(6)
  bool isCompleted;
  @HiveField(7)
  String notes;
  @HiveField(8)
  String? subjectId;
  @HiveField(9)
  String? subjectName;
}

@HiveType(typeId: 3)
class UserProfileModel extends HiveObject {
  UserProfileModel({
    required this.name,
    required this.email,
    required this.imagePath,
    required this.darkMode,
    required this.totalStudyHours,
    required this.completedTasks,
    required this.subjectsCount,
    required this.pomodoroSessions,
    this.imageBytes,
  });

  @HiveField(0)
  String name;
  @HiveField(1)
  String email;
  @HiveField(2)
  String? imagePath;
  @HiveField(3)
  bool darkMode;
  @HiveField(4)
  double totalStudyHours;
  @HiveField(5)
  int completedTasks;
  @HiveField(6)
  int subjectsCount;
  @HiveField(7)
  int pomodoroSessions;
  @HiveField(8)
  Uint8List? imageBytes;
}

@HiveType(typeId: 4)
class PomodoroModel extends HiveObject {
  PomodoroModel({
    required this.id,
    required this.focusDuration,
    required this.shortBreakDuration,
    required this.longBreakDuration,
    required this.currentSession,
    required this.completedSessions,
    required this.totalFocusTime,
    required this.currentMode,
    required this.isRunning,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  int focusDuration;
  @HiveField(2)
  int shortBreakDuration;
  @HiveField(3)
  int longBreakDuration;
  @HiveField(4)
  int currentSession;
  @HiveField(5)
  int completedSessions;
  @HiveField(6)
  int totalFocusTime;
  @HiveField(7)
  int currentMode;
  @HiveField(8)
  bool isRunning;
}

@HiveType(typeId: 7)
class PomodoroCompletionModel extends HiveObject {
  PomodoroCompletionModel({
    required this.id,
    required this.completedAt,
    required this.focusMinutes,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  DateTime completedAt;
  @HiveField(2)
  int focusMinutes;
}

@HiveType(typeId: 5)
class NotificationModel extends HiveObject {
  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String body;
  @HiveField(3)
  String type;
  @HiveField(4)
  DateTime createdAt;
  @HiveField(5)
  bool isRead;
}

@HiveType(typeId: 6)
class AchievementModel extends HiveObject {
  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
    this.unlockDate,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String description;
  @HiveField(3)
  bool isUnlocked;
  @HiveField(4)
  DateTime? unlockDate;
}
