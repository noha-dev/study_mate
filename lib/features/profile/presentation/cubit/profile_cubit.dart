import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/services/notification_service.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final HiveProfileRepository _repository;

  ProfileCubit({HiveProfileRepository? repository})
    : _repository = repository ?? HiveProfileRepository(),
      super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    final profile = _repository.read();
    final tasks = await HiveTaskRepository().readAll();
    final subjects = await HiveSubjectRepository().readAll();
    final sessions = await HivePlannerRepository().readAll();
    final pomodoro = HivePomodoroRepository().read();
    final completedTasks = tasks.where((task) => task.isCompleted).length;
    final plannerHours = sessions
        .where((session) => session.isCompleted)
        .fold<double>(
          0,
          (sum, session) => sum + session.duration.inMinutes / 60,
        );
    final studyHours = plannerHours + pomodoro.totalFocusTime / 60;
    final achievements = await _updateAchievements(
      completedTasks,
      subjects.length,
      studyHours,
      pomodoro.completedSessions,
    );
    emit(
      ProfileLoaded(
        name: profile.name,
        email: profile.email,
        totalStudyHours: studyHours,
        completedTasks: completedTasks,
        subjectsCount: subjects.length,
        pomodoroSessions: pomodoro.completedSessions,
        darkMode: profile.darkMode,
        imagePath: profile.imagePath,
        imageBytes: profile.imageBytes,
        achievements: achievements,
      ),
    );
  }

  Future<List<AchievementView>> _updateAchievements(
    int tasks,
    int subjects,
    double hours,
    int pomodoros,
  ) async {
    final definitions = [
      (
        'task_starter',
        'Task Starter',
        'Complete your first task',
        tasks >= 1,
        '${tasks.clamp(0, 1)} / 1',
      ),
      (
        'tasks_10',
        '10 Tasks Completed',
        'Complete ten tasks',
        tasks >= 10,
        '${tasks.clamp(0, 10)} / 10',
      ),
      (
        'tasks_50',
        '50 Tasks Completed',
        'Complete fifty tasks',
        tasks >= 50,
        '${tasks.clamp(0, 50)} / 50',
      ),
      (
        'tasks_100',
        '100 Tasks Completed',
        'Complete one hundred tasks',
        tasks >= 100,
        '${tasks.clamp(0, 100)} / 100',
      ),
      (
        'hours_5',
        'Study Beginner',
        'Study for five hours',
        hours >= 5,
        '${hours.toStringAsFixed(1)} / 5h',
      ),
      (
        'hours_25',
        'Dedicated Learner',
        'Study for twenty-five hours',
        hours >= 25,
        '${hours.toStringAsFixed(1)} / 25h',
      ),
      (
        'hours_100',
        'Study Master',
        'Study for one hundred hours',
        hours >= 100,
        '${hours.toStringAsFixed(1)} / 100h',
      ),
      (
        'subjects_5',
        'Subject Explorer',
        'Create five subjects',
        subjects >= 5,
        '${subjects.clamp(0, 5)} / 5',
      ),
      (
        'pomodoro_50',
        'Productivity Machine',
        'Complete fifty focus sessions',
        pomodoros >= 50,
        '${pomodoros.clamp(0, 50)} / 50',
      ),
    ];
    final repository = HiveAchievementRepository();
    final existing = {for (final item in repository.readAll()) item.id: item};
    final result = <AchievementView>[];
    for (final definition in definitions) {
      final old = existing[definition.$1];
      final unlocked = old?.isUnlocked == true || definition.$4;
      final model =
          old ??
          AchievementModel(
            id: definition.$1,
            title: definition.$2,
            description: definition.$3,
            isUnlocked: false,
          );
      if (unlocked && !model.isUnlocked) {
        model.isUnlocked = true;
        model.unlockDate = DateTime.now();
        if (Hive.box<bool>(
              HiveBoxes.notificationSettings,
            ).get('achievementAlerts', defaultValue: true) ==
            true) {
          await HiveNotificationRepository().save(
            NotificationModel(
              id: 'achievement_${model.id}',
              title: 'Achievement Unlocked',
              body: '${model.title} achieved.',
              type: 'achievement',
              createdAt: DateTime.now(),
            ),
          );
          await NotificationService.instance.show(
            title: 'Achievement Unlocked',
            body: '${model.title} achieved.',
          );
        }
      }
      await repository.save(model);
      result.add(
        AchievementView(
          id: model.id,
          title: model.title,
          description: model.description,
          isUnlocked: model.isUnlocked,
          unlockDate: model.unlockDate,
          progress: model.isUnlocked ? '' : definition.$5,
        ),
      );
    }
    return result;
  }

  Future<void> setDarkMode(bool value) async {
    await _repository.saveDarkMode(value);
    await loadProfile();
  }
}
