import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  Future<void> loadOverview({
    double studyHours = 0.0,
    int completed = 0,
    int remaining = 0,
  }) async {
    emit(HomeLoading());
    await Future.delayed(const Duration(milliseconds: 250));
    emit(
      HomeLoaded(
        studyHoursToday: studyHours,
        completedTasks: completed,
        remainingTasks: remaining,
      ),
    );
  }
}
