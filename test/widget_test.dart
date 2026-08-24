// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:study_mate/features/onboarding/presentation/cubit/onboarding_state.dart';

void main() {
  test('OnboardingCubit exposes page navigation and completion flow', () {
    final cubit = OnboardingCubit();

    expect(cubit.state, isA<OnboardingInitial>());
    expect(cubit.pages.length, 3);

    cubit.nextPage();
    expect(cubit.state, isA<OnboardingPageChanged>());
    expect((cubit.state as OnboardingPageChanged).currentPage, 1);

    cubit.completeOnboarding();
    expect(cubit.state, isA<OnboardingCompleted>());
  });
}
