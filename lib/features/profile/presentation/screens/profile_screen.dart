import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/core/storage/theme_cubit.dart';
import 'package:study_mate/core/services/auth_service.dart';
import 'package:study_mate/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:study_mate/features/profile/presentation/cubit/profile_state.dart';
import 'package:study_mate/features/profile/presentation/widgets/profile_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = ProfileCubit();
    _cubit.loadProfile();
    Hive.box<TaskModel>(
      HiveBoxes.tasks,
    ).listenable().addListener(_refreshProfile);
    Hive.box<SubjectModel>(
      HiveBoxes.subjects,
    ).listenable().addListener(_refreshProfile);
    Hive.box<PlannerSessionModel>(
      HiveBoxes.planner,
    ).listenable().addListener(_refreshProfile);
    Hive.box<PomodoroModel>(
      HiveBoxes.pomodoro,
    ).listenable().addListener(_refreshProfile);
  }

  void _refreshProfile() => _cubit.loadProfile();

  @override
  void dispose() {
    Hive.box<TaskModel>(
      HiveBoxes.tasks,
    ).listenable().removeListener(_refreshProfile);
    Hive.box<SubjectModel>(
      HiveBoxes.subjects,
    ).listenable().removeListener(_refreshProfile);
    Hive.box<PlannerSessionModel>(
      HiveBoxes.planner,
    ).listenable().removeListener(_refreshProfile);
    Hive.box<PomodoroModel>(
      HiveBoxes.pomodoro,
    ).listenable().removeListener(_refreshProfile);
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state is ProfileLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }
              if (state is ProfileLoaded) {
                return _content(state);
              }
              if (state is ProfileError) {
                return Center(child: Text(state.message));
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  Widget _content(ProfileLoaded state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your study journey at a glance',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              _iconButton(
                Icons.settings_outlined,
                () => Navigator.pushNamed(context, '/settings'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5F5CFF), Color(0xFF7B78FF)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: _shadow(opacity: 0.12),
            ),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimary.withValues(alpha: 0.24),
                    shape: BoxShape.circle,
                  ),
                  child: profileAvatar(
                    path: state.imagePath,
                    bytes: state.imageBytes,
                    radius: 34,
                    fallback: Text(
                      state.name.isNotEmpty ? state.name[0].toUpperCase() : 'M',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        state.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimary.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Keep learning, keep growing.',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimary.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/edit-profile',
                  ).then((_) => _cubit.loadProfile()),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _sectionTitle('Your Statistics'),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.65,
            children: [
              _statCard(
                'Study Hours',
                '${state.totalStudyHours.toStringAsFixed(1)}h',
                Icons.schedule_outlined,
              ),
              _statCard(
                'Completed Tasks',
                state.completedTasks.toString(),
                Icons.task_alt_outlined,
              ),
              _statCard(
                'Subjects',
                state.subjectsCount.toString(),
                Icons.menu_book_outlined,
              ),
              _statCard(
                'Pomodoro Sessions',
                state.pomodoroSessions.toString(),
                Icons.timer_outlined,
              ),
            ],
          ),
          const SizedBox(height: 26),
          _sectionTitle('Achievements'),
          const SizedBox(height: 12),
          ...state.achievements.map(_achievementRow),
          const SizedBox(height: 26),
          _sectionTitle('Settings'),
          const SizedBox(height: 12),
          _settingTile(
            Icons.person_outline,
            'Edit Profile',
            onTap: () => Navigator.pushNamed(
              context,
              '/edit-profile',
            ).then((_) => _cubit.loadProfile()),
          ),
          _settingTile(
            Icons.notifications_none,
            'Notifications',
            onTap: () => Navigator.pushNamed(context, '/notifications'),
          ),
          _settingTile(
            Icons.dark_mode_outlined,
            'Dark Mode',
            trailing: Switch(
              value: context.watch<ThemeCubit>().state == ThemeMode.dark,
              onChanged: (value) =>
                  context.read<ThemeCubit>().setDarkMode(value),
            ),
          ),
          _settingTile(Icons.language_outlined, 'Language', onTap: () {}),
          _settingTile(
            Icons.logout,
            'Logout',
            onTap: _logout,
            color: const Color(0xFFE95C65),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
  );

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await AuthService.instance.logout();
    if (mounted)
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  Widget _statCard(String title, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: _shadow(),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: Color(0xFFF0EFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF6C63FF), size: 19),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
  Widget _achievementRow(AchievementView achievement) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(18),
      boxShadow: _shadow(),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: Color(0xFFF0EFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.emoji_events_outlined,
            color: achievement.isUnlocked
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).disabledColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                achievement.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                achievement.isUnlocked
                    ? 'Unlocked ${achievement.unlockDate!.toLocal().toString().split(' ').first}'
                    : '${achievement.description} - ${achievement.progress}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Icon(
          achievement.isUnlocked ? Icons.check_circle : Icons.lock_outline,
          color: achievement.isUnlocked
              ? Colors.green
              : Theme.of(context).disabledColor,
        ),
      ],
    ),
  );
  Widget _settingTile(
    IconData icon,
    String title, {
    Widget? trailing,
    VoidCallback? onTap,
    Color? color,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(18),
      boxShadow: _shadow(),
    ),
    child: ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? const Color(0xFF6C63FF)),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: color),
      ),
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    ),
  );
  Widget _iconButton(IconData icon, VoidCallback onPressed) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      shape: BoxShape.circle,
      boxShadow: _shadow(),
    ),
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
    ),
  );
  List<BoxShadow> _shadow({double opacity = 0.06}) => [
    BoxShadow(
      color: Theme.of(context).colorScheme.shadow.withValues(alpha: opacity),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
}
