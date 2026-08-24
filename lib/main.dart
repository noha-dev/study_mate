import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/core/storage/theme_cubit.dart';
import 'package:study_mate/cubits.dart';
import 'package:study_mate/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:study_mate/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:study_mate/login_screen.dart';
import 'package:study_mate/mainlayout.dart';
import 'package:study_mate/splash_screen.dart';
import 'package:study_mate/features/planner/presentation/screens/planner_screen.dart';
import 'package:study_mate/features/profile/presentation/screens/profile_screen.dart';
import 'package:study_mate/features/pomodoro/presentation/screens/pomodoro_screen.dart';
import 'package:study_mate/features/subjects/presentation/screens/subjects_screen.dart';
import 'package:study_mate/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:study_mate/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:study_mate/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:study_mate/core/services/notification_service.dart';
import 'package:study_mate/features/pomodoro/presentation/screens/pomodoro_statistics_screen.dart';
import 'package:study_mate/features/settings/presentation/screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeHive();
  await NotificationService.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ThemeCubit(HiveProfileRepository()),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => NavCubit()),
              BlocProvider(create: (context) => TaskCubit()),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              themeAnimationDuration: const Duration(milliseconds: 250),
              themeAnimationCurve: Curves.easeInOut,
              themeMode: themeMode,
              theme: _lightTheme,
              darkTheme: _darkTheme,
              routes: {
                '/onboarding': (_) => const OnboardingScreen(),
                '/login': (_) => const LoginScreen(),
                '/main': (_) => MainLayout(),
                '/planner': (_) => const PlannerScreen(),
                '/profile': (_) => const ProfileScreen(),
                '/pomodoro': (_) => const PomodoroScreen(),
                '/subjects': (_) => const SubjectsScreen(),
                '/tasks': (_) => const TasksScreen(),
                '/notifications': (_) => const NotificationsScreen(),
                '/edit-profile': (_) => const EditProfileScreen(),
                '/pomodoro-statistics': (_) => const PomodoroStatisticsScreen(),
                '/settings': (_) => const SettingsScreen(),
              },
              home: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }

  static final _lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF6F6FB),
    cardColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C63FF),
      brightness: Brightness.light,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
    ),
  );

  static final _darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF12141A),
    cardColor: const Color(0xFF202530),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF7C6CFF),
      secondary: Color(0xFF9A8CFF),
      surface: Color(0xFF181C24),
      onSurface: Colors.white,
      onSurfaceVariant: Color(0xFFB7BDC9),
      outline: Color(0xFF333A47),
    ),
    dividerColor: const Color(0xFF333A47),
    dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF202530)),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF202530),
    ),
    cardTheme: const CardThemeData(
      color: Color(0xFF202530),
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF272D38),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF181C24),
    ),
  );
}
