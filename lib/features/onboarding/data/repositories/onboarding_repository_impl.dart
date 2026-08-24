import 'package:study_mate/core/services/local_storage_service.dart';
import 'package:study_mate/features/onboarding/data/models/onboarding_model.dart';
import 'package:study_mate/features/onboarding/domain/entities/onboarding_entity.dart';
import 'package:study_mate/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  final LocalStorageService localStorageService;

  OnboardingRepositoryImpl({required this.localStorageService});

  @override
  List<OnboardingEntity> getPages() {
    return [
      const OnboardingModel(
        title: 'Organize Your Study',
        description:
            'Plan your study sessions and manage all your subjects in one place.',
        image: 'asset/onboarding1.jpeg',
      ),
      const OnboardingModel(
        title: 'Stay Focused',
        description:
            'Use the Pomodoro Timer to improve concentration and build productive study habits.',
        image: 'asset/onboarding2.jpeg',
      ),
      const OnboardingModel(
        title: 'Track Your Progress',
        description:
            'Monitor your completed tasks, study hours, and achievements every day.',
        image: 'asset/onboarding3.jpeg',
      ),
    ];
  }

  @override
  Future<void> completeOnboarding() async {
    await localStorageService.saveOnboardingSeen();
  }
}
