import 'dart:typed_data';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final String name;
  final String email;
  final double totalStudyHours;
  final int completedTasks;
  final int subjectsCount;
  final int pomodoroSessions;
  final bool darkMode;
  final String? imagePath;
  final Uint8List? imageBytes;
  final List<AchievementView> achievements;

  ProfileLoaded({
    required this.name,
    required this.email,
    required this.totalStudyHours,
    required this.completedTasks,
    required this.subjectsCount,
    required this.pomodoroSessions,
    this.darkMode = false,
    this.imagePath,
    this.imageBytes,
    this.achievements = const [],
  });
}

class AchievementView {
  final String id;
  final String title;
  final String description;
  final bool isUnlocked;
  final DateTime? unlockDate;
  final String progress;

  const AchievementView({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
    this.unlockDate,
    this.progress = '',
  });
}

class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}
