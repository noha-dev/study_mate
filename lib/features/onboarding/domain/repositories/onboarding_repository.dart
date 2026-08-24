import 'package:study_mate/features/onboarding/domain/entities/onboarding_entity.dart';

abstract class OnboardingRepository {
  List<OnboardingEntity> getPages();
  Future<void> completeOnboarding();
}
