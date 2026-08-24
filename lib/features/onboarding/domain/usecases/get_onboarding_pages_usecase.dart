import 'package:study_mate/features/onboarding/domain/entities/onboarding_entity.dart';
import 'package:study_mate/features/onboarding/domain/repositories/onboarding_repository.dart';

class GetOnboardingPagesUseCase {
  final OnboardingRepository repository;

  GetOnboardingPagesUseCase({required this.repository});

  List<OnboardingEntity> call() {
    return repository.getPages();
  }
}
