enum SessionPriority { low, medium, high }

class SessionEntity {
  final String id;
  final String subject;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final SessionPriority priority;
  final bool isCompleted;
  final String? subjectId;

  SessionEntity({
    required this.id,
    required this.subject,
    required this.title,
    required this.startTime,
    required this.endTime,
    this.priority = SessionPriority.medium,
    this.isCompleted = false,
    this.subjectId,
  });

  Duration get duration => endTime.difference(startTime);

  SessionEntity copyWith({
    String? id,
    String? subject,
    String? title,
    DateTime? startTime,
    DateTime? endTime,
    SessionPriority? priority,
    bool? isCompleted,
    String? subjectId,
  }) {
    return SessionEntity(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      subjectId: subjectId ?? this.subjectId,
    );
  }
}
