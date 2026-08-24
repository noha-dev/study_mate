import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:study_mate/features/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:study_mate/features/onboarding/presentation/widgets/get_started_button.dart';
import 'package:study_mate/features/onboarding/presentation/widgets/next_button.dart';
import 'package:study_mate/features/onboarding/presentation/widgets/onboarding_page.dart';
import 'package:study_mate/features/onboarding/presentation/widgets/page_indicator.dart';
import 'package:study_mate/features/onboarding/presentation/widgets/skip_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(),
      child: BlocConsumer<OnboardingCubit, OnboardingState>(
        listener: (context, state) {
          if (state is OnboardingCompleted) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
        builder: (context, state) {
          final cubit = context.read<OnboardingCubit>();
          final currentPage = cubit.currentPage;

          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  if (currentPage != cubit.pages.length - 1)
                    Align(
                      alignment: Alignment.topRight,
                      child: SkipButton(
                        onPressed: () {
                          cubit.skip();
                          _pageController.animateToPage(
                            cubit.currentPage,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: cubit.pages.length,
                      onPageChanged: (index) {
                        cubit.setPage(index);
                      },
                      itemBuilder: (context, index) {
                        return OnboardingPage(page: cubit.pages[index]);
                      },
                    ),
                  ),
                  PageIndicator(
                    currentPage: currentPage,
                    totalPages: cubit.pages.length,
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: currentPage == cubit.pages.length - 1
                        ? GetStartedButton(
                            onPressed: () async {
                              await cubit.completeOnboarding();
                            },
                          )
                        : NextButton(
                            onPressed: () {
                              cubit.nextPage();
                              _pageController.animateToPage(
                                cubit.currentPage,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
