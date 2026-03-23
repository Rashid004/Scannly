import '../../domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({
    super.id,
    required super.userId,
    super.scanId,
    required super.title,
    super.isCompleted,
    super.dueDate,
    required super.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String?,
        userId: json['user_id'] as String,
        scanId: json['scan_id'] as String?,
        title: json['title'] as String,
        isCompleted: (json['is_completed'] as bool?) ?? false,
        dueDate: json['due_date'] != null
            ? DateTime.parse(json['due_date'] as String)
            : null,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'user_id': userId,
        'scan_id': scanId,
        'title': title,
        'is_completed': isCompleted,
        'due_date': dueDate?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };

  factory TaskModel.fromEntity(TaskEntity entity) => TaskModel(
        id: entity.id,
        userId: entity.userId,
        scanId: entity.scanId,
        title: entity.title,
        isCompleted: entity.isCompleted,
        dueDate: entity.dueDate,
        createdAt: entity.createdAt,
      );
}
