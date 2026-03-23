import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final String? id;
  final String userId;
  final String? scanId;
  final String title;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime createdAt;

  const TaskEntity({
    this.id,
    required this.userId,
    this.scanId,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
    required this.createdAt,
  });

  TaskEntity copyWith({
    String? id,
    String? userId,
    String? scanId,
    String? title,
    bool? isCompleted,
    DateTime? dueDate,
    DateTime? createdAt,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      scanId: scanId ?? this.scanId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, userId, scanId, title, isCompleted, dueDate, createdAt];
}
