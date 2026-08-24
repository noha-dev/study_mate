import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:study_mate/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:study_mate/features/home/presentation/cubit/home_cubit.dart';
import 'package:study_mate/features/home/presentation/cubit/home_state.dart';
import 'package:study_mate/features/tasks/domain/entities/task_entity.dart';
import 'package:study_mate/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:study_mate/features/tasks/presentation/cubit/task_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late HomeCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = HomeCubit();
    // initial load with zeros; UI will listen to TaskCubit for real counts
    _cubit.loadOverview();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'home_fab',
          onPressed: () => Navigator.pushNamed(context, '/tasks'),
          backgroundColor: const Color(0xFF6C63FF),
          elevation: 8,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Add Task',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _greetingHeader(),
                const SizedBox(height: 20),
                BlocBuilder<TaskCubit, TaskState>(
                  builder: (context, state) {
                    final tasks = state is TaskLoaded
                        ? state.tasks
                        : <TaskEntity>[];
                    final total = tasks.length;
                    final completed = tasks.where((t) => t.isCompleted).length;
                    final remaining = total - completed;
                    return BlocBuilder<HomeCubit, HomeState>(
                      builder: (context, hstate) {
                        final hours = hstate is HomeLoaded
                            ? hstate.studyHoursToday
                            : 0.0;
                        return _progressCard(
                          total,
                          completed,
                          remaining,
                          hours,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),
                _sectionTitle('Quick Actions'),
                const SizedBox(height: 12),
                _quickAccessGrid(),
                const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _sectionTitle('Today\'s Tasks'),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/tasks'),
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _todayTasksSection(),
                const SizedBox(height: 18),
                _motivationCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _greetingHeader() {
    return Row(
      children: [
        ValueListenableBuilder(
          valueListenable: Hive.box<UserProfileModel>(
            HiveBoxes.profile,
          ).listenable(),
          builder: (context, Box<UserProfileModel> box, _) {
            final profile = box.get('default');
            return profileAvatar(
              path: profile?.imagePath,
              bytes: profile?.imageBytes,
              radius: 28,
              fallback: Icon(
                Icons.person,
                size: 32,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            );
          },
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ValueListenableBuilder(
                valueListenable: Hive.box<UserProfileModel>(
                  HiveBoxes.profile,
                ).listenable(),
                builder: (context, Box<UserProfileModel> box, _) {
                  final profile = box.get('default');
                  final emailName =
                      profile?.email.split('@').first ?? 'Student';
                  final name =
                      (profile?.name.trim().isNotEmpty ?? false) &&
                          profile!.name != 'Student'
                      ? profile.name
                      : emailName;
                  final hour = DateTime.now().hour;
                  final greeting = hour < 12
                      ? 'Good Morning'
                      : hour < 18
                      ? 'Good Afternoon'
                      : 'Good Evening';
                  return Text(
                    '$greeting, $name',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
              const SizedBox(height: 4),
              Text(
                "Let's achieve today's goals!",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
        const NotificationBell(),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: Color(0xFF252538),
      ),
    );
  }

  Widget _progressCard(int total, int completed, int remaining, double hours) {
    final percent = total == 0 ? 0.0 : (completed / total);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF5F5CFF), Color(0xFF6F6CFF), Color(0xFF7B78FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: _shadow(opacity: 0.14, blur: 20, y: 10),
        ),
        child: Column(
          children: [
            const Text(
              'Daily Progress Card',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 18),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: percent),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => SizedBox(
                width: 132,
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: value,
                      backgroundColor: Colors.white24,
                      color: Colors.white,
                      strokeWidth: 10,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(percent * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'Completed',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                _stat('Study Hours', '${hours.toStringAsFixed(1)}h'),
                _statDivider(),
                _stat('Completed Tasks', completed.toString()),
                _statDivider(),
                _stat('Remaining Tasks', remaining.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }

  Widget _statDivider() {
    return Expanded(
      child: Container(
        height: 30,
        alignment: Alignment.center,
        child: Container(width: 1, height: 30, color: Colors.white24),
      ),
    );
  }

  Widget _todayTasksSection() {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        final tasks = state is TaskLoaded ? state.tasks : <TaskEntity>[];
        final today = DateTime.now();
        final todays = tasks
            .where(
              (t) =>
                  t.date.year == today.year &&
                  t.date.month == today.month &&
                  t.date.day == today.day,
            )
            .take(5)
            .toList();
        if (todays.isEmpty) {
          return _emptyTasksState();
        }
        return Column(
          children: todays
              .map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _homeTaskCard(
                    task,
                    (value) => context.read<TaskCubit>().completeTask(
                      task.id,
                      value ?? false,
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _homeTaskCard(TaskEntity task, ValueChanged<bool?> onToggle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: _shadow(),
      ),
      child: Row(
        children: [
          Checkbox(
            value: task.isCompleted,
            onChanged: onToggle,
            activeColor: const Color(0xFF6C63FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    color: task.isCompleted
                        ? Colors.grey
                        : const Color(0xFF252538),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Today • ${_formatTime(task.time)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: task.isCompleted
                  ? const Color(0xFF35B77B)
                  : const Color(0xFFE95C65),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyTasksState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: _shadow(),
      ),
      child: const Column(
        children: [
          Icon(Icons.task_alt, size: 42, color: Color(0xFF6C63FF)),
          SizedBox(height: 10),
          Text(
            'No tasks scheduled',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          SizedBox(height: 4),
          Text(
            'You\'re all caught up for today',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  List<BoxShadow> _shadow({
    double opacity = 0.07,
    double blur = 16,
    double y = 7,
  }) {
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: opacity),
        blurRadius: blur,
        spreadRadius: 0,
        offset: Offset(0, y),
      ),
    ];
  }

  Widget _quickAccessGrid() {
    final items = [
      (
        Icons.calendar_month_outlined,
        'Study Schedule',
        'See your timetable',
        '/planner',
      ),
      (Icons.task_alt_outlined, 'Tasks', 'See your tasks', '/tasks'),
      (Icons.menu_book_outlined, 'Subjects', 'View your subjects', '/subjects'),
      (Icons.track_changes, 'Goals', 'See your target', '/pomodoro'),
    ];

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + index * 80),
          builder: (context, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: _shadow(),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.pushNamed(context, item.$4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF0EFFF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.$1,
                          color: const Color(0xFF6C63FF),
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _motivationCard() {
    const quote =
        'Stay consistent — small steps every day add up to big results.';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5F5CFF), Color(0xFF7B78FF)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: _shadow(opacity: 0.12, blur: 18, y: 8),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: Colors.white, size: 42),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              quote,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
