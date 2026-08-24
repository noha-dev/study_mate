enum TaskPriority { low, medium, high }

class TaskEntity {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final DateTime time;
  final TaskPriority priority;
  final bool isCompleted;
  final String? subjectId;
  final String? subjectName;

  TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
    this.subjectId,
    this.subjectName,
  });

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    DateTime? time,
    TaskPriority? priority,
    bool? isCompleted,
    String? subjectId,
    String? subjectName,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
    );
  }
}
