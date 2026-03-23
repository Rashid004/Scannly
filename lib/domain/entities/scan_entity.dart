import 'package:equatable/equatable.dart';
import 'task_entity.dart';

class ScanEntity extends Equatable {
  final String? id;
  final String userId;
  final String? imageUrl;
  final String rawText;
  final String? summary;
  final List<TaskEntity> tasks;
  final DateTime createdAt;

  const ScanEntity({
    this.id,
    required this.userId,
    this.imageUrl,
    required this.rawText,
    this.summary,
    this.tasks = const [],
    required this.createdAt,
  });

  ScanEntity copyWith({
    String? id,
    String? userId,
    String? imageUrl,
    String? rawText,
    String? summary,
    List<TaskEntity>? tasks,
    DateTime? createdAt,
  }) {
    return ScanEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imageUrl: imageUrl ?? this.imageUrl,
      rawText: rawText ?? this.rawText,
      summary: summary ?? this.summary,
      tasks: tasks ?? this.tasks,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, imageUrl, rawText, summary, tasks, createdAt];
}
