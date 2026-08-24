import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/features/planner/domain/entities/session_entity.dart';
import 'package:study_mate/features/pomodoro/domain/entities/pomodoro_session.dart';
import 'package:study_mate/features/subjects/domain/entities/subject_entity.dart';
import 'package:study_mate/features/tasks/domain/entities/task_entity.dart';
import 'hive_models.dart';

class HiveBoxes {
  static const tasks = 'tasks';
  static const subjects = 'subjects';
  static const planner = 'planner_sessions';
  static const profile = 'profile';
  static const pomodoro = 'pomodoro';
  static const settings = 'settings';
  static const notifications = 'notifications';
  static const notificationSettings = 'notificationSettingsBox';
  static const achievements = 'achievements';
  static const auth = 'authBox';
  static const pomodoroHistory = 'pomodoro_history';
}

Future<void> initializeHive() async {
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TaskModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(SubjectModelAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(PlannerSessionModelAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(UserProfileModelAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(PomodoroModelAdapter());
  }
  if (!Hive.isAdapterRegistered(5)) {
    Hive.registerAdapter(NotificationModelAdapter());
  }
  if (!Hive.isAdapterRegistered(6)) {
    Hive.registerAdapter(AchievementModelAdapter());
  }
  if (!Hive.isAdapterRegistered(7)) {
    Hive.registerAdapter(PomodoroCompletionModelAdapter());
  }
  await _migrateNotifications();
  await _migrateNotificationSettings();
  await Future.wait([
    Hive.openBox<TaskModel>(HiveBoxes.tasks),
    Hive.openBox<SubjectModel>(HiveBoxes.subjects),
    Hive.openBox<PlannerSessionModel>(HiveBoxes.planner),
    Hive.openBox<UserProfileModel>(HiveBoxes.profile),
    Hive.openBox<PomodoroModel>(HiveBoxes.pomodoro),
    Hive.openBox<dynamic>(HiveBoxes.settings),
    Hive.openBox<NotificationModel>(HiveBoxes.notifications),
    Hive.openBox<bool>(HiveBoxes.notificationSettings),
    Hive.openBox<AchievementModel>(HiveBoxes.achievements),
    Hive.openBox<dynamic>(HiveBoxes.auth),
    Hive.openBox<PomodoroCompletionModel>(HiveBoxes.pomodoroHistory),
  ]);
}

Future<void> _migrateNotifications() async {
  if (Hive.isBoxOpen(HiveBoxes.notifications)) {
    await Hive.box<dynamic>(HiveBoxes.notifications).close();
  }
  final box = await Hive.openBox<dynamic>(HiveBoxes.notifications);
  final invalidKeys = box.keys
      .where((key) => box.get(key) is! NotificationModel)
      .toList();
  if (invalidKeys.isNotEmpty) await box.deleteAll(invalidKeys);
  await box.close();
}

Future<void> _migrateNotificationSettings() async {
  final legacy = await Hive.openBox<dynamic>(HiveBoxes.settings);
  final settings = await Hive.openBox<bool>(HiveBoxes.notificationSettings);
  for (final key in [
    'plannerReminders',
    'taskReminders',
    'achievementAlerts',
  ]) {
    final value = legacy.get(key);
    if (value is bool && !settings.containsKey(key))
      await settings.put(key, value);
    if (value is bool) await legacy.delete(key);
  }
  await settings.close();
  await legacy.close();
}

class HiveTaskRepository {
  Box<TaskModel> get _box => Hive.box<TaskModel>(HiveBoxes.tasks);

  Future<List<TaskEntity>> readAll() async =>
      _box.values.map(_toEntity).toList();
  Future<void> save(TaskEntity task) async => _box.put(task.id, _toModel(task));
  Future<void> delete(String id) async => _box.delete(id);

  TaskEntity _toEntity(TaskModel model) => TaskEntity(
    id: model.id,
    title: model.title,
    description: model.description,
    date: model.date,
    time: model.time,
    priority: TaskPriority
        .values[model.priority.clamp(0, TaskPriority.values.length - 1)],
    isCompleted: model.isCompleted,
    subjectId: model.subjectId,
    subjectName: model.subjectName,
  );
  TaskModel _toModel(TaskEntity task) => TaskModel(
    id: task.id,
    title: task.title,
    description: task.description,
    date: task.date,
    time: task.time,
    priority: task.priority.index,
    isCompleted: task.isCompleted,
    subjectId: task.subjectId,
    subjectName: task.subjectName,
    isGeneralTask: task.subjectId == null,
  );
}

class HiveSubjectRepository {
  Box<SubjectModel> get _box => Hive.box<SubjectModel>(HiveBoxes.subjects);
  Future<List<SubjectEntity>> readAll() async =>
      _box.values.map(_toEntity).toList();
  Future<void> save(SubjectEntity subject) async =>
      _box.put(subject.id, _toModel(subject));
  Future<void> delete(String id) async => _box.delete(id);
  SubjectEntity _toEntity(SubjectModel model) => SubjectEntity(
    id: model.id,
    name: model.name,
    description: model.description,
    color: Color(model.colorValue),
    sessions: model.sessions,
    progress: model.progress,
  );
  SubjectModel _toModel(SubjectEntity subject) => SubjectModel(
    id: subject.id,
    name: subject.name,
    description: subject.description,
    colorValue: subject.color.toARGB32(),
    sessions: subject.sessions,
    progress: subject.progress,
  );
}

class HivePlannerRepository {
  Box<PlannerSessionModel> get _box =>
      Hive.box<PlannerSessionModel>(HiveBoxes.planner);
  Future<List<SessionEntity>> readAll() async =>
      _box.values.map(_toEntity).toList();
  Future<void> save(SessionEntity session) async =>
      _box.put(session.id, _toModel(session));
  Future<void> delete(String id) async => _box.delete(id);
  SessionEntity _toEntity(PlannerSessionModel model) => SessionEntity(
    id: model.id,
    subject: model.subject,
    title: model.title,
    startTime: model.startTime,
    endTime: model.endTime,
    priority: SessionPriority
        .values[model.priority.clamp(0, SessionPriority.values.length - 1)],
    isCompleted: model.isCompleted,
    subjectId: model.subjectId,
  );
  PlannerSessionModel _toModel(SessionEntity session) => PlannerSessionModel(
    id: session.id,
    subject: session.subject,
    title: session.title,
    startTime: session.startTime,
    endTime: session.endTime,
    priority: session.priority.index,
    isCompleted: session.isCompleted,
    subjectId: session.subjectId,
    subjectName: session.subject,
  );
}

class HivePomodoroRepository {
  Box<PomodoroModel> get _box => Hive.box<PomodoroModel>(HiveBoxes.pomodoro);
  PomodoroSession read() {
    final model = _box.get('default');
    if (model == null) return PomodoroSession(id: 'default');
    return PomodoroSession(
      id: model.id,
      focusDuration: model.focusDuration,
      shortBreakDuration: model.shortBreakDuration,
      longBreakDuration: model.longBreakDuration,
      currentSession: model.currentSession,
      completedSessions: model.completedSessions,
      totalFocusTime: model.totalFocusTime,
      currentMode: PomodoroMode
          .values[model.currentMode.clamp(0, PomodoroMode.values.length - 1)],
      isRunning: false,
    );
  }

  Future<void> save(PomodoroSession session) async => _box.put(
    'default',
    PomodoroModel(
      id: session.id,
      focusDuration: session.focusDuration,
      shortBreakDuration: session.shortBreakDuration,
      longBreakDuration: session.longBreakDuration,
      currentSession: session.currentSession,
      completedSessions: session.completedSessions,
      totalFocusTime: session.totalFocusTime,
      currentMode: session.currentMode.index,
      isRunning: false,
    ),
  );

  Future<void> recordCompletion(int minutes) async {
    final box = Hive.box<PomodoroCompletionModel>(HiveBoxes.pomodoroHistory);
    final now = DateTime.now();
    final id = now.microsecondsSinceEpoch.toString();
    await box.put(
      id,
      PomodoroCompletionModel(id: id, completedAt: now, focusMinutes: minutes),
    );
  }

  List<PomodoroCompletionModel> history() => Hive.box<PomodoroCompletionModel>(
    HiveBoxes.pomodoroHistory,
  ).values.toList();
}

class HiveProfileRepository {
  Box<UserProfileModel> get _box =>
      Hive.box<UserProfileModel>(HiveBoxes.profile);
  UserProfileModel read() =>
      _box.get('default') ??
      UserProfileModel(
        name: 'Student',
        email: 'student@example.com',
        imagePath: null,
        imageBytes: null,
        darkMode: false,
        totalStudyHours: 0,
        completedTasks: 0,
        subjectsCount: 0,
        pomodoroSessions: 0,
      );
  Future<void> save(UserProfileModel profile) async =>
      _box.put('default', profile);
  bool readDarkMode() => read().darkMode;
  Future<void> saveDarkMode(bool value) async {
    final profile = read();
    profile.darkMode = value;
    await save(profile);
  }
}

class HiveNotificationRepository {
  Box<NotificationModel> get _box =>
      Hive.box<NotificationModel>(HiveBoxes.notifications);

  List<NotificationModel> readAll() =>
      _box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> save(NotificationModel notification) =>
      _box.put(notification.id, notification);
  Future<void> markRead(String id) async {
    final notification = _box.get(id);
    if (notification != null) {
      notification.isRead = true;
      await notification.save();
    }
  }

  Future<void> delete(String id) => _box.delete(id);

  int get unreadCount => _box.values.where((item) => !item.isRead).length;
}

class HiveAchievementRepository {
  Box<AchievementModel> get _box =>
      Hive.box<AchievementModel>(HiveBoxes.achievements);
  List<AchievementModel> readAll() => _box.values.toList();
  Future<void> save(AchievementModel achievement) =>
      _box.put(achievement.id, achievement);
}
