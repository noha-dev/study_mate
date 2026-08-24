import 'package:study_mate/features/planner/domain/entities/session_entity.dart';

abstract class PlannerState {}

class PlannerInitial extends PlannerState {}

class PlannerLoading extends PlannerState {}

class PlannerLoaded extends PlannerState {
  final List<SessionEntity> sessions;
  PlannerLoaded(this.sessions);
}

class PlannerError extends PlannerState {
  final String message;
  PlannerError(this.message);
}

class SessionAdded extends PlannerState {}

class SessionUpdated extends PlannerState {}

class SessionDeleted extends PlannerState {}
