import 'auth_service.dart';

class LocalStorageService {
  static const String onboardingKey = 'onboarding_seen';

  Future<void> saveOnboardingSeen() async {
    await AuthService.instance.markOnboardingSeen();
  }

  Future<bool> isOnboardingSeen() async {
    return AuthService.instance.onboardingSeen;
  }
}
