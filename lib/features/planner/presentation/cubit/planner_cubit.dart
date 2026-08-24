import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/features/planner/domain/entities/session_entity.dart';
import 'package:study_mate/core/services/notification_service.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'planner_state.dart';

class PlannerCubit extends Cubit<PlannerState> {
  final List<SessionEntity> _sessions = [];
  final _uuid = const Uuid();
  final HivePlannerRepository _repository;

  PlannerCubit({HivePlannerRepository? repository})
    : _repository = repository ?? HivePlannerRepository(),
      super(PlannerInitial());

  Future<void> getSessions() async {
    emit(PlannerLoading());
    _sessions
      ..clear()
      ..addAll(await _repository.readAll());
    emit(PlannerLoaded(List.unmodifiable(_sessions)));
  }

  Future<void> addSession(SessionEntity s) async {
    final session = s.copyWith(id: _uuid.v4());
    _sessions.add(session);
    await _repository.save(session);
    if (Hive.box<bool>(
          HiveBoxes.notificationSettings,
        ).get('plannerReminders', defaultValue: true) ==
        true) {
      await HiveNotificationRepository().save(
        NotificationModel(
          id: 'planner_${session.id}',
          title: 'Study Session Starting Soon',
          body:
              '${session.subject} starts at ${session.startTime.hour.toString().padLeft(2, '0')}:${session.startTime.minute.toString().padLeft(2, '0')}.',
          type: 'planner',
          createdAt: DateTime.now(),
        ),
      );
      await NotificationService.instance.show(
        title: 'Study Session Scheduled',
        body: '${session.subject} has been added to your planner.',
      );
    }
    emit(SessionAdded());
    emit(PlannerLoaded(List.unmodifiable(_sessions)));
  }

  Future<void> updateSession(String id, SessionEntity updated) async {
    final idx = _sessions.indexWhere((e) => e.id == id);
    if (idx == -1) return emit(PlannerError('Not found'));
    _sessions[idx] = updated.copyWith(id: id);
    await _repository.save(_sessions[idx]);
    emit(SessionUpdated());
    emit(PlannerLoaded(List.unmodifiable(_sessions)));
  }

  Future<void> deleteSession(String id) async {
    _sessions.removeWhere((e) => e.id == id);
    await _repository.delete(id);
    emit(SessionDeleted());
    emit(PlannerLoaded(List.unmodifiable(_sessions)));
  }
}
