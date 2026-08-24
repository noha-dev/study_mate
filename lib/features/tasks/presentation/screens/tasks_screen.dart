import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study_mate/features/tasks/domain/entities/task_entity.dart';
import 'package:study_mate/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:study_mate/features/tasks/presentation/cubit/task_state.dart';
import 'package:study_mate/features/tasks/presentation/screens/add_task_bottom_sheet.dart';
import 'package:study_mate/features/notifications/presentation/widgets/notification_bell.dart';

enum TaskFilter { all, general, subject, today, completed, pending, high }

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskFilter _filter = TaskFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<TaskCubit>().getTasks(),
    );
  }

  List<TaskEntity> _applyFilter(List<TaskEntity> tasks) {
    final now = DateTime.now();
    switch (_filter) {
      case TaskFilter.all:
        return tasks;
      case TaskFilter.general:
        return tasks.where((task) => task.subjectId == null).toList();
      case TaskFilter.subject:
        return tasks.where((task) => task.subjectId != null).toList();
      case TaskFilter.today:
        return tasks
            .where(
              (t) =>
                  t.date.year == now.year &&
                  t.date.month == now.month &&
                  t.date.day == now.day,
            )
            .toList();
      case TaskFilter.completed:
        return tasks.where((t) => t.isCompleted).toList();
      case TaskFilter.pending:
        return tasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.high:
        return tasks.where((t) => t.priority == TaskPriority.high).toList();
    }
  }

  void _openAdd([TaskEntity? existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTaskBottomSheet(
        existing: existing,
        onSave: (task) async {
          if (existing == null) {
            await context.read<TaskCubit>().addTask(task);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Task added')));
            }
          } else {
            await context.read<TaskCubit>().updateTask(existing.id, task);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Task updated')));
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskCubit, TaskState>(
      listener: (context, state) {
        if (state is TaskError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final tasks = state is TaskLoaded ? state.tasks : <TaskEntity>[];
        final filtered = _applyFilter(tasks);
        final completed = tasks.where((t) => t.isCompleted).length;
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'tasks_fab',
            onPressed: () => _openAdd(),
            backgroundColor: const Color(0xFF6C63FF),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Add Task',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                  child: _header(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _metricCard(
                        'Total Tasks',
                        tasks.length.toString(),
                        Icons.checklist_outlined,
                      ),
                      const SizedBox(width: 10),
                      _metricCard(
                        'Completed',
                        completed.toString(),
                        Icons.done_all,
                      ),
                      const SizedBox(width: 10),
                      _metricCard(
                        'Pending',
                        (tasks.length - completed).toString(),
                        Icons.timelapse,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: TaskFilter.values
                        .map(
                          (filter) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _filterChip(_filterName(filter), filter),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filtered.isEmpty ? _emptyState() : _taskList(filtered),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header() => Row(
    children: [
      const Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tasks',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Color(0xFF252538),
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Stay productive every day',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
          ],
        ),
      ),
      const NotificationBell(),
    ],
  );

  Widget _metricCard(String label, String value, IconData icon) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: _shadow(),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF6C63FF), size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      ),
    ),
  );

  Widget _taskList(List<TaskEntity> tasks) => ListView.builder(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
    itemCount: tasks.length,
    itemBuilder: (context, index) {
      final task = tasks[index];
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Dismissible(
          key: ValueKey(task.id),
          background: _swipeBackground(
            Alignment.centerLeft,
            Colors.green,
            Icons.edit,
          ),
          secondaryBackground: _swipeBackground(
            Alignment.centerRight,
            Colors.red,
            Icons.delete,
          ),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              _openAdd(task);
              return false;
            }
            await context.read<TaskCubit>().deleteTask(task.id);
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Task deleted')));
            }
            return true;
          },
          child: _taskCard(task),
        ),
      );
    },
  );

  Widget _taskCard(TaskEntity task) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: _shadow(),
    ),
    child: Row(
      children: [
        Checkbox(
          value: task.isCompleted,
          onChanged: (value) =>
              context.read<TaskCubit>().completeTask(task.id, value ?? false),
          activeColor: const Color(0xFF6C63FF),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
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
              Text(
                task.subjectId == null
                    ? 'General Task'
                    : '${task.subjectName ?? 'Subject'} • Subject Task',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 5),
              Text(
                '${_formatDate(task.date)} • ${_formatTime(task.time)}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Column(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: _priorityColor(task.priority),
                shape: BoxShape.circle,
              ),
            ),
            IconButton(
              onPressed: () => _openAdd(task),
              icon: const Icon(Icons.more_horiz),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _filterChip(String text, TaskFilter filter) {
    final selected = _filter == filter;
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      onSelected: (_) => setState(() => _filter = filter),
      selectedColor: const Color(0xFF6C63FF),
      backgroundColor: Theme.of(context).cardColor,
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF4A4A5A),
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide.none,
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.task_alt_outlined,
            size: 70,
            color: Color(0xFF6C63FF),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Tasks Yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start organizing your study life by creating your first task.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => _openAdd(),
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
          ),
        ],
      ),
    ),
  );

  String _filterName(TaskFilter filter) => switch (filter) {
    TaskFilter.all => 'All',
    TaskFilter.general => 'General',
    TaskFilter.subject => 'Subject Tasks',
    TaskFilter.today => 'Today',
    TaskFilter.completed => 'Completed',
    TaskFilter.pending => 'Pending',
    TaskFilter.high => 'High Priority',
  };
  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
  String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '$hour:${time.minute.toString().padLeft(2, '0')} ${time.hour >= 12 ? 'PM' : 'AM'}';
  }

  Color _priorityColor(TaskPriority priority) => switch (priority) {
    TaskPriority.high => const Color(0xFFE95C65),
    TaskPriority.medium => Colors.orange,
    TaskPriority.low => const Color(0xFF35B77B),
  };
  Widget _swipeBackground(Alignment alignment, Color color, IconData icon) =>
      Container(
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: Colors.white),
      );
  List<BoxShadow> _shadow() => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
}
