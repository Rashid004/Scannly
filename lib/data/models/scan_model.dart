import '../../domain/entities/scan_entity.dart';
import '../../domain/entities/task_entity.dart';
import 'task_model.dart';

class ScanModel extends ScanEntity {
  const ScanModel({
    super.id,
    required super.userId,
    super.imageUrl,
    required super.rawText,
    super.summary,
    super.tasks,
    required super.createdAt,
  });

  factory ScanModel.fromJson(Map<String, dynamic> json) => ScanModel(
        id: json['id'] as String?,
        userId: json['user_id'] as String,
        imageUrl: json['image_url'] as String?,
        rawText: (json['raw_text'] as String?) ?? '',
        summary: json['summary'] as String?,
        tasks: (json['tasks'] as List<dynamic>?)
                ?.map((t) => TaskModel.fromJson(t as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'user_id': userId,
        'image_url': imageUrl,
        'raw_text': rawText,
        'summary': summary,
        'created_at': createdAt.toIso8601String(),
      };

  factory ScanModel.fromEntity(ScanEntity entity) => ScanModel(
        id: entity.id,
        userId: entity.userId,
        imageUrl: entity.imageUrl,
        rawText: entity.rawText,
        summary: entity.summary,
        tasks: entity.tasks,
        createdAt: entity.createdAt,
      );
}
