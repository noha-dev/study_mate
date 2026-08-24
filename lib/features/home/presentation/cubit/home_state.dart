abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final double studyHoursToday;
  final int completedTasks;
  final int remainingTasks;

  HomeLoaded({
    required this.studyHoursToday,
    required this.completedTasks,
    required this.remainingTasks,
  });
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}
