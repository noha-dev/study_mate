import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:study_mate/core/storage/hive_storage.dart';
import 'package:study_mate/features/subjects/domain/entities/subject_entity.dart';
import 'package:study_mate/core/storage/hive_models.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  final List<SubjectEntity> _subjects = [];
  final _uuid = const Uuid();
  final HiveSubjectRepository _repository;

  SubjectsCubit({HiveSubjectRepository? repository})
    : _repository = repository ?? HiveSubjectRepository(),
      super(SubjectsInitial());

  Future<void> getSubjects() async {
    emit(SubjectsLoading());
    _subjects
      ..clear()
      ..addAll(await _repository.readAll());
    emit(SubjectsLoaded(List.unmodifiable(_subjects)));
  }

  Future<void> addSubject(SubjectEntity s) async {
    final subject = s.copyWith(id: _uuid.v4());
    _subjects.add(subject);
    await _repository.save(subject);
    await HiveNotificationRepository().save(
      NotificationModel(
        id: 'subject_created_${subject.id}',
        title: 'Subject Created',
        body: '${subject.name} was added to your subjects.',
        type: 'subject',
        createdAt: DateTime.now(),
      ),
    );
    emit(SubjectAdded());
    emit(SubjectsLoaded(List.unmodifiable(_subjects)));
  }

  Future<void> updateSubject(String id, SubjectEntity updated) async {
    final idx = _subjects.indexWhere((e) => e.id == id);
    if (idx == -1) return emit(SubjectsError('Not found'));
    _subjects[idx] = updated.copyWith(id: id);
    await _repository.save(_subjects[idx]);
    emit(SubjectUpdated());
    emit(SubjectsLoaded(List.unmodifiable(_subjects)));
  }

  Future<void> deleteSubject(String id) async {
    _subjects.removeWhere((e) => e.id == id);
    await _repository.delete(id);
    emit(SubjectDeleted());
    emit(SubjectsLoaded(List.unmodifiable(_subjects)));
  }
}
