import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/core/services/local_storage_service.dart';
import 'package:study_mate/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:study_mate/features/onboarding/domain/usecases/complete_onboarding_usecase.dart';
import 'package:study_mate/features/onboarding/presentation/cubit/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final CompleteOnboardingUseCase _completeUseCase;

  OnboardingCubit()
    : _completeUseCase = CompleteOnboardingUseCase(
        repository: OnboardingRepositoryImpl(
          localStorageService: LocalStorageService(),
        ),
      ),
      super(OnboardingInitial());

  int currentPage = 0;
  final pages = OnboardingRepositoryImpl(
    localStorageService: LocalStorageService(),
  ).getPages();

  void nextPage() {
    if (currentPage < pages.length - 1) {
      currentPage += 1;
      emit(OnboardingPageChanged(currentPage));
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      currentPage -= 1;
      emit(OnboardingPageChanged(currentPage));
    }
  }

  void skip() {
    currentPage = pages.length - 1;
    emit(OnboardingPageChanged(currentPage));
  }

  void setPage(int index) {
    currentPage = index;
    emit(OnboardingPageChanged(index));
  }

  Future<void> completeOnboarding() async {
    await _completeUseCase.call();
    emit(OnboardingCompleted());
  }
}
