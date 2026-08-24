import 'package:study_mate/features/subjects/domain/entities/subject_entity.dart';

abstract class SubjectsState {}

class SubjectsInitial extends SubjectsState {}

class SubjectsLoading extends SubjectsState {}

class SubjectsLoaded extends SubjectsState {
  final List<SubjectEntity> subjects;
  SubjectsLoaded(this.subjects);
}

class SubjectsError extends SubjectsState {
  final String message;
  SubjectsError(this.message);
}

class SubjectAdded extends SubjectsState {}

class SubjectUpdated extends SubjectsState {}

class SubjectDeleted extends SubjectsState {}
