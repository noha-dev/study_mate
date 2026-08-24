import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/features/tasks/domain/entities/task_entity.dart';
import 'package:study_mate/core/services/notification_service.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final List<TaskEntity> _tasks = [];
  final _uuid = const Uuid();
  final HiveTaskRepository _repository;

  TaskCubit({HiveTaskRepository? repository})
    : _repository = repository ?? HiveTaskRepository(),
      super(TaskInitial());

  Future<void> getTasks() async {
    emit(TaskLoading());
    _tasks
      ..clear()
      ..addAll(await _repository.readAll());
    emit(TaskLoaded(List.unmodifiable(_tasks)));
  }

  Future<void> addTask(TaskEntity task) async {
    emit(TaskLoading());
    final newTask = task.copyWith(id: _uuid.v4());
    _tasks.insert(0, newTask);
    await _repository.save(newTask);
    await HiveNotificationRepository().save(
      NotificationModel(
        id: 'task_created_${newTask.id}',
        title: 'Task Created',
        body: '${newTask.title} was added to your tasks.',
        type: 'task',
        createdAt: DateTime.now(),
      ),
    );
    emit(TaskAdded());
    emit(TaskLoaded(List.unmodifiable(_tasks)));
  }

  Future<void> updateTask(String id, TaskEntity updated) async {
    emit(TaskLoading());
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      emit(TaskError('Task not found'));
      return;
    }
    _tasks[index] = updated.copyWith(id: id);
    await _repository.save(_tasks[index]);
    emit(TaskUpdated());
    emit(TaskLoaded(List.unmodifiable(_tasks)));
  }

  Future<void> deleteTask(String id) async {
    emit(TaskLoading());
    _tasks.removeWhere((t) => t.id == id);
    await _repository.delete(id);
    emit(TaskDeleted());
    emit(TaskLoaded(List.unmodifiable(_tasks)));
  }

  Future<void> completeTask(String id, bool completed) async {
    emit(TaskLoading());
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      emit(TaskError('Task not found'));
      return;
    }
    _tasks[index] = _tasks[index].copyWith(isCompleted: completed);
    await _repository.save(_tasks[index]);
    if (completed &&
        Hive.box<bool>(
              HiveBoxes.notificationSettings,
            ).get('taskReminders', defaultValue: true) ==
            true) {
      final task = _tasks[index];
      await HiveNotificationRepository().save(
        NotificationModel(
          id: 'task_completed_$id',
          title: 'Task Completed',
          body: '${task.title} completed successfully.',
          type: 'task',
          createdAt: DateTime.now(),
        ),
      );
      await NotificationService.instance.show(
        title: 'Task Completed',
        body: '${task.title} completed successfully.',
      );
    }
    emit(TaskCompleted());
    emit(TaskLoaded(List.unmodifiable(_tasks)));
  }
}
