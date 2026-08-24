import 'package:flutter/material.dart';

class SubjectEntity {
  final String id;
  final String name;
  final String description;
  final Color color;
  final int sessions;
  final double progress; // 0.0 - 1.0

  SubjectEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.color,
    this.sessions = 0,
    this.progress = 0.0,
  });

  SubjectEntity copyWith({
    String? id,
    String? name,
    String? description,
    Color? color,
    int? sessions,
    double? progress,
  }) {
    return SubjectEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      sessions: sessions ?? this.sessions,
      progress: progress ?? this.progress,
    );
  }
}
