import 'package:flutter/material.dart';
import 'package:study_mate/features/tasks/domain/entities/task_entity.dart';
import 'task_card.dart';

class TaskTile extends StatelessWidget {
  final TaskEntity task;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onMore;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    return TaskCard(task: task, onToggle: onToggle, onMore: onMore);
  }
}
